from __future__ import annotations

import hashlib
import os
from pathlib import Path
import subprocess
import tarfile
import urllib.request

from .model import Integration, UpstreamError, safe_path


MAX_ARCHIVE = 160 * 1024 * 1024
MAX_BLOB = 4 * 1024 * 1024


class GitSource:
    def __init__(self, cache: Path, integration: Integration, *, remote: str | None = None):
        self.integration = integration
        self.remote = remote or f"https://github.com/{integration.repository}.git"
        self.local = remote is not None
        self.directory = cache / integration.repository.replace("/", "--")
        self.directory.mkdir(parents=True, exist_ok=True)
        self.gitdir = self.directory / "source.git"
        self.snapshots: dict[str, dict[str, bytes]] = {}
        self.trees: dict[str, dict[str, tuple[str, str]]] = {}
        self.extra_paths: set[str] = set()
        if not self.gitdir.exists():
            self.run("init", "--bare", str(self.gitdir), outside=True)
        self.run("fetch", "--quiet", "--no-tags", "--filter=blob:none", self.remote, f"+refs/heads/{integration.branch}:refs/remotes/upstream/tracked")
        if self.run("cat-file", "-e", integration.revision + "^{commit}", check=False).returncode:
            self.run("fetch", "--quiet", "--no-tags", "--filter=blob:none", self.remote, integration.revision)
        self.head = self.run("rev-parse", "refs/remotes/upstream/tracked").stdout.decode().strip()

    def run(self, *args: str, check: bool = True, outside: bool = False):
        command = ["git"] + ([] if outside else ["--git-dir", str(self.gitdir)]) + list(args)
        env = os.environ.copy()
        env["GIT_TERMINAL_PROMPT"] = "0"
        result = subprocess.run(command, capture_output=True, env=env, timeout=180)
        if check and result.returncode:
            raise UpstreamError(f"Upstream git {args[0]} failed: {result.stderr.decode(errors='replace')[-1200:]}")
        return result

    def ancestor(self, old: str, new: str) -> bool:
        result = self.run("merge-base", "--is-ancestor", old, new, check=False)
        if result.returncode not in (0, 1):
            raise UpstreamError("Cannot establish complete upstream history")
        return result.returncode == 0

    def files(self, revision: str) -> dict[str, tuple[str, str]]:
        if revision not in self.trees:
            files = {}
            for entry in self.run("ls-tree", "-rz", revision).stdout.split(b"\0"):
                if not entry:
                    continue
                metadata, path = entry.split(b"\t", 1)
                mode, kind, oid = metadata.decode().split()
                name = path.decode()
                if not safe_path(name):
                    raise UpstreamError("Unsafe upstream tree path")
                files[name] = (mode, oid)
            if len(files) > 50000:
                raise UpstreamError("Upstream tree exceeds the review limit")
            self.trees[revision] = files
        return self.trees[revision]

    def changes(self, old: str, new: str) -> list[dict]:
        tokens = self.run("diff", "--no-ext-diff", "--no-textconv", "--name-status", "-M", "-z", old, new).stdout.decode().split("\0")
        result, index = [], 0
        while index < len(tokens) and tokens[index]:
            status, before = tokens[index:index + 2]
            index += 2
            after = tokens[index] if status.startswith(("R", "C")) else before
            index += int(status.startswith(("R", "C")))
            if not safe_path(before) or not safe_path(after):
                raise UpstreamError("Unsafe upstream changed path")
            result.append({"status": status, "old": before, "new": after})
            if before in self.integration.mappings or before in self.integration.raw["bindingSources"] or any(term in after.lower() for term in ("keybind", "shortcuts", "/bindings/")):
                self.extra_paths.update((before, after))
        return result

    def commits(self, old: str, new: str) -> list[dict]:
        output = self.run("log", "--reverse", "--format=%H%x00%an%x00%s", f"{old}..{new}").stdout.decode(errors="replace")
        commits = []
        for line in output.splitlines():
            sha, author, subject = line.split("\0", 2)
            commits.append({"sha": sha, "author": author, "subject": subject,
                            "url": f"https://github.com/{self.integration.repository}/commit/{sha}"})
        return commits

    def load_snapshot(self, revision: str) -> None:
        archive = self.directory / f"{revision}.tar.gz"
        if not archive.exists():
            request = urllib.request.Request(f"https://codeload.github.com/{self.integration.repository}/tar.gz/{revision}", headers={"User-Agent": "Ryoku-upstream-maintenance"})
            temporary = archive.with_suffix(".part")
            try:
                total = 0
                with urllib.request.urlopen(request, timeout=90) as response, temporary.open("wb") as target:
                    while block := response.read(1024 * 1024):
                        total += len(block)
                        if total > MAX_ARCHIVE:
                            raise UpstreamError("Upstream archive exceeds the review limit")
                        target.write(block)
                temporary.replace(archive)
            finally:
                temporary.unlink(missing_ok=True)
        wanted = set(self.integration.mappings) | set(self.integration.raw["bindingSources"]) | self.extra_paths
        wanted.update(path for path in self.files(revision) if any(term in path.lower() for term in ("keybind", "shortcuts", "/bindings/")) and not path.endswith(".md"))
        snapshot = {}
        with tarfile.open(archive) as source:
            for member in source:
                parts = member.name.split("/", 1)
                if len(parts) != 2 or parts[1] not in wanted:
                    continue
                path = parts[1]
                if self.files(revision).get(path, ("", ""))[0] not in ("100644", "100755"):
                    continue
                if member.size > MAX_BLOB:
                    continue
                if path in snapshot or not member.isfile():
                    raise UpstreamError(f"Unsafe or oversized mapped upstream file: {path}")
                with source.extractfile(member) as stream:
                    data = stream.read(MAX_BLOB + 1)
                mode, oid = self.files(revision).get(path, ("", ""))
                blob = hashlib.sha1(b"blob " + str(len(data)).encode() + b"\0" + data).hexdigest()
                if mode not in ("100644", "100755") or blob != oid:
                    raise UpstreamError(f"Upstream archive does not match pinned git blob: {path}")
                snapshot[path] = data
        self.snapshots[revision] = snapshot

    def read(self, revision: str, path: str) -> bytes | None:
        record = self.files(revision).get(path)
        if record is None:
            return None
        if record[0] not in ("100644", "100755"):
            raise UpstreamError(f"Mapped upstream symlink/submodule refused: {path}")
        if self.local:
            data = self.run("show", f"{revision}:{path}").stdout
            if len(data) > MAX_BLOB:
                raise UpstreamError("Mapped blob exceeds the review limit")
            return data
        if revision in self.snapshots and path not in self.snapshots[revision]:
            self.extra_paths.add(path)
            del self.snapshots[revision]
        if revision not in self.snapshots:
            self.extra_paths.add(path)
            self.load_snapshot(revision)
        if path not in self.snapshots[revision]:
            raise UpstreamError(f"Mapped file missing from verified archive: {path}")
        return self.snapshots[revision][path]

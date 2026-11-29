from __future__ import annotations

from dataclasses import dataclass
import fnmatch
import json
from pathlib import Path, PurePosixPath
import re


CONFIG = "data/upstream/integration.json"
REPORT = "data/upstream/report.json"
ANNOUNCEMENT = "data/upstream/UPDATE.md"
CREDITS = "data/upstream/credits.json"
SHA = re.compile(r"[0-9a-f]{40}")


class UpstreamError(ValueError):
    pass


def safe_path(value: str) -> bool:
    return isinstance(value, str) and bool(value) and not value.startswith("/") and not any(
        x in value for x in ("\\", "\0", "\r", "\n", "//")) and all(x not in ("", ".", "..") for x in value.split("/"))


def local_path(item: Path, relative: str) -> Path:
    if not safe_path(relative):
        raise UpstreamError(f"Unsafe item path: {relative!r}")
    current = item
    for part in PurePosixPath(relative).parts:
        current = current / part
        if current.is_symlink():
            raise UpstreamError(f"Symlinked item path: {relative}")
    return current


@dataclass(frozen=True)
class Integration:
    raw: dict
    enabled: bool
    repository: str
    branch: str
    revision: str
    mappings: dict[str, str]

    @classmethod
    def parse(cls, value: dict) -> "Integration":
        fields = {"schema", "enabled", "reason", "repository", "branch", "revision", "roots", "mappings", "protected", "excluded", "bindingSources"}
        if not isinstance(value, dict) or set(value) != fields or type(value["schema"]) is not int or value["schema"] != 1:
            raise UpstreamError("Invalid integration fields/schema")
        if type(value["enabled"]) is not bool or not isinstance(value["reason"], str) or (not value["enabled"] and not value["reason"].strip()):
            raise UpstreamError("Disabled integrations need a repair reason")
        if not isinstance(value["repository"], str) or not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_.-]*/[A-Za-z0-9][A-Za-z0-9_.-]*", value["repository"]):
            raise UpstreamError("Expected a public GitHub owner/repository")
        if not isinstance(value["revision"], str) or not SHA.fullmatch(value["revision"]):
            raise UpstreamError("Expected a full pinned revision")
        branch = value["branch"]
        if not isinstance(branch, str) or not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_./-]*", branch) or ".." in branch or branch.endswith(("/", ".", ".lock")):
            raise UpstreamError("Invalid tracked branch")
        for name in ("roots", "protected", "bindingSources"):
            if not isinstance(value[name], list) or any(not isinstance(p, str) or not safe_path(p.rstrip("/")) for p in value[name]):
                raise UpstreamError(f"Invalid {name} paths")
        mappings = value["mappings"]
        if not isinstance(mappings, dict) or any(not isinstance(v, str) for v in mappings.values()) or len(set(mappings.values())) != len(mappings):
            raise UpstreamError("Each local file needs exactly one upstream owner")
        for upstream, target in mappings.items():
            if not safe_path(upstream) or not safe_path(target) or not target.startswith(("qml/", "bin/", "data/")) or target.startswith("data/upstream/") or target == "data/keybindings.json":
                raise UpstreamError(f"Unsafe source map: {upstream!r} -> {target!r}")
        if not isinstance(value["excluded"], dict) or any(not safe_path(p) or not isinstance(reason, str) or not reason.strip() for p, reason in value["excluded"].items()):
            raise UpstreamError("Excluded source paths require a reason")
        return cls(value, value["enabled"], value["repository"], branch, value["revision"], mappings)

    @classmethod
    def load(cls, item: Path) -> "Integration":
        try:
            return cls.parse(json.loads(local_path(item, CONFIG).read_text()))
        except (OSError, json.JSONDecodeError) as error:
            raise UpstreamError(f"Cannot load {item.name}/{CONFIG}: {error}") from error

    def protected(self, path: str) -> bool:
        return any(fnmatch.fnmatchcase(path, pattern) for pattern in self.raw["protected"])

    def tracked(self, path: str) -> bool:
        return any(path.startswith(root) for root in self.raw["roots"])

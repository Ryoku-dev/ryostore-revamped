from __future__ import annotations

from dataclasses import dataclass, field
import hashlib
from pathlib import Path
import subprocess
import tempfile

from .model import Integration, UpstreamError, local_path


@dataclass
class UpdatePlan:
    previous: str
    candidate: str
    revision: str
    disabled: bool = False
    writes: dict[str, bytes | None] = field(default_factory=dict)
    blockers: list[str] = field(default_factory=list)
    changes: list[dict] = field(default_factory=list)
    commits: list[dict] = field(default_factory=list)
    binding_changes: list[dict] = field(default_factory=list)


def merge_bytes(base: bytes | None, ours: bytes | None, theirs: bytes | None) -> tuple[bytes | None, str | None]:
    if ours == theirs or base == theirs:
        return ours, None
    if base == ours:
        return theirs, None
    if base is None or ours is None or theirs is None:
        return None, "add/delete conflicts with local contribution"
    if any(b"\0" in content for content in (base, ours, theirs)):
        return None, "binary changes require review"
    with tempfile.TemporaryDirectory(prefix="ryoku-merge-") as directory:
        files = [Path(directory) / name for name in ("ours", "base", "upstream")]
        for path, content in zip(files, (ours, base, theirs)):
            path.write_bytes(content)
        result = subprocess.run(["git", "merge-file", "-p", *(str(p) for p in files)], capture_output=True)
    if result.returncode:
        return None, "overlapping upstream and local edits" if result.returncode > 0 else "merge failed"
    return result.stdout, None


def components(path: str) -> list[str]:
    result = [name for name in ("bar", "dock", "launcher", "desktop", "guide", "settings", "services") if name in path.lower()]
    return result or ["shared"]


def plan_update(item: Path, integration: Integration, source) -> UpdatePlan:
    result = UpdatePlan(integration.revision, source.head, integration.revision)
    if not integration.enabled:
        result.disabled = True
        result.blockers.append(integration.raw["reason"])
        return result
    if not source.ancestor(integration.revision, source.head):
        result.blockers.append("Upstream history was rewritten or diverged from the pin")
        return result
    if integration.revision == source.head:
        return result
    result.commits = source.commits(integration.revision, source.head)
    for change in source.changes(integration.revision, source.head):
        old, new, status = change["old"], change["new"], change["status"]
        target = integration.mappings.get(old)
        row = dict(change, local=target, components=components(target or new), disposition="outside port")
        result.changes.append(row)
        binding_path = lambda p: any(term in p.lower() for term in ("keybind", "shortcuts", "/bindings/")) and not p.endswith(".md")
        if old in integration.raw["bindingSources"] or new in integration.raw["bindingSources"] or binding_path(new):
            result.binding_changes.append(row)
            import json
            ledger = item / "data/keybindings.json"
            from ..keybindings import reviewed_source
            from ..keybindings import binding_inventory
            reviewed = json.loads(ledger.read_text()) if ledger.exists() else {}
            incoming = source.read(source.head, new) if status != "D" else None
            previous = source.read(integration.revision, old)
            row["previousInventory"] = binding_inventory(old, previous or b"")
            row["incomingInventory"] = binding_inventory(new, incoming or b"")
            if incoming is None or not reviewed_source(reviewed, new, incoming):
                result.blockers.append(f"Keybinding source changed; review and announce all bindings: {new}")
        if new.rsplit("/", 1)[-1].upper().split(".")[0] in ("LICENSE", "COPYING", "NOTICE"):
            result.blockers.append(f"Upstream licence/notice changed; review and preserve credit: {new}")
        if old in integration.raw["excluded"] or new in integration.raw["excluded"]:
            row["disposition"] = "excluded: " + integration.raw["excluded"].get(old, integration.raw["excluded"].get(new, ""))
            continue
        if status.startswith("R") or status.startswith("C"):
            if target or integration.tracked(new):
                result.blockers.append(f"Upstream rename/copy needs mapping review: {old} -> {new}")
            continue
        if not target:
            if integration.tracked(new):
                row["disposition"] = "unmapped"
                result.blockers.append(f"Unmapped upstream file requires porting review: {new}")
            continue
        path = local_path(item, target)
        if integration.protected(target):
            row["disposition"] = "Ryoku-owned adapter"
            result.blockers.append(f"Protected Ryoku adapter changed upstream: {new} -> {target}")
            continue
        if path.exists() and not path.is_file():
            raise UpstreamError(f"Not a regular local source file: {target}")
        try:
            base = source.read(integration.revision, old)
            theirs = source.read(source.head, new) if status != "D" else None
        except UpstreamError as error:
            row["disposition"] = "manual review"
            result.blockers.append(f"{target}: {error}")
            continue
        if row not in result.binding_changes:
            from ..keybindings import binding_inventory, reviewed_source
            before_bindings = binding_inventory(old, base or b"")
            after_bindings = binding_inventory(new, theirs or b"")
            if before_bindings or after_bindings:
                import json
                result.binding_changes.append(row)
                row["previousInventory"] = before_bindings
                row["incomingInventory"] = after_bindings
                path_to_ledger = item / "data/keybindings.json"
                ledger = json.loads(path_to_ledger.read_text()) if path_to_ledger.exists() else {}
                if theirs is None or not reviewed_source(ledger, new, theirs):
                    result.blockers.append(f"Shortcut definitions in mapped source require porting review: {new}")
        ours = path.read_bytes() if path.exists() else None
        merged, problem = merge_bytes(base, ours, theirs)
        if problem:
            row["disposition"] = "conflict"
            result.blockers.append(f"{target}: {problem}")
        else:
            from ..keybindings import reserved_registrations
            for chord in reserved_registrations(target, merged or b""):
                result.blockers.append(f"{target}: item must not register reserved Ryoku chord {chord}")
            row["disposition"] = "merged; local changes preserved"
            if merged != ours:
                result.writes[target] = merged
    if result.blockers:
        result.writes.clear()
    else:
        result.revision = source.head
    return result

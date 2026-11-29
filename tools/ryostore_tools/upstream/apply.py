from __future__ import annotations

import json
from pathlib import Path
import re

from .merge import UpdatePlan
from .model import ANNOUNCEMENT, CONFIG, CREDITS, REPORT, Integration, UpstreamError, local_path
from .report import json_bytes, local_commits, markdown, record
from .repository import preflight_outputs


def apply_plan(root: Path, item: Path, integration: Integration, plan: UpdatePlan, validate=None, generate=None) -> dict:
    if plan.disabled:
        raise UpstreamError("Disabled integration: " + integration.raw["reason"])
    if generate:
        preflight_outputs(root)
    contributors = local_commits(root, item)
    report = record(plan, integration, contributors)
    if plan.previous == plan.candidate and not plan.blockers:
        return report
    writes = dict(plan.writes)
    if not plan.blockers:
        updated = dict(integration.raw, revision=plan.candidate)
        writes[CONFIG] = json_bytes(updated)
        metadata = (item / "item.toml").read_text()
        version = re.search(r'^version = "(\d+)\.(\d+)\.(\d+)"$', metadata, re.MULTILINE)
        if not version:
            raise UpstreamError("Cannot safely bump the port's patch version")
        new_version = f"{version[1]}.{version[2]}.{int(version[3]) + 1}"
        metadata = metadata[:version.start()] + f'version = "{new_version}"' + metadata[version.end():]
        if not re.search(r"^downloadPaused\s*=", metadata, re.MULTILINE):
            first_table = re.search(r"^\[", metadata, re.MULTILINE)
            offset = first_table.start() if first_table else len(metadata)
            metadata = metadata[:offset] + 'downloadPaused = true\ndownloadPauseReason = "Upstream update awaits native, resource and owner acceptance."\n\n' + metadata[offset:]
        else:
            metadata = re.sub(r"^downloadPaused\s*=.*$", "downloadPaused = true", metadata, flags=re.MULTILINE)
            reason = 'downloadPauseReason = "Upstream update awaits native, resource and owner acceptance."'
            if re.search(r"^downloadPauseReason\s*=", metadata, re.MULTILINE):
                metadata = re.sub(r"^downloadPauseReason\s*=.*$", reason, metadata, count=1, flags=re.MULTILINE)
            else:
                metadata = metadata.replace("downloadPaused = true", "downloadPaused = true\n" + reason, 1)
        writes["item.toml"] = metadata.encode()
    previous_credits = json.loads((item / CREDITS).read_text()) if (item / CREDITS).exists() else {"schema": 1, "upstream": [], "local": []}
    for field, rows in (("upstream", plan.commits), ("local", contributors)):
        merged = {row["sha"]: row for row in previous_credits[field]}
        merged.update({row["sha"]: row for row in rows})
        previous_credits[field] = list(merged.values())
    writes[CREDITS] = json_bytes(previous_credits)
    writes[REPORT] = json_bytes(report)
    writes[ANNOUNCEMENT] = markdown(item.name, report).encode()
    originals = {}

    def write(path, data):
        path = local_path(root, path.relative_to(root).as_posix())
        if path not in originals:
            originals[path] = (path.read_bytes(), path.stat().st_mode & 0o777) if path.exists() else None
        path.parent.mkdir(parents=True, exist_ok=True)
        if data is None:
            path.unlink(missing_ok=True)
        else:
            path.write_bytes(data)
            path.chmod(originals[path][1] if originals[path] else 0o644)

    try:
        for relative, data in writes.items():
            write(local_path(item, relative), data)
        if validate:
            validate()
        if generate:
            for path, data in generate().items():
                if not path.is_file() or path.read_bytes() != data:
                    write(path, data)
    except Exception:
        for path, original in originals.items():
            if original is None:
                path.unlink(missing_ok=True)
            else:
                path.write_bytes(original[0])
                path.chmod(original[1])
        raise
    return report

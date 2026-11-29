from __future__ import annotations

from dataclasses import asdict
import html
import json
from pathlib import Path
import subprocess

from .merge import UpdatePlan
from .model import Integration


def json_bytes(value) -> bytes:
    return (json.dumps(value, indent=2, sort_keys=True, ensure_ascii=False) + "\n").encode()


def local_commits(root: Path, item: Path) -> list[dict]:
    result = subprocess.run(["git", "-C", str(root), "log", "--format=%H%x00%an%x00%s", "--", item.relative_to(root).as_posix()], capture_output=True, text=True)
    if result.returncode:
        return []
    rows = []
    for line in result.stdout.splitlines():
        sha, author, subject = line.split("\0", 2)
        if author == "github-actions[bot]":
            continue
        rows.append({"sha": sha, "author": author, "subject": subject})
    return rows


def record(plan: UpdatePlan, integration: Integration, contributors: list[dict]) -> dict:
    return {"schema": 1, "repository": integration.repository, "previous": plan.previous,
            "candidate": plan.candidate, "acceptedRevision": plan.revision,
            "disabled": plan.disabled, "blockers": plan.blockers, "changes": plan.changes,
            "upstreamCommits": plan.commits, "localCommits": contributors,
            "keybindingChanges": plan.binding_changes, "automaticMerge": False,
            "acceptance": {"native": "not run by updater", "measurements": "requires current record", "owner": "required"}}


def inline(value: str) -> str:
    value = value if len(value) <= 512 else value[:509] + "..."
    return html.escape(value.replace("`", "'").replace("\n", " ").replace("|", "\\|")).replace("@", "@\u200b")


def markdown(item_id: str, report: dict) -> str:
    lines = [f"## Upstream update: {item_id}", "",
             f"Source: [{report['repository']}](https://github.com/{report['repository']}).",
             f"[{report['previous'][:12]} → {report['candidate'][:12]}](https://github.com/{report['repository']}/compare/{report['previous']}...{report['candidate']})", "",
             "Ryoku adapters and contributor edits are preserved by a mapped three-way merge. "
             "No automatic merge or installation is enabled.", "",
             "### Review and acceptance", ""]
    lines += [f"- {inline(problem)}" for problem in report["blockers"][:30]] or ["- Text merges are clean; native behavior still requires verification."]
    if len(report["blockers"]) > 30:
        lines.append(f"- All {len(report['blockers'])} blockers are retained in `data/upstream/report.json`.")
    lines += ["- [ ] Verify independent/full/mixed entry loading and complete unload.",
              "- [ ] Verify Settings palette and Ryoku/authored design modes.",
              "- [ ] Review keybinding ports and announce remaps/exclusions.",
              "- [ ] Capture changed UI and run version-matched resource measurements.",
              "- [ ] Owner review; downloads stay paused until accepted.", "",
              "### Ryoku-owned shortcuts", "",
              "| Shortcut | Owner/action |", "| --- | --- |",
              "| Super+W | Ryogami wallpaper picker |", "| Super+V | Ryoku clipboard |",
              "| Super+Escape | Ryoku control menu |", "| Super+, | Ryoku Hub |", "",
              "The item’s `data/KEYBINDINGS.md` records each port, remap, exclusion and outstanding definition.", "",
              "### Affected files and components", "", "| Source | Port | Components | Result |", "| --- | --- | --- | --- |"]
    for row in report["changes"][:45]:
        lines.append(f"| {inline(row['new'])} | {inline(row.get('local') or 'outside port')} | {inline(', '.join(row['components']))} | {inline(row['disposition'])} |")
    if len(report["changes"]) > 45:
        lines.append(f"\nAll {len(report['changes'])} file changes are retained in `data/upstream/report.json`.")
    if report["keybindingChanges"]:
        lines += ["", "### Changed shortcut definitions", ""]
        for row in report["keybindingChanges"]:
            old = {r["definition"] for r in row.get("previousInventory", [])}
            new = {r["definition"] for r in row.get("incomingInventory", [])}
            lines.append(f"- {inline(row['new'])}: {len(new - old)} added/changed, {len(old - new)} removed/changed definitions. Full old/new inventories are in the report.")
    lines += ["", "### Contributor credit", "", "Upstream commits (original authors and links):", ""]
    for commit in report["upstreamCommits"][:100]:
        lines.append(f"- [{commit['sha'][:12]}]({commit['url']}) — {inline(commit['author'])}: {inline(commit['subject'])}")
    if len(report["upstreamCommits"]) > 100:
        lines.append("- The complete commit/author list is in `data/upstream/credits.json` and the report.")
    authors = sorted({c["author"] for c in report["localCommits"]})
    lines += ["", "Local port contributors: " + (", ".join(inline(a) for a in authors) or "see existing repository history and NOTICE") + ".",
              "Original licences and notices are retained. Credit is recorded without attribution trailers.", ""]
    body = "\n".join(lines)
    if len(body) > 60000:
        body = body[:58000] + "\n\nFull analysis and credits are retained in the committed report.\n"
    return body

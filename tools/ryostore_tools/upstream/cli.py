from __future__ import annotations

import argparse
import json
import os
from pathlib import Path
import re
import subprocess
import sys

from ..catalogue import ID_PATTERN, generate_category, load_item
from ..keybindings import item_keybinding_problems
from .apply import apply_plan
from .github import GitHub
from .model import ANNOUNCEMENT, CONFIG, Integration, UpstreamError, local_path
from .report import json_bytes, local_commits, markdown, record
from .repository import advance_branch, check_policy, commit_candidate, preflight_outputs, publication_pending
from .source import GitSource


def item_path(root: Path, item_id: str) -> Path:
    if not ID_PATTERN.fullmatch(item_id):
        raise UpstreamError("Invalid subshell id")
    item = local_path(root, "subshells/" + item_id)
    if not local_path(item, "item.toml").is_file():
        raise UpstreamError("Unknown subshell")
    return item


def output(name: str, value: str) -> None:
    if file := os.environ.get("GITHUB_OUTPUT"):
        with open(file, "a") as target:
            target.write(name + "=" + value + "\n")


def run(args) -> int:
    if not re.fullmatch(r"[A-Za-z0-9][A-Za-z0-9_./-]*", args.base) or ".." in args.base:
        raise UpstreamError("Invalid target branch")
    root = Path(args.root).resolve()
    item = item_path(root, args.item)
    integration = Integration.load(item)
    if not integration.enabled:
        if args.command == "publish":
            raise UpstreamError("Disabled integration: " + integration.raw["reason"])
        print(f"{item.name}: disabled — {integration.raw['reason']}")
        output("changed", "false")
        output("publish", "false")
        return 0
    if args.command == "publish":
        body = (item / ANNOUNCEMENT).read_text()
        client = GitHub(os.environ.get("GITHUB_REPOSITORY", ""), os.environ.get("GH_TOKEN", ""))
        pr = client.publish(root, item.name, f"upstream/{item.name}", args.base, body)
        print(pr["html_url"])
        return 0
    merge_problem = None
    if args.command == "prepare":
        try:
            advance_branch(root, f"origin/{args.base}", item.name)
        except UpstreamError as error:
            if "merge conflicts" not in str(error):
                raise
            merge_problem = str(error)
        integration = Integration.load(item)
        check_policy(root, f"origin/{args.base}", item.name, integration)
        preflight_outputs(root)
    source = GitSource(Path(args.cache).expanduser(), integration)
    from .merge import plan_update
    plan = plan_update(item, integration, source)
    if merge_problem:
        plan.blockers.append(merge_problem)
    relevant = plan.blockers or any(r["local"] or r["disposition"] == "unmapped" for r in plan.changes)
    if args.command == "prepare" and ((plan.previous == plan.candidate and not merge_problem) or not relevant):
        print(f"{item.name}: no port update")
        output("changed", "false")
        output("publish", "true" if publication_pending(root, f"origin/{args.base}", item.name) else "false")
        return 0
    plan.blockers.extend(item_keybinding_problems(item, acceptance=True))
    if plan.blockers:
        plan.writes.clear()
        plan.revision = plan.previous
    report = record(plan, integration, local_commits(root, item))
    if args.command == "inspect":
        folder = Path(args.out)
        folder.mkdir(parents=True, exist_ok=True)
        (folder / "report.json").write_bytes(json_bytes(report))
        (folder / "UPDATE.md").write_text(markdown(item.name, report))
        print(json.dumps({"item": item.name, "old": plan.previous, "candidate": plan.candidate, "commits": len(plan.commits), "changes": len(plan.changes), "blockers": len(plan.blockers), "report": str(folder / "report.json")}))
        return 0
    try:
        report = apply_plan(root, item, integration, plan, lambda: load_item(root, "subshells", item), lambda: generate_category(root, "subshells"))
    except Exception as error:
        plan.blockers.append(f"Candidate static validation failed: {error}")
        plan.writes.clear()
        plan.revision = plan.previous
        report = apply_plan(root, item, integration, plan, lambda: load_item(root, "subshells", item), lambda: generate_category(root, "subshells"))
    changed = commit_candidate(root, item.name, plan.candidate, bool(plan.blockers))
    output("changed", "true" if changed else "false")
    output("publish", "true" if publication_pending(root, f"origin/{args.base}", item.name) else "false")
    print(json.dumps({"item": item.name, "changed": changed, "blockers": len(report["blockers"]), "pinAdvanced": plan.revision != plan.previous}))
    if summary := os.environ.get("GITHUB_STEP_SUMMARY"):
        with open(summary, "a") as target:
            target.write(markdown(item.name, report))
    return 0


def main(argv=None) -> int:
    parser = argparse.ArgumentParser(description="Inspect and prepare protected upstream updates without running upstream code")
    parser.add_argument("command", choices=("inspect", "prepare", "publish"))
    parser.add_argument("item")
    parser.add_argument("--root", default=str(Path(__file__).resolve().parents[3]))
    parser.add_argument("--base", default="main")
    parser.add_argument("--cache", default=str(Path.home() / ".cache/ryostore-upstream"))
    parser.add_argument("--out", default="upstream-report")
    args = parser.parse_args(argv)
    try:
        return run(args)
    except (OSError, ValueError, RuntimeError, subprocess.SubprocessError) as error:
        print(f"upstream: {error}", file=sys.stderr)
        return 1

#!/usr/bin/env python3
from __future__ import annotations

import argparse
import hashlib
from pathlib import Path
import re
import shutil
import sys

from ryostore_tools.catalogue import CATEGORIES, ID_PATTERN


REPO_ROOT = Path(__file__).resolve().parent.parent
CATEGORY_ALIASES = {"subshell": "subshells", "subshells": "subshells"}
TEMPLATE_NAMES = {"subshells": "subshell"}


def display_name(item_id: str) -> str:
    return " ".join(part.capitalize() for part in item_id.split("-"))


def contribution_id(item_id: str, kind: str) -> str:
    suffix = "-" + kind
    if ID_PATTERN.fullmatch(item_id + suffix):
        return item_id + suffix
    digest = hashlib.sha256(item_id.encode()).hexdigest()[:8]
    prefix = item_id[:31 - len(suffix) - len(digest) - 1].rstrip("-")
    return f"{prefix}-{digest}{suffix}"


def scaffold(root: Path, category_arg: str, item_id: str, *, bar_only: bool = False) -> Path:
    category = CATEGORY_ALIASES.get(category_arg)
    if category not in CATEGORIES:
        raise ValueError(f"unknown category {category_arg!r}")
    if not ID_PATTERN.fullmatch(item_id):
        raise ValueError("id must match ^[a-z][a-z0-9-]{1,30}$")
    source = root / "templates" / TEMPLATE_NAMES[category]
    destination = root / category / item_id
    if destination.exists():
        raise ValueError(f"{category}/{item_id} already exists")
    shutil.copytree(source, destination)
    name = display_name(item_id)
    item_path = destination / "item.toml"
    item_text = item_path.read_text(encoding="utf-8")
    placeholder = re.escape(f"example-{TEMPLATE_NAMES[category]}") + r"(?:-(dock|launcher))?"
    item_text = re.sub(placeholder, lambda match: contribution_id(item_id, match[1]) if match[1] else item_id, item_text)
    item_text = re.sub(r'^id = ".*"$', f'id = "{item_id}"', item_text, count=1, flags=re.MULTILINE)
    item_text = re.sub(r'^name = ".*"$', f'name = "{name}"', item_text, count=1, flags=re.MULTILINE)
    if bar_only:
        item_text = item_text.split("[shell.preset]", 1)[0]
        item_text = item_text.replace("standaloneBar = true", "standaloneBar = true\ncomponentsOnly = true")
        item_text = re.sub(r'^summary = .*$', 'summary = "An independent bar component"', item_text, flags=re.MULTILINE)
        item_text = re.sub(r'^description = .*$', 'description = "A bar hosted independently by Ryoku."', item_text, flags=re.MULTILINE)
        item_text = re.sub(r'^tags = .*$', 'tags = ["bar"]', item_text, flags=re.MULTILINE)
        shutil.rmtree(destination / "qml/dock")
        shutil.rmtree(destination / "qml/launcher")
        shutil.rmtree(destination / "qml/shared")
    item_path.write_text(item_text, encoding="utf-8")
    readme = destination / "README.md"
    if readme.is_file():
        lines = readme.read_text(encoding="utf-8").splitlines()
        if lines and lines[0].startswith("# "):
            lines[0] = f"# {name}"
            readme.write_text("\n".join(lines) + "\n", encoding="utf-8")
    return destination


def main(argv: list[str] | None = None) -> int:
    parser = argparse.ArgumentParser(description="Create an item from a catalogue template.")
    parser.add_argument("category")
    parser.add_argument("id")
    parser.add_argument("--bar-only", action="store_true", help="Start with only an independent bar in the same subshell catalogue")
    args = parser.parse_args(argv)
    try:
        destination = scaffold(REPO_ROOT, args.category, args.id, bar_only=args.bar_only)
    except (OSError, ValueError) as error:
        print(error, file=sys.stderr)
        return 1
    print(destination.relative_to(REPO_ROOT))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

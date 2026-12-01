"""Ambxst layout presets (one folder per preset) to Ryoku `preset` data.

`assets/presets/<Name>/` holds one JSON file per config domain (`bar.json`,
`dock.json`, ...) plus `info.json` (`author`, `authorUrl`). Each domain file is
flattened to dotted keys under its domain, the way 0xta's generated Config reads
them (`bar.position`), and written under the entry's shell.json `prefix`
(`oxta.bar.position`). `drop` names domains or dotted keys left out, each with a
reason; every other key is carried, so a new upstream key is never lost. A key
Ryoku protects (palette, light/dark, design) fails the run. The author becomes
the preset's description. Ids and component selections are derive's: see
`rename` and `components`.
"""
from __future__ import annotations

from pathlib import Path

from ...platform import protected_setting
from .model import DeriveError, Extraction, Preset, check_keys, load_json, slug, text
from .presets import SETTING, _flatten, _table

OUTPUT = "preset"
ENTRY_KEYS = {"prefix", "drop"}
INFO = "info"
INFO_KEYS = {"author", "authorUrl"}


def _matches(key: str, pattern: str) -> bool:
    return key == pattern or key.startswith(pattern + ".")


def extract(source, entry: dict) -> Extraction:
    drop = _table(entry, "drop")
    prefix = text(entry.get("prefix", ""), "derive.prefix")
    if prefix and not SETTING.fullmatch(prefix):
        raise DeriveError(f"derive.prefix: {prefix!r} is not a dotted shell.json key")
    folders: dict[str, dict[str, Path]] = {}
    for path in source.files(entry["from"], entry.get("local")):
        if path.suffix != ".json":
            raise DeriveError(f"{entry['from']} ({path.parent.name}/{path.name}): expected a JSON domain file")
        folders.setdefault(path.parent.name, {})[path.stem] = path
    result = Extraction(presets=[])
    used: set[str] = set()
    for name, files in sorted(folders.items()):
        if not name.strip():
            raise DeriveError(f"{entry['from']}: preset folder has no name")
        description = ""
        if INFO in files:
            label = f"{entry['from']} ({name}/{INFO}.json)"
            info = check_keys(load_json(files.pop(INFO), label), INFO_KEYS, label)
            if "author" in info:
                description = f"By {text(info['author'], f'{label}.author').strip()}."
        settings: dict = {}
        for domain, path in sorted(files.items()):
            label = f"{entry['from']} ({name}/{path.name})"
            if not SETTING.fullmatch(domain) or "." in domain:
                raise DeriveError(f"{label}: {domain!r} is not a config domain name")
            value = load_json(path, label)
            if not isinstance(value, dict):
                raise DeriveError(f"{label}: expected an object")
            for key, item in _flatten(value, domain).items():
                dropped = [pattern for pattern in drop if _matches(key, pattern)]
                if dropped:
                    used.update(dropped)
                    continue
                if not SETTING.fullmatch(key):
                    raise DeriveError(f"{label}: key {key!r} is not a dotted setting name")
                full = f"{prefix}.{key}" if prefix else key
                if protected_setting(full):
                    raise DeriveError(f"{label}: key {full!r} is a setting presets may not write; drop it with a reason")
                settings[full] = item
        if not settings:
            raise DeriveError(f"{entry['from']} ({name}): the preset carries no settings")
        result.presets.append(Preset(slug(name), name, settings, description))
    for pattern in sorted(set(drop) - used):
        result.warnings.append(f"derive.drop.{pattern}: matches no preset key")
    return result

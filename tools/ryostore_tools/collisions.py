"""Names an item may not take from Ryoku: IPC targets Ryoku's shell answers, and
global shortcuts in Ryoku's appid. A store item runs in the same shell process, so
a duplicate target or shortcut silently steals Ryoku's own."""
from __future__ import annotations

from pathlib import Path
import re

from .behaviour import _line, _mask_c_like, _matching, _statements
from .platform import RYOKU_IPC_TARGETS, RYOKU_SHORTCUT_APPID, RYOKU_SHORTCUTS


_OBJECT = re.compile(r"(?<![\w.$])(?:[A-Za-z_]\w*\.)*(BusIpcHandler|IpcHandler|GlobalShortcut)\s*\{")
_LITERAL = re.compile(r"\"((?:\\.|[^\"\\\n])*)\"|'((?:\\.|[^'\\\n])*)'")


def _literals(expression: str | None) -> list[str]:
    return [match.group(1) if match.group(1) is not None else match.group(2) for match in _LITERAL.finditer(expression or "")]


def platform_name_problems(label: str, files: list[tuple[str, Path]]) -> list[str]:
    problems: list[str] = []
    for relative, path in files:
        if path.suffix != ".qml":
            continue
        text = path.read_text(encoding="utf-8", errors="replace")
        if "IpcHandler" not in text and "GlobalShortcut" not in text:
            continue
        code, masked = _mask_c_like(text)
        for match in _OBJECT.finditer(masked):
            open_index = match.end() - 1
            props = _statements(code, masked, open_index + 1, _matching(masked, open_index))
            where = f"{label}/{relative}:{_line(code, match.start(1))}"
            if match.group(1) != "GlobalShortcut":
                for target in _literals(props.get("target")):
                    if target in RYOKU_IPC_TARGETS:
                        problems.append(f"{where}: IPC target {target!r} belongs to Ryoku; prefix it with the item id")
                continue
            if RYOKU_SHORTCUT_APPID not in _literals(props.get("appid")):
                continue
            names = [name for name in _literals(props.get("name")) if name in RYOKU_SHORTCUTS]
            owner = f"Ryoku's {names[0]!r} shortcut" if names else "Ryoku's shortcuts"
            problems.append(f"{where}: GlobalShortcut appid {RYOKU_SHORTCUT_APPID!r} is reserved for {owner}; keep the default appid")
    return problems

## Upstream update: hakuspace

- [hakuimaku/hakuspace](https://github.com/hakuimaku/hakuspace): [1cc1afbb7ba2 → f8ed7f74fb79](https://github.com/hakuimaku/hakuspace/compare/1cc1afbb7ba2812cb84eac2f104396769de30f50...f8ed7f74fb79ef7b5d496b2422a6cc3f9da56aba) (pin kept)

Upstream is merged per file after the item's import transforms. A conflicting file keeps its previous local content and is listed below; the pin advances regardless. `build.py --check` fails until every conflict is resolved. No automatic merge or installation is enabled.

### Blockers

- Candidate static validation failed: subshells/hakuspace/data/presets/hakuspace-green-light.json: derived file is stale; regenerate it with tools/upstream.py subshells/hakuspace/data/presets/hakuspace-green.json: derived file is stale; regenerate it with tools/upstream.py subshells/hakuspace/data/presets/hakuspace-grey-light.json: derived file is stale; regenerate it with tools/upstream.py subshells/hakuspace/data/presets/hakuspace-grey.json: derived file is stale; regenerate it with tools/upstream.py sub...

### Review and acceptance

- [ ] Verify independent/full/mixed entry loading and complete unload.
- [ ] Verify Settings palette and Ryoku/authored design modes.
- [ ] Review keybinding ports and announce remaps/exclusions.
- [ ] Capture changed UI and run version-matched resource measurements.
- [ ] Owner review; downloads stay paused until accepted.

### Ryoku platform shortcuts

Items never bind these chords; Ryoku routes them to the selected component.

| Shortcut | Ryoku command |
| --- | --- |
| SUPER+W | `ryogami wallpaper ui` |
| SUPER+V | `ryoku-shell clipboard` |
| SUPER+ESCAPE | `ryoku-shell quicksettings` |
| SUPER+COMMA | `ryoku-shell hub open` |
| SUPER+PERIOD | `ryoku-shell subshell-settings` |
| SUPER+SPACE | `ryoku-shell launcher` |
| SUPER+K | `ryoku-shell cheatsheet` |
| SUPER+TAB | `ryoku-shell overview` |
| SUPER+L | `ryoku-shell lock` |

The item’s `data/KEYBINDINGS.md` records each port, remap, exclusion and outstanding definition. Compositor keymaps are excluded automatically; only global shortcut and IPC definitions need a decision.

### Affected files and components

| Source | Port | Components | Result |
| --- | --- | --- | --- |
| README.md | outside port | shared | excluded: Upstream documentation and screenshots; README.md credits the project and links them. |
| assets/screenshot/hikai-3.webp | outside port | shared | excluded: Upstream documentation and screenshots; README.md credits the project and links them. |

### Contributor credit

Upstream commits (original authors and links):

- [f8ed7f74fb79](https://github.com/hakuimaku/hakuspace/commit/f8ed7f74fb79ef7b5d496b2422a6cc3f9da56aba) — hakuimaku: update README screenshot

Local port contributors: carlos.
Original licences and notices are retained. Credit is recorded without attribution trailers.

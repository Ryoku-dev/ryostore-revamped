# Example Subshell

The full starter supplies an independent bar, app-strip dock and searchable
launcher; its preset selects all three. With `--bar-only`, only the bar and
its shared dependencies remain, `componentsOnly = true`, and no full preset
is declared. Keep folders only for parts this item actually implements.
Start unlisted and replace
the starter preview with a real native capture before submission.

```text
qml/
├── bar/Main.qml          # bar only; requests the user's selected launcher
├── dock/Main.qml         # app strip, loaded only when its dock is selected
├── launcher/Main.qml     # show/hide/toggle controller; no bar dependency
├── launcher/Preview.qml  # visual-only preview
└── shared/LauncherBody.qml
```

`item.toml` declares entries and the full preset. `tools/new.py` gives contributed
IDs the new item prefix so separate scaffolds do not collide. Adapt the actual
parts rather than keeping a sample feature your design does not have.

Read [the tutorial](../../docs/modular-subshells.md),
[porting guide](../../docs/porting.md) and [capture guide](../../docs/showcases.md).
Describe upstream commit/licence, dependencies, settings and migration paths,
component boundaries, native checks and future maintenance here.

`data/keybindings.json` keeps the four Ryoku-owned routes. Inventory each
upstream/local global shortcut, port its command or justify its exclusion, and
regenerate `data/KEYBINDINGS.md` with `tools/keybindings.py announce`. Follow the
[upstream maintenance contract](../../docs/upstream-maintenance.md) to preserve
local features and contributor credit through updates.

Run `python3 tools/build.py subshells/<id>` and `python3 tools/test.py subshells/<id>`
from the repo root. Add meaningful item-specific checks; passing schema validation
alone does not establish runtime compatibility. New-item templates intentionally
have no current measurements or showcase certification.

The build tool creates `manifest.json` and `subshells/registry.json`; do not write
their hashes or file lists by hand. Follow [the first-item walkthrough](../../docs/first-item.md).
Before submitting, test and independently review the final commit on a Ryoku
machine, embed at least four real screenshots in the PR, and complete
[the acceptance checklist](../../docs/submissions.md). Community is the default;
Official status is granted by maintainers. Document every settings override and
its opt-in toggle, restore, cleanup and uninstall controls.

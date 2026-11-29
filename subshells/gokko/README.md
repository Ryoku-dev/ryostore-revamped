# Gokko

A macOS-inspired subshell with a menu bar, Control Center, dock, Spotlight and
desktop widgets. Install one package and choose the parts independently.
The bar's search button opens whichever launcher the user selected in Ryoku.

**0.4.1 is a migration candidate. Downloads remain paused pending resource
measurements and the owner's personal test. Kairos stays pre-shipped with Ryoku.**

## Live desktop appearance

Its bar, dock, Spotlight and widget plates follow shared roles. The bar uses the selected-launcher surface handoff. Legacy palette/mode/radius keys remain preserved data; they no longer override the desktop. Hand-drawn icon and clock geometry, glass refraction and image masks keep their specific rendering.

Style, colour source, contrast, tint and light/dark mode follow Ryoku Settings
live. Layout and content options remain item-specific. See
[the Hyperion validation record](tests/validation.md) and
[all current images](screenshots/README.md).

## Choosing Gokko

| Ryoku Settings | Effect |
|---|---|
| Desktop > Subshells > Gokko | Apply Gokko's bar, dock, Spotlight and desktop extras |
| Appearance > Bar > Gokko | Change only the bar |
| Appearance > Dock > Gokko Dock | Change only the dock |
| Appearance > App launcher > Gokko Spotlight | Change only the launcher |

`shell.json` records the complete bundle as `subshell: "gokko"`. `barStyle`
records only the selected bar. The preset also selects `dock.design:
"gokko-dock"` and `launcher.json` `variant: "gokko-spotlight"`.
Replacing one part preserves the other selections and the full bundle's widgets.
This candidate needs the matching generic subshell host and preset support in
Ryoku Hyperion. Gokko installs no core patches or compositor configuration.

## Source map

Start with `item.toml`, then the public entry for the part you are changing:

| Path | Responsibility |
|---|---|
| `qml/Scene.qml` | Full-bundle widgets, desktop canvas handoff and reversible icon activation |
| `qml/bar/Main.qml` | Acquires the bar model and loads the bar views |
| `qml/dock/Main.qml` | Implements Ryoku's per-screen dock contribution contract |
| `qml/launcher/Main.qml` | Implements show, hide, toggle, shown and stateDump |
| `qml/launcher/Preview.qml` | Visual-only launcher preview |
| `qml/gokko/models/` | Separate bar, dock and search state and behavior |
| `qml/gokko/bar/` | Bar surface, background, screenshot overlay, switcher and wallpaper window |
| `qml/gokko/dock/` | Dock surface, drag feedback and previews |
| `qml/gokko/launcher/` | Spotlight window, query/focus state and search panels |
| `qml/gokko/runtime/` | Shared context, settings writer, shader backend, app/icon lookup and WM adapter |
| `qml/gokko/settings/` | Settings navigation; one page per file in `pages/` |
| `qml/gokko/controls/` | Reusable visual controls with explicit controller inputs |
| `qml/gokko/widgets/` | Full-bundle desktop widgets and their canvas |
| `qml/gokko/apps/` | Clock and About windows |
| `qml/gokko/assets/`, `shaders/`, `lib/` | Fonts/images, shader source/binaries and JavaScript data/helpers |
| `bin/` | Focused helpers; no upstream dependency installer |
| `tests/` | Contract, ownership and isolated runtime checks |

`gokko.Runtime` is the package-local context. Its loaders acquire models only
while their entrypoints need them. Spotlight uses `LauncherModel` and
`Appearance`; it never loads `BarModel` or `DockModel`. Full-bundle widgets may
use shared settings without creating bar or dock surfaces. A per-screen
dock entry shares one dock model with the other screens.

`Preferences.qml` is the single writer for shared Gokko settings. Bar edits merge
into its document, preserving launcher recents and unknown keys. Search owns its
queries, clipboard processes and emoji data. Shader compilation is shared by the
bar and Spotlight. Icons resolve through Ryoku's reactive file-backed resolver.
Whole-output backdrops use on-demand `grim` snapshots, shared through
`OutputSnapshot.qml`. They do not bind an extra output inside Qt or capture the
desktop continuously while idle. Spotlight takes its image before opening.

## Existing user data

The migration preserves upstream data under the user's config directory:

- `macbar/settings.json`: bar and shared appearance/search preferences.
- `macdock/settings.json` and `macdock/pinned.json`: dock preferences and pins.
- `macwidgets/`: widget placements and preferences.
- `macshell/clock.json`: alarms, timers and clock preferences.

The full bundle activates WhiteSur-dark only when that theme is already
installed. It never installs a package while activating a desktop. Switching
just the bar keeps the bundle's icons; leaving the full bundle restores only
icon settings it still owns. Without WhiteSur, the current theme remains usable.

## Validation and acceptance

From the store root:

```sh
python3 tools/test.py subshells/gokko
python3 tools/build.py subshells/gokko
python3 tools/build.py --check
```

The runtime procedure and its limits are in [tests/README.md](tests/README.md).
Before approval, test a clean install, each part alone, the full bundle, mixing
parts, settings, switching away, removal, multiple displays and the running
compositor's capture behavior. Keep downloads paused until measurement and
review requirements are met. Automated checks do not grant owner approval.


## Credits

Adapted by aethctl from [0-ss/MacShell](https://github.com/0-ss/MacShell), starting
at `d4f8500c41577ab7d056470a7931392786ed0300`. Upstream assets, shaders and credits
are preserved. See [LICENSE](LICENSE), [NOTICE](NOTICE) and
[PROVENANCE.txt](PROVENANCE.txt).

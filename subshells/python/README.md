# Python

Based on Serpantinum by ilyamiro (https://github.com/ilyamiro/serpantinum).

Python is the Serpantinum desktop shell by ilyamiro, adapted to run as a Ryoku subshell. It keeps Serpantinum's bars, panels, guide, launcher, dock and desktop faces while Ryoku supplies compositor state, settings storage, wallpaper, capture, lock, updates and the shared system services.

The port tracks Serpantinum 2.3.1 at commit `3619689`, plus the media module's hide-when-idle option from commit `b4e470a`. The copied code is AGPL-3.0-or-later; see `LICENSE` and `NOTICE`.

## Live desktop appearance

ThemeBackend and the launcher preview forward shared roles. The private palette catalogue/editor is removed. GuidePopup clips through StyleRect, and DockTab no longer redeclares inherited required properties. SysData and Cava claim shared telemetry/audio demand and release it on unload.

Style, colour source, contrast, tint and light/dark mode follow Ryoku Settings
live. Layout and content options remain item-specific. See
[the Hyperion validation record](tests/validation.md) and
[all current images](screenshots/README.md).

## Media and visualizer options

The media module carries Serpantinum's later **Hide when nothing is playing** option (`python.bar.mediaHideWhenIdle`, upstream `b4e470a`). Ryoku adds two more under the same guide cards: **Fit to the track** (`mediaFitWidth`) sizes the title area to the longer of the title and second line, capped at the module's width, and the visualizer's **Hide when nothing is playing** (`visHideWhenIdle`) removes it from the bar and stops its audio feed while no player is active. All three default off. Album art for a player other than the active one comes only from a local file (`Music.coverFor`), never a web URL.

## Component boundaries

The full subshell is recorded as `subshell = "python"`; its independently
selected bar is `barStyle = "python"`. Applying the full subshell applies the
`python-default` preset, which selects every Python part below. The dock and
launcher ids remain `python`, so existing independent selections survive this
reorganization.

Each part can also be chosen alone in Hub. The folders under
`qml/components/<kind>/<id>/` wrap Serpantinum's own files without changing
them:

| Kind | Id | Wraps |
|---|---|---|
| osd | `python-osd` | `popouts/Osd.qml`, fed through `OsdController` |
| notification | `python-notifications` | the `notifications/types/*.qml` card |
| sidebar | `python-syspanel` | `syspanel/SystemPanel.qml` |
| polkit | `python-polkit` | `polkit/PythonPolkit.qml` |

A wrapper stands down while the part of the complete subshell that already
draws it is running (the bar's Popouts and popup window, the Scene's prompt),
so selecting everything still draws each surface once. Serpantinum's themes
(`qml/assets/themes`) become colour schemes, and each theme is also a preset,
`python-<theme>` (`python-mocha`, `python-latte`, ...): the parts of
`python-default` plus the theme's colour scheme in the theme's light or dark
(light when its `base` colour is light). Serpantinum's themes change colours
only; fonts are a separate Serpantinum setting and no theme carries a
wallpaper. Matugen (wallpaper colours) and the empty Nightfox file give no
scheme. Serpantinum's clipboard, wallpaper picker and lock screen are not
ported yet; the upstream bot lists them as component candidates.

`Scene.qml` owns only full-subshell extras: the policy prompt and optional quick
action rail. `components/bar/python/Main.qml` owns the bars, notifications, OSD and bar popouts.
The dock and launcher start independently and acquire only their own runtime
role. `singletons/system/Runtime.qml` manages those roles, one dock menu across
all dock hosts, lazy panel actions and settings accessible from every part.
The panel host does not load at startup for a standalone dock or launcher.
Settings uses canonical style cuts for its surface and clipped content, including
when it opens as a standalone window.

The bar's panels, launcher and dock share settings and services, not one
another's surfaces. The panel-to-bar state is a direct reactive binding;
no shell subprocess or temporary-file watcher is needed. The public IPC target
is `python` (`settings`, `command`); the internal panel host uses
`python-panels`. The bar's launcher action still opens Ryoku's selected launcher.

## Folder tree

```text
python/
├── item.toml                 # public entries, preset, ownership, previews
├── manifest.json             # generated file hashes
├── README.md, NOTICE, LICENSE
├── preview.webp
├── qml/
│   ├── Scene.qml             # full-subshell extras only
│   ├── components/           # per-kind wrappers: osd, notification, sidebar, polkit
│   ├── qmldir                # shared component and service exports
│   ├── bar/
│   │   ├── Main.qml          # independent bar entry
│   │   ├── Bar.qml, TopBar.qml, SideBar.qml
│   │   ├── Popouts.qml       # bar-only OSD, tray and music popouts
│   │   └── faces/            # bar module designs
│   ├── dock/
│   │   ├── Main.qml          # independent dock entry
│   │   ├── PythonDock.qml    # dock rendering and interactions
│   │   └── AppMenu.qml       # dock's own application menu
│   ├── launcher/
│   │   ├── Main.qml          # independent show/hide/toggle contract
│   │   ├── LauncherSurface.qml, Preview.qml
│   │   ├── actions.js        # launcher action descriptions
│   │   └── …                 # search, results and emoji controls
│   ├── panels/
│   │   ├── Host.qml          # lazy morphing panel host
│   │   └── layouts.js        # panel geometry and payload paths
│   ├── guide/                # settings window, tabs and focused sections
│   ├── polkit/               # full-subshell policy prompt
│   ├── quickactions/         # full-subshell quick-action rail and modules
│   ├── desktop/              # independent widget adapter, roster, options
│   ├── singletons/           # shared services, organized by concern
│   │   ├── system/           # Runtime.qml, settings, paths, time, app matching
│   │   ├── audio/, environment/, info/, theme/
│   │   └── widgetcontrols/   # scoped UI controllers
│   ├── reusables/            # shared visual controls
│   ├── widgets/faces/        # shared widget-face library
│   ├── popouts/              # bar popout implementations
│   ├── calendar/, media/, network/, volume/
│   ├── notifications/, syspanel/
│   ├── assets/               # licensed translations, sounds, shaders, themes
│   └── scripts/, watchers/   # focused helpers and gated hardware readers
├── screenshots/              # real captures grouped by selected component
└── tests/                    # package contracts, native runtime and capture
```

Folders are kept by feature so an upstream change has one obvious home. The
root contains no second launcher implementation or bar-panel host. Desktop
widget options retain their separately credited Ryoku controls.

## Validation

The 1.1.1 reorganization is open to Hyperion testers. It was measured at this
version in the Hyperion lab on 2026-12-01; the 1.0.5 measurement is not
reused as evidence for this version. See [tests/README.md](tests/README.md) for
private install/runtime checks and [screenshots/README.md](screenshots/README.md)
for capture provenance.

## Syncing Serpantinum

Work from a clone of https://github.com/ilyamiro/serpantinum and read revisions with `git show`. Record the new commit and release in this README and `NOTICE`.

Python 1.2.0 also carries the later master commits listed in `NOTICE` (text,
timer and history-graph widgets, shared usage-face bases, localized day names);
the pin in `data/upstream/integration.json` stays at `3619689` until a full sync.

Three-way merge each changed upstream file from `3619689` to the new revision. Map `src/quickshell/` to the matching feature folder under `qml/`, and upstream
`Main.qml` to `qml/panels/Host.qml`, `src/scripts/` to `qml/scripts/` and `src/assets/` to `qml/assets/`. Skip upstream files listed as excluded in `NOTICE`, but port any reusable part needed by a file that remains.

Keep these Ryoku seams during the merge:

- compositor state and actions use `Wm` from `Ryoku.Ui.Singletons`;
- settings read the `python` namespace and write through the Ryoku settings socket;
- wallpaper and palette data come from Ryoku services;
- style, palette source, contrast, tint and mode follow the shared Theme roles;
- payload paths come from `Caching.payloadDir` and `Caching.assetsPath`;
- recording, updates, audio, network and other system data use Ryoku services;
- weather and location read the daemon weather service (`Weather` in `shell.services`) and write Ryoku's `weatherLocation` and `weatherUnit`; no upstream weather or geolocation script runs;
- the update badge follows the shared Ryoku update notification choice;
- Bluetooth discovery requests belong to the popup and stop when it closes;
- theme icons, including the dock and embedded launcher, resolve through the shell's file-based icon service;
- launcher, dock and desktop faces keep the contribution contracts in `item.toml`;
- wallpaper, capture, lock, idle, updates and global shell surfaces remain Ryoku-owned.

For recurring conflicts, keep Ryoku's wallpaper source in `WallpaperBlur.qml`, keep the Ryoku-backed `ThemeBackend.qml` and graft new upstream members into it, keep `guide/DockTab.qml` handing off to the Stage Editor, and take upstream's `BarModulesTab.qml` while preserving the per-card mouse ids.

After merging, replace `Caching.serpantinumDir` with `Caching.payloadDir`, route icon and text fonts through `ThemeBackend`, and remove any direct compositor API or command use. Check for `NiriState`, `MangoState`, `WindowTracker`, `Quickshell.Hyprland`, `hyprctl` and `niri msg`. New relative imports must stay inside this item; platform dependencies use the qualified modules allowed by the catalogue shell contract.

## Protected upstream maintenance

The original source revision described above is historical. Current tracking is
recorded in [data/upstream/integration.json](data/upstream/integration.json).
The [shortcut audit and announcements](data/KEYBINDINGS.md) distinguish working
ports from unported legacy definitions. Daily update PRs preserve local adapters
and contributor history; see the [maintenance guide](../../docs/upstream-maintenance.md).

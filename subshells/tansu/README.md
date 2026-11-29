# Tansu

Tansu 2 is one installable subshell with an independently selectable **bar** and
**Tansu Phone launcher**. The complete preset also loads the phone panel: quick
controls, notification alerts and history, media and lyrics, desktop wallpaper browsing,
and Tansu settings. This source supplies no dock or desktop widgets; applying
the preset preserves the selected dock.

## Choose a complete desktop or one part

- **Desktop → Subshells → Tansu** applies the complete choice: `subshell=tansu`,
  its bar, and `launcher.variant=tansu-phone`.
- **Appearance → Bar → Tansu** selects only `barStyle=tansu`. The independent
  bar has its own popups and uses Ryoku's shared quick controls when the complete
  phone panel is absent.
- **Appearance → App launcher → Tansu Phone** selects only the phone app drawer.
  It loads without a Tansu bar, quick panel, notification host or wallpaper board.

Changing the bar keeps a selected complete Tansu phone panel alive. Both the
bar's application pill and the phone's Apps action open Ryoku's selected
launcher, including another item's launcher. The app drawer shares the existing
phone body and search UI; it is no longer hidden inside the quick panel.

The old embedded Rashin client used a platform API that no longer exists. Ask
now opens Ryoku's current Ask surface. Desktop editing opens the shared Stage
Editor. Tansu does not keep private compositor settings or keybindings.

## Settings and style

The phone's gear opens **Quick**, **General**, **Bar**, and **About**. Only
Tansu's layout and behaviour live here. System appearance remains in **Ryoku
Settings → Appearance → Style**; colours, light/dark, contrast and tint follow
the platform's canonical theme. Controls use the platform's `StyleRect`; phone
hardware, workspace dots, visualizers and other geometric details keep their
native drawing primitives.

All entries share one settings singleton and one file:

```
~/.config/ryoku/subshells/tansu/config.json
```

Before any entry reads it, `bin/migrate-settings` copies the older
`~/.config/ryoku/barstyle-tansu.json` byte-for-byte when the canonical file does
not exist. The copy is atomic and never replaces a canonical file, including an
empty one. It never edits or removes the legacy file. Unknown keys survive
later preference writes. A failed migration leaves the UI unable to write
settings rather than overwriting the old data.

`bar.scale` sizes the bar alone; `shell.scales` sizes Tansu on each monitor.
Neither changes the compositor's scale. Narrow monitors can reduce bar size or
hide individual modules. The bar supports all four edges, auto-hide and its
float, straight, transparent and capsule arrangements.

Phone avatar/banner selection uses Qt's native file dialog and the same private
settings owner. The wallpaper board applies desktop wallpapers with ryogami;
**Lock Screen settings** opens the owning Ryoku Settings page. This bundle does
not supply an on-screen keyboard or a separate lockscreen wallpaper setter. The bar's audio visualizer uses Ryoku's shared audio feed, and
its resource sampler releases its demand when the bar unloads.

The complete panel publishes IPC target `tansu`: `settings`, `toggle`, `show`
and `hide`. It exists while the full subshell is loaded. Metadata marks its
Settings action `requiresSubshell = true`, so Hub offers it only while the
complete Tansu subshell is selected. The independent launcher follows the
platform contribution contract (`shown`, `show(mon)`,
`hide()`, `toggle(mon)`, `stateDump()`).

## Source map

```
tansu/
├── item.toml                   # Bundle, bar, launcher, preset and media groups
├── bin/migrate-settings        # One-time, non-destructive settings copy
├── qml/
│   ├── Scene.qml               # Complete bundle's phone extras only
│   ├── bar/
│   │   ├── Main.qml            # Independent per-monitor bar entry
│   │   └── …                   # Bar modules and anchored popups
│   ├── launcher/
│   │   ├── Main.qml            # Independently selected launcher controller
│   │   ├── LauncherWindow.qml  # Native phone window, created only while shown
│   │   ├── LauncherFace.qml    # Original searchable application grid
│   │   └── Preview.qml         # Interactive Hub thumbnail entry
│   ├── extras/
│   │   ├── quickPanel/         # Phone controls, alerts, lyrics and power menu
│   │   ├── settings/           # Tansu's own preference pages
│   │   └── wallpaperSelector/  # ryogami-backed wallpaper board
│   ├── shared/
│   │   ├── services/           # One settings owner and platform adapters
│   │   ├── common/             # Theme, sizing, icons and shared controls
│   │   ├── phone/              # Original phone body, shared by both entries
│   │   └── mediaControls/      # Media popup UI and shared media helpers
│   ├── scripts/                # Used lyrics cache/state and Discord voice bridge
│   └── assets/                 # Solar icons, phone shadow and licensed native font
├── tests/                      # Contract, migration, native runtime/capture
├── screenshots/                # Native full scenes and direct component crops
├── preview.webp                # Real native complete-scene preview
├── LICENSE
└── PROVENANCE.txt
```

The old upstream widget, dock, preset, private keybinding and compositor-setting
adapters are not exported components. Removed orphaned adapters are not replaced
with invented offerings. The complete phone owns notification rendering;
the bar alone does not suppress Ryoku's notifications.

## Native checks and capture

Run the focused automatic suite from the Store checkout:

```
python3 tools/test.py subshells/tansu
```

Exact result files and commands from the migration are recorded in
[`tests/evidence.json`](tests/evidence.json).

The native harness reuses Imi's existing nested Hyprland session and
`tools/ryostore_tools/desktop.py`. It uses a private home, bus and runtime, with
temporary socket aliases managed by the shared native harness; it leaves the running
session's configuration and selections alone. Window/workspace data is a
labelled fixture; surfaces are real native windows, not a UI mockup.

```
TMPDIR=/home/nero/.cache/ryoku-hyperion-catalogue/tansu \
  python3 subshells/tansu/tests/runtime_check.py \
  --ryoku-root /home/nero/Work/hyperion

TMPDIR=/home/nero/.cache/ryoku-hyperion-catalogue/tansu \
  python3 subshells/tansu/tests/capture_check.py \
  --ryoku-root /home/nero/Work/hyperion \
  --wallpaper /home/nero/Work/hyperion/ryoku/assets/wallpapers/wallhaven-yqg6r7.jpg \
  --output subshells/tansu/screenshots
```

Runtime checks cover bar, launcher and extras alone; the complete preset;
Tansu with Python's launcher; replacing its bar with Python's; private-settings
migration/save; native calendar/resource popups; two-monitor bar removal; native
file-picker cleanup; lockscreen routing; landscape-to-launcher handoff;
show/hide and final native
surface/resource-demand cleanup. An adapter probe verifies shared audio demand
activation and release without claiming physical audio playback.
All four styles are selected through private preference files for native full
checks. Capture uses actual wallpaper-derived Matugen roles and file-selected
Material style. `capture.json` records the original PNGs, direct crop regions, hashes,
wallpaper, private session paths, source hashes (including the canonical style
bridge) and capture method. Lossless WebP encoding is
checked against the original pixels.

Tansu remains **download-paused** for fresh resource measurements and owner
testing. Native checks do not certify live Bluetooth, audio, network, weather,
notifications, wallpaper application, power actions or an AI provider: those
services are isolated from the owner session. The installed stock Quickshell
currently warns that its build Qt version differs from the installed runtime;
no packages were installed or rebuilt for these checks.

## Credits and support

Tansu is dodo986's Ryoku port of
[SekaiPop](https://github.com/Blapples/SekaiPop), originally based on commit
`da96f04b96ef698bc69b5c3acac9f8252caf6303`. The phone, bar, animation and control
artwork come from that port; the Solar icon assets and attribution remain.
Ryoku supplies the compositor facade, system services and canonical style
bridge. See `PROVENANCE.txt` and `LICENSE` for the retained source attribution.

GPL-3.0-only. Tansu is community-maintained by dodo986. Report design-specific
issues to the contributor; automated checks do not replace reviewing code or
personally testing a desktop change.

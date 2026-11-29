# Ricelin

Ricelin is a customizable pill-style bar for Ryoku with dynamic theming,
workspace and media controls, system surfaces, tray integration, and smooth
shape transitions.

The Ryostore port delegates host configuration to Ryoku while retaining
Ricelin's bar-local appearance and interaction settings. Detailed source,
licensing, and integration history is recorded in `PROVENANCE.txt`.

The runtime entry is `qml/bar/Main.qml`.

## Hyperion v2 components

`qml/bar/Main.qml` owns the reserve bands, pill overlays, settings IPC and idle inhibitor. `Pill.qml` owns bar popouts. `qml/launcher/Main.qml` hosts the independent app search in `Content.qml`; it never constructs a Pill. Root controls and `Singletons/` are shared helpers, with `Runtime.qml` counting active hosts.

Selecting this bar changes only `barStyle`. Launcher buttons request Ryoku's
selected launcher through `ShellState`; this item never creates a sibling dock
or launcher as a side effect. There is no full-desktop preset or extra Scene.

The package also supplies the independent `ricelin` launcher, selected under
Appearance > App launcher. It implements `shown`, `show(mon)`, `hide()`,
`toggle(mon)` and `stateDump()` without loading the bar. Application launching
uses the platform `AppLaunch`/`Spawn` path, retaining terminal-entry behavior
and cleaning Quickshell's recovery environment.

Colours follow the shared `shell.services.Theme` roles. Styled backgrounds use
`shell.barkit.StyleRect`, whose logical cuts follow Lithic, Material, Adwaita or
Fluent live. Geometric progress tracks, masks and spectrum data keep their
native shapes. Shared services own weather, telemetry and audio analysis where
used; optional hardware controls remain subject to device/service availability.

## Native checks and media

`tests/native.qml` exercises the real entry and `tests/native.json` names its
showcase states and direct capture regions. The common eight-bar harness is
`subshells/qsbar/tests/native_check.py`, reusing `tools/ryostore_tools/desktop.py`.
From the Store root:

```sh
export TMPDIR=/home/nero/.cache/ryoku-hyperion-catalogue/bars
python3 subshells/qsbar/tests/native_check.py --ryoku-root /path/to/ryoku \
  --item-root subshells/ricelin --wallpaper /path/to/wallpaper.png \
  --palette /path/to/matugen-dry-run.json --capture
```

Generate the palette with `matugen --dry-run -j hex --source-color-index 0 image
/path/to/wallpaper.png`. The harness uses a private niri/Xvfb desktop, private
HOME/XDG directories and buses; it never changes the running desktop. It changes
all four styles through actual preference files, verifies no implicit launcher,
switches the bar out and back, checks unrelated surfaces survive, then asserts
that final unload leaves no item surfaces or resource claims.

Add `--launcher-only` to test and capture the contribution in a process that has never loaded the bar. It verifies native keyboard search, results, focus and unload.

`preview.webp` is a real full-output capture. `screenshots/` contains direct
native crops and capture JSON with the wallpaper hash, palette command, state,
layer snapshots and artifact/log paths. No compositing or retouching is used;
WebP encoding is lossless. The private bus intentionally has no system services:
network/Bluetooth/audio can be unavailable, and those pictures do not certify
hardware integration. Downloads remain paused for fresh resource measurements
and owner testing. Existing measurements have not been relabelled.

The packed-install check uses the real Store backend with a generated catalogue
only in scratch. It verifies paused downloads are rejected, inactive source stays
packed, selected components preserve other choices, payload hashes match, and
removal preserves unrelated settings:

```sh
python3 subshells/qsbar/tests/install_check.py --ryostore /path/to/ryostore \
  --ryoku-root /path/to/ryoku --item-root subshells/ricelin
```

The dated result and limitations are recorded in
`subshells/qsbar/tests/VALIDATION.md` in the Store checkout.

## Preserved credits

feelyourwarmth, Ricelin (MIT). Original attribution and licence remain in LICENSE and PROVENANCE.txt.

A saved Ricelin weather city migrates once through the shared settings writer only when `weatherLocation` is absent. An explicit shared city or automatic-location choice wins; the legacy flag file stays intact. `tests/WeatherMigration.test.mjs` covers those precedence and repeat-run cases.

This item now shares the `subshells/` catalogue with full presets. Its
`componentsOnly` declaration keeps the bar and any real launcher independently
selectable. Capture ledgers retain the paths, hashes and timestamps from the
original native runs before the folder move; the images were not recaptured.

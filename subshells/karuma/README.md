# Karuma Ryoku bar style

Karuma is a configurable paper-and-ink bar style for Ryoku. It includes a horizontal bar and adaptive side rail, movable built-in and Ryoku plugin modules, live media, tray and status surfaces, quick settings, profiles, and a configuration hub.

## Runtime behavior

- Runs as a native Ryoku bar style through `qml/bar/Main.qml`; it uses Ryoku's own UI, singletons and plugin host rather than targeting a specific window manager.
- Reads the Ryoku shell configuration, the current desktop and theme tokens, connected display, workspace, window, media and system state, and installed Ryoku plugin metadata.
- Writes its bar-style settings and user-selected profiles to the Karuma and Ryoku configuration and state locations.
- Can invoke system utilities for supported controls such as networking, Bluetooth, brightness, screen recording, and keep-awake. Those actions depend on the corresponding system utility or device being available. Every `bluetoothctl` call runs under `timeout`, because without `bluetoothd` it waits for the service forever and would outlive the bar style after a switch.
- Opens the project's linked GitHub pages from its settings UI. It contains no updater or separate network client.

## Packaging

`item.toml` contains the catalogue metadata. The generated `manifest.json` records the complete installed payload. The bundled fonts retain their own OFL licence texts in `qml/assets/fonts/`.

## Credits

Karuma's source comments describe its paper-and-ink layout as inspired by the original Ma layout. See the source, `PROVENANCE.txt`, and bundled font licence files for component context.

## Hyperion v2 components

`qml/bar/Main.qml` owns the bar or side rail, popout sheets and settings hub. Root `BarSurface.qml`, `RailSurface.qml`, `QuickSettings.qml` and `KarumaHub.qml` are parts of that bar. `KarumaConfig.qml` and `KarumaSchema.js` preserve local layout and profile settings; `assets/` retains the bundled font licences.

Selecting this bar changes only `barStyle`. Launcher buttons request Ryoku's
selected launcher through `ShellState`; this item never creates a sibling dock
or launcher as a side effect. There is no full-desktop preset or extra Scene.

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
  --item-root subshells/karuma --wallpaper /path/to/wallpaper.png \
  --palette /path/to/matugen-dry-run.json --capture
```

Generate the palette with `matugen --dry-run -j hex --source-color-index 0 image
/path/to/wallpaper.png`. The harness uses a private niri/Xvfb desktop, private
HOME/XDG directories and buses; it never changes the running desktop. It changes
all four styles through actual preference files, verifies no implicit launcher,
switches the bar out and back, checks unrelated surfaces survive, then asserts
that final unload leaves no item surfaces or resource claims.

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
  --ryoku-root /path/to/ryoku --item-root subshells/karuma
```

The dated result and limitations are recorded in
`subshells/qsbar/tests/VALIDATION.md` in the Store checkout.

## Preserved credits

feelyourwarmth; the Ma paper-and-ink design credited to Aethctl in the original source. Fraunces, Space Grotesk and Yuji Boku keep their bundled OFL licences.

This item now shares the `subshells/` catalogue with full presets. Its
`componentsOnly` declaration keeps the bar and any real launcher independently
selectable. Capture ledgers retain the paths, hashes and timestamps from the
original native runs before the folder move; the images were not recaptured.

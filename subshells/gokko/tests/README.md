# Test Gokko independently

Gokko is the only item in this migration cycle. These checks produce evidence
for review; they do not approve the item or authorize work on another subshell.

## Package checks

From the store root:

```sh
python3 tools/test.py subshells/gokko
python3 tools/build.py subshells/gokko
python3 tools/build.py --check
```

The candidate is version 0.4.0. Its previous resource measurement describes
0.3.5, so the last command must reject that measurement until a fresh benchmark
is recorded. Keep downloads paused. Do not relabel the old measurement.

## Real install and removal

Build the matching store backend from the Ryoku checkout, then run the portable
test with its executable. Substitute your checkout and executable paths:

```sh
python3 subshells/gokko/tests/install_check.py \
  --ryoku-root /path/to/hyperion \
  --ryostore /path/to/built/ryostore
```

This uses a temporary home and a local catalogue containing only Gokko. It first
checks that paused downloads are rejected, then enables only that private copy
to exercise file hashes, packed installation, contribution activation, full
preset application, mixed selection, removal and preservation of unrelated user
settings. It never enables downloads in the repository or public store.

The printed `result.json` includes a copied, verified installed payload. Rebuild
the manifest after changing any item file, including these tests and docs,
before rerunning installation.

## Real screenshot capture

`capture_check.py --ryoku-root /path/to/hyperion --output /tmp/gokko-shots`
creates a private Xvfb display, nested compositor, session bus, settings and
clipboard. It captures three views each for the subshell, bar, dock and launcher.
Only the selected part is loaded for standalone images. Regions are captured
directly by `grim`; images are not composited or retouched. The full desktop
uses the original neutral `capture-wallpaper.svg` beside this script.

The X11 capture path needs a Quickshell build that handles DMA-BUF protocol v3:
it must only request `get_default_feedback` on v4 or newer. The local capture
used a separate temporary build with that guard, selected using `--quickshell`;
no installed Quickshell or system package was changed. Native runtime acceptance
continues to use the normal installed executable on a nested Wayland display.
Requirements also include Xvfb, xdotool, grim, wtype and D-Bus. Never point this
capture harness at the owner's running session.

## Native runtime

Requirements: the matching Ryoku checkout and its installed QML platform
modules, Quickshell built for the installed Qt version, niri, D-Bus, and an
existing Wayland display on which niri can open a nested window.

```sh
python3 subshells/gokko/tests/runtime_check.py \
  --ryoku-root /path/to/hyperion
```

Use `--item-root /path/to/verified/payload` to test the installed payload, and
`--quickshell /path/to/matching/qs` to select a separate development build without
changing system packages. Optional trailing mode names select individual cases:
`host launcher dock bar full settings mix`.

Each case gets a private home and XDG directories. The nested compositor uses a
private D-Bus without service activation. The test checks native layer surfaces,
independent models, launcher queries, dock visibility, full-bundle canvas,
settings persistence and unloading. Logs, layer lists and screenshots stay in
the printed temporary directory for inspection.

`host` loads the actual generic Ryoku subshell host. The other cases instantiate
the package entries directly. The window-manager service receives a fixture
snapshot from the nested display; this is not a complete daemon session. `mix`
loads full-bundle extras, dock and launcher without the Gokko bar. Backend tests
cover selection of another bar while preserving those extras.

No host audio service is connected in this private session. Audio connection
errors are expected there. These checks do not measure idle CPU/RAM, validate
hardware controls, verify multiple displays or replace testing on every supported
compositor. Do the resource benchmark in the dedicated lab.

## Owner acceptance

After deploying the matching development sources using Ryoku's development
workflow, personally check:

1. Desktop > Subshells applies the complete Gokko preset.
2. Appearance > Bar, Dock and App launcher select each part independently.
3. Swap each part for another design. The other choices and desktop widgets stay.
4. Open and close settings and launcher repeatedly; edit preferences and restart.
5. Check notifications, hardware controls, display changes and capture behavior.
6. Switch away, then remove Gokko. Fallbacks work and unrelated settings survive.

Record failures before approving Gokko. Wait for the owner's explicit instruction
before beginning the next subshell. Kairos remains pre-shipped in Ryoku.

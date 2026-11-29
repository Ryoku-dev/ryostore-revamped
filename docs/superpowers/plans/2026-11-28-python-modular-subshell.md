# Python Modular Subshell Implementation Plan

> **For agentic workers:** Use superpowers:executing-plans to implement this plan task by task. Steps use checkbox (`- [x]`) syntax for tracking.

**Goal:** Make Python a developer-readable full subshell with independently selectable bar, dock and launcher, and show its final folder tree.

**Architecture:** Preserve the existing focused feature folders. Add explicit public entrypoints and a small shared runtime that owns component lifecycles, settings routing and the dock menu. Move the morphing bar-panel host and its layout table into `qml/panels/`; full-only policy presentation and quick actions belong to `Scene.qml`.

**Tech Stack:** QML/Quickshell, JavaScript, Bash, Python catalogue tools and the existing Ryoku package/component contracts.

**Spec:** ../../modular-subshells.md and the user's sequential migration instructions in this session.

## Global Constraints

- Work only on Python, on the existing `modular-subshells` store branch; preserve all Gokko and generic core work.
- Kairos remains shipped in Ryoku and never moves to the store.
- Optional item code stays in the store; core changes require evidence of a generic contract defect.
- Full identity is `subshell`; `barStyle` denotes an independently selected bar only.
- No live desktop settings, installed packages, public downloads, commits or deployments are needed for this review candidate.
- Stop after presenting Python; another subshell needs explicit user authorization.

## Review Focus

- A dock selected without Python's bar must still show its app menu, including with multiple dock hosts.
- A launcher selected without the bar must open/close/search and open settings without a hidden Python bar or panel host.
- A mixed full subshell must keep its full-only extras when another bar is selected.
- Switching/unloading entries must release their runtime users, menus and background work.
- Inactive installed packages must stay packed, and removal must preserve unrelated selections and user settings.

## Task 1: Pin the package and runtime contracts

**Files:** `subshells/python/tests/test_contract.py`, `tests/runtime.qml`, `tests/runtime_check.py`; shared private desktop support under `tools/ryostore_tools/desktop.py` if no existing helper fits.

- [x] Add failing checks for separate full/bar entries, dock/launcher presets and ownership boundaries.
- [x] Add native cases for bar, dock with menu, launcher with search, full, mixed and unload.
- [x] Keep the test session's home, sockets, clipboard, audio and buses isolated.
- [x] Record baseline failures before implementation.

## Task 2: Separate entrypoints and shared lifecycle

**Files:** `qml/Scene.qml`, `qml/bar/Main.qml`, `qml/dock/Main.qml`, `qml/launcher/Main.qml`, `qml/singletons/system/Runtime.qml`, `qml/qmldir`, `item.toml`.

**Interfaces:** Bar/full entries accept `modelData`; dock accepts `screen`, `surfaceVisible`, `stageEditing`, exposes `surface`; launcher supplies `show`, `hide`, `toggle`, `shown`. Runtime exposes part user counts, `panels`, a dock-menu host, settings and command routing.

- [x] Add the runtime and make each entry acquire/release only its own role.
- [x] Full entry loads policy prompt and optional quick-action rail; bar entry loads bar, panels, notifications and OSD only.
- [x] Give the dock its own single shared app-menu host and remove its dependency on the bar's popout group.
- [x] Keep settings reachable from every selected component; lazily create settings content.
- [x] Update metadata, bump Python to 1.1.0 and pause downloads for fresh measurements/owner acceptance.
- [x] Run the focused package and native lifecycle cases.

## Task 3: Organize routing and remove stale coupling

**Files:** `qml/panels/Host.qml`, `qml/panels/layouts.js`, `qml/launcher/actions.js`, `qml/scripts/qs_manager.sh`, related imports and OSD lifecycle gating.

- [x] Move the bar-panel host and layout table; resolve dynamic panel paths from the payload root.
- [x] Separate launcher's action descriptions from panel geometry.
- [x] Namespace Python's own command endpoint and let launcher/settings/global actions work without the bar.
- [x] Gate bar-only background helpers on a loaded bar instead of conflating bar/full selection.
- [x] Remove proven unreachable duplicate launcher hosts and obsolete exports.
- [x] Replace the dock's hard-coded check for another item's id with its actual layer setting.
- [x] Test popup/menu interactions and mixed selection, not just successful imports.

## Task 4: Package, document and present

**Files:** Python `README.md`, `NOTICE`, `tests/README.md`, `screenshots/` and generated manifest/registry; developer migration guide acceptance status.

- [x] Document the exact final tree, role boundaries, public contracts and upstream update map.
- [x] Capture real isolated previews for supplied parts when the runtime is stable; attach them to matching metadata groups.
- [x] Regenerate the manifest after all item edits, then verify real packed install, independent preparation, full preset, mixing and removal.
- [x] Run catalogue tools, targeted QML checks and isolated native cases on the verified installed payload.
- [x] Review the Python diff, record limitations accurately, show the folder tree and stop for the user's test.

## Ledger

- User accepted Gokko's presentation and explicitly selected Python next. This supersedes the previous next-item stop gate; Gokko's separate release measurement pause remains intact.
- Existing Python source was backed up to `/tmp/ryoku-python-original-20261128` before modifications.
- Prowl CLI is unavailable; targeted `rg` and bounded reads are the fallback.

- Final package evidence: `/tmp/python-install-5m4gy1jl/result.json`; final 13-mode installed-payload native evidence: `/tmp/python-runtime-epvei5b_/result.json`, using ordinary installed `qs`.
- Python contracts 4/4; catalogue suite 84/84; QML lint exit 0 (existing SDK warnings), duplicate-binding and whitespace checks pass.
- Review caught the system-panel Settings handoff race. Its native regression failed before and passed after routing the close through the panel host.
- The remaining launcher input failure was reproduced without Python in a plain text field (`/tmp/python-desktop-mqo5cu88`): a shared nested compositor corrupts the second virtual keyboard's keymap. Fresh per-mode compositor/bus isolation fixes the harness; production launcher code was not changed for this.
- Thirteen real grouped preview captures are in the item; the annotated tree and upstream map are in its README. No core implementation change was needed for Python.
- Only Gokko and Python registry records changed; shipped Kairos is identical to HEAD and absent from store. Downloads remain paused: `build.py --check` correctly rejects older resource measurements. Owner testing and fresh lab measurements remain release gates. Stop after the Python handoff.


Python preview correction requested by owner: the neutral blue backdrop did not
fit the bar and the Settings diagnostic window was tiled at half width. Created
an original forest wallpaper with built-in imagegen, saved to Python's
`tests/capture-wallpaper.png`. Full prompt and provenance are in
`screenshots/README.md`. This is a capture fixture, not a live wallpaper change.
Recaptured 13 real screenshots using the forest: four full-subshell images now
include Settings on the Bar page; each independent part has three. The private
Settings window is floated at 1400x880, global bounds (260,94)-(1660,974), fully
above the dock. Geometry is asserted by the capture CLI; actual keyboard input
opens the Bar page. Capture groups now start fresh compositors too.

Latest packed install/preset/mix/remove: /tmp/python-install-1yrhxa70/result.json.
The QML payload is byte-identical to the earlier accepted 13-mode payload;
additional bar-settings and full native checks passed against the refreshed
packed payload: /tmp/python-runtime-nag06oij/result.json. Python unit tests remain
4/4; manifest/registry rebuilt, whitespace clean. Resource gate still correctly
rejects older measurement versions. No live desktop or installed package was
changed. Review gallery: /tmp/python-screenshots-review.html, with fit/zoom and
keyboard navigation. Final user handoff must show the folder tree and stop for
Python testing; no other subshell is authorized yet.



Python Settings shape correction, requested by the owner: the capture combined
niri's stock square blue focus ring with GuidePopup's explicit standalone radius
of zero. The actual Python GuidePopup now uses Quickshell.Widgets.ClippingRectangle
with ThemeBackend.clampedBorderRadius for standalone and embedded views. The
SettingsWindow input mask uses that same radius. WallpaperBlur references the
surface's radii explicitly because ClippingRectangle parents visual children
under its contentItem. No radius/colour was invented for this fix.

Private capture configuration disables only the stock compositor focus-ring and
border for the Settings window; no live compositor setting changed. Desktop
helper accepts optional compositor_config, empty by default. The exact rule was
validated with niri validate. Updated real Settings PNG at
subshells/python/screenshots/subshell/settings.png; native capture artifacts:
/tmp/python-screenshots-rounded and /tmp/python-desktop-44qxi0k6. Review artifact:
/tmp/python-settings-rounded-review.html, with a 2x viewport detail of the actual
corner, not an edited screenshot.

Fresh verification: Python 4 tests, catalogue 84, targeted QML lint exit 0,
duplicate-binding and whitespace checks pass. Impeccable context/detector ran;
detector returns [] but cannot substitute for native QML visual review. New
packed install/preset/mixing/removal passed at
/tmp/python-install-wim76lph/result.json. Bar-settings and launcher-settings
native checks passed against its verified payload with ordinary installed qs:
/tmp/python-runtime-u1v1v529/result.json. Earlier 13-mode acceptance is historical;
this correction changed Settings QML and was verified with the affected cases.
Downloads remain paused for fresh resource measurements and owner acceptance.
Stop on Python; no other subshell, no deployment, no commit or push authorized.

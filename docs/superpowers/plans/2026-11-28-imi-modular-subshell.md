# Imi modular subshell implementation plan

> **For agentic workers:** Use superpowers:executing-plans for this continuation of the owner's approved, sequential migration. Track steps here and leave the candidate for the owner's native testing.

**Goal:** Make Imi's complete bundle, bar and existing ii dock independently selectable, with their implementation in this store.

**Architecture:** Keep `qml/Scene.qml` for full-bundle extras and `qml/bar/Main.qml` for the independent bar. Move Ryoku's optional ii dock into `qml/dock/`, consolidate reused code, and expose it through the existing dock contribution contract. Shared lifecycle and settings routing belong to `qml/shared/`. Imi currently delegates app launching to the selected Ryoku launcher; do not invent a launcher contribution.

**Tech stack:** QML/JavaScript, Python catalogue tools, Go Store backend, private native compositor sessions.

**Spec:** The owner's approved migration requirements and `docs/modular-subshells.md`.

## Global constraints

- Imi only. Caelestia was explicitly skipped; do not change it or start Tansu.
- Preserve the `modular-subshells` branch's existing Gokko/Python and generic work.
- Kairos remains shipped in Ryoku.
- `subshell` identifies the bundle; `barStyle` identifies only the selected bar.
- Preserve existing `ii` dock ids and settings so no user data needs renaming.
- Move optional design settings with the design; core keeps generic loaders and shared placement controls.
- Do not change the live desktop, install packages, commit, push or deploy during the review cycle.
- Keep downloads paused until version-matched resource measurements and owner acceptance exist.

## Review focus

- A bar replacement must retain full extras without retaining the old bar or its OSD.
- A dock-only selection must prepare the package and work without Imi's bar/extras.
- Multiple output hosts must not create duplicate IPC/settings/auxiliary windows.
- Existing dock selections/settings and unrelated launcher settings must survive apply/removal.
- Optional settings must work without a statically imported store implementation in Ryoku.

### Task 1: Independent bar and full-bundle entries

**Files:** `item.toml`, `qml/Scene.qml`, `qml/bar/Main.qml`, `qml/shared/Runtime.qml`, focused runtime fixtures under `tests/`.

**Interfaces:** Entries register their role with shared runtime; full extras and bar load independently. Preserve actual upstream controls and compositor restrictions until validated.

- [x] Add an install/preset test that expects a distinct bar entry and dock contribution; observe its failure on the original metadata.
- [x] Split per-screen bar/feedback surfaces from bundle extras; centralize IPC/settings so it exists once while any role is in use.
- [x] Verify bar alone, extras alone, both, bar replacement and final unload on a private desktop.

### Task 2: Store-owned dock and optional settings

**Files:** `qml/dock/`, shared Imi controls/services, Store dock metadata validators, generic dock hosts/settings controls in Ryoku.

**Interfaces:** Dock entry accepts `screen`, `surfaceVisible`, `stageEditing`, publishes `surface`. An optional `provides.dock.options` QML entry receives a `page` and emits `pageRequested(string)`, so design settings stay in the package.

- [x] Add catalogue/backend checks for valid, missing and escaping dock options entries; observe failure before support is added.
- [x] Move ii dock and its optional settings; consolidate identical shared helpers instead of retaining copied implementations.
- [x] Remove shipped ii implementation and special host; keep dynamic contribution discovery and safe fallback. Retain `ii` as the contribution id.
- [x] Verify dock alone, multiple hosts, popup/settings actions, mixing and unload; check generic settings still load without Imi installed.

### Task 3: Installation, native evidence and review

**Files:** `tests/`, `screenshots/`, `README.md`, `PROVENANCE.txt`, manifests/registry, migration guide and vault handoff.

**Interfaces:** Full screenshots and isolated bar/dock screenshots use existing media groups/modal. Captures show real rendered surfaces; source and limitations are recorded.

- [x] Rebuild catalogue and verify real packed installation, independent preparation, full preset, mixing, fallback and removal using an isolated home.
- [x] Run catalogue/backend suites, relevant QML lint, whitespace/delivery checks and native cases against verified packed payload.
- [x] Capture multiple real bundle/bar/dock images and inspect them; document the folder tree and capture commands.
- [x] Obtain one fresh review, address material findings, show screenshots/tree, and stop for the owner's testing.

## Ledger

- Original item and shipped dock backup: `/tmp/ryoku-imi-original-20261128`.
- Baseline catalogue tests: 84 passed. Printed sample smoke failure is an intentional test fixture, not a suite failure.
- Baseline native Imi experiment: `/tmp/imi-desktop-drdlt7pe`; original Scene instantiates a large type graph and exceeded the 30-second experiment deadline. Its log contains existing optional-resource/protocol warnings. This is not an acceptance result.
- Ruling: execute in the existing owner-requested feature branch, without creating a new worktree or committing unrelated WIP. The sequential review contract already authorizes implementation; no repeated design approval is needed.

- Ruling: the combined full bundle has more than the old 2048-file limit. Catalogue and backend now share a 4096-file cap (unchanged 256 MiB per-file/512 MiB per-item byte caps); boundary tests prove 4096 accepted/4097 rejected. Shared assets moved into one tree. This accommodates the actual bundle rather than omitting its referenced assets.
- Native bar loaded and reported correct isolated role state. Its default is vertical, so the fixture now accepts the actual vertical-bar namespace as well as the horizontal one. No native runtime errors were found in that initial load.


## Final implementation and evidence (2026-11-29)

- Only Imi is the active candidate. Caelestia was read-only inspected, then explicitly skipped by the owner. No Caelestia or Tansu files were changed. Gokko/Python WIP and shipped Kairos remain intact.
- Full-bundle extras, bar and dock have separate lifecycle entries. Reusable menu, dashboard and clock controls now live under shared/. The optional dock/settings/media/drawing implementation is removed from Ryoku and owned by this item; shared platform assets/helpers remain in core.
- Ruling: body-identical stateful services are not interchangeable when their imports select different owners. The review found platform service/config/state bindings accidentally redirected into old Imi stubs. Restored stage.services and platform dock utility preferences; a native regression failed those identity/navigation assertions before the fix and passed afterward.
- Ruling: the platform remains the single owner of alarms/timers and sound preferences. Existing platform values win if legacy private values differ; keep the original private config intact. Imi formatting/world clocks remain private. TimerAlerts contains presentation state only, and the generic timer engine emits its Pomodoro phase event. Dashboard drafts, stopwatch laps, alarm counts and mode actions use the same engine/state owner.
- Private Imi state now uses its canonical subshell folder and is safely snapshotted from legacy state without changing the platform file or overwriting an existing copy. Four migration tests pass, including the new RED/GREEN state-preservation case.
- The owner's notification screenshot exposed a missing theme icon rendered as literal text. Standard icon aliases and known symbols now select a bounded glyph; the native missing-icon regression failed before and passed after. The actual notify-send reproduction is captured under screenshots/bar/notification.webp.
- The generic dock editor failed to load without Imi because Loader.implicitHeight is read-only in the installed Qt. The native core-settings check caught this; the redundant assignment was removed and the check passes.
- Captured ten actual native images using stock Hyprland/Quickshell in a private session, with a native 1920x1080 headless output. Full screenshots, direct component crops, actual app-menu action, notification reproduction and rounded settings window are visually inspected. WebP conversion is lossless. Media groups are connected to the existing Hub/Store modal.
- Catalogue suite: 87 passed. Item migration suite: 4 passed. Full Store backend Go suite passed. Full Imi fatal QML lint and core editor lint passed; binding scan covered 1678 QML files and passed. Whitespace, window-manager isolation and delivery checks passed (delivery emits harmless warnings for tracked files deleted in this WIP tree).
- Packed installation/removal/preservation: /tmp/imi-install-dn53wwgl/result.json. Payload: /tmp/imi-install-dn53wwgl/payload. Includes all ten screenshots and final runtime code.
- Native evidence: /tmp/imi-platform-green.log, /tmp/imi-packed-native.log (first four cases passed before a subsequently fixed core editor failure), /tmp/imi-packed-native-rest.log (8 passed), and /tmp/imi-final-packed.log (final payload: Clock/full/extras/bar/dock checks). Fixtures use real private compositor processes with a fixture Wm snapshot, not hardware/resource certification.
- Capture provenance: screenshots/capture.json; raw captures: /tmp/imi-capture-final. Inline handoff gallery: /tmp/imi-review-gallery.html.
- One fresh read-only review and its focused fix recheck were completed; material findings were addressed and regression checked. Minor retained legacy gaps are described in tests/README.md.
- Final release check rejects only old resource measurements (Imi 2.0.2 versus 2.1.0, plus already-known Gokko/Python records). Do not relabel them. Downloads remain paused for new measurements and owner acceptance.
- Temporary install/native caches exhausted /tmp during final packing; removed only disposable Imi fixture copies/caches, retained sources, payloads, logs and captures, then the final install passed.
- No commit, push, merge, deployment, package installation or live desktop change was performed. Keep the existing feature branch for the owner's review; the owner's sequential test gate overrides a generic branch-integration menu.
- STOP after handoff: wait for the owner to test Imi and explicitly authorize the next candidate. Do not resume Caelestia or begin Tansu autonomously.

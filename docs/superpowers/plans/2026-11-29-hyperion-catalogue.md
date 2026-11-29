# Hyperion catalogue modernization implementation plan

> **For workers:** use the existing modular-subshell contract and test each independently loadable entry. Keep changes local; do not commit, push, merge, publish, or change the running desktop.

**Goal:** update the retained catalogue for Ryoku v2 Hyperion, remove retired offerings, provide honest showcase media, and document how developers build and port modular subshells.

**Architecture:** reuse the platform services, metadata-only catalogue, independent contribution loaders, and full-bundle preset introduced for Gokko, Python and Imi. Store code belongs in its item; Ryoku owns generic interfaces and user selections. Hub exposes complete subshells in Desktop and independent bars, docks and launchers in Appearance, with search, install progress, availability reasons and preview galleries.

**Tech stack:** QML/Quickshell, Go backend, Python catalogue tooling, native private desktop capture.

**Spec:** the owner's 2026-11-29 request in this thread; `docs/modular-subshells.md` defines the existing interfaces.

## Publication follow-up, 2026-11-29

The owner subsequently requested committing and pushing all completed work in
`ryostore-revamped` on `modular-subshells`. This supersedes the local-only
publication constraints below for this repository. Hyperion core and the legacy
catalogue remain local; no desktop deployment is included.

The optional authored-design follow-up is also included: Subshell design keeps
each component's authored shapes and typography, while both it and the four
Ryoku styles follow the Settings palette. Contributor guides and templates cover
the shared adapter contract. Existing showcase images retain their actual
system-style capture provenance.

Fresh pre-commit checks pass 93 tooling tests and all 16 item suites. Fifteen
registry manifests and 6,078 payload files match their hashes. The release check
still reports exactly 13 historical measurement version gaps and no other
errors; all 14 changed candidates remain paused for fresh measurements and owner
testing. Shima's upstream-pin workflow now follows its `subshells/iris` move.

## Constraints

- No push, merge, publication, live installation or live desktop reconfiguration.
- Preserve the existing Hyperion WIP and Store branch `modular-subshells`.
- Kairos remains bundled in Ryoku. Caelestia remains skipped and unavailable.
- The owner now authorizes all remaining listed migrations; the previous per-item approval pause is superseded.
- Remove Nacre, Obi and Sumi from the catalogue and selectable UI. Remove Store tool/app installation offerings, Ryotunes skins, decor images and launcher images. Keep Fastfetch under Decor. Remove obsolete rice offerings and their old source from the owned catalogue.
- Retain useful legacy receipt/removal compatibility when retiring a provider; removed offerings must not remain installable through another UI route.
- A complete choice is `subshell`; an independently selected bar is `barStyle`. Only declare components the source actually supplies.
- Source for optional designs stays in Store. Independent entries never instantiate a sibling bar/dock/launcher implicitly.
- Screenshots are real native captures with matching wallpaper, readable surfaces and direct component crops. Do not fake UI, relabel old pictures, or edit captured pixels.
- Do not fabricate current measurements or acceptance. Keep changed items paused until their required checks are satisfied.
- Omit attribution trailers and automation references from authored commit/PR messages; no commits are needed for this task.
- Keep scratch data outside the repositories, bounded in size; `/tmp` and the home filesystem are nearly full.

## Review focus

1. Retired items must disappear from browse/search and reject new installation, while owners can still remove an installed receipt.
2. Every declared component loads independently and unloads without leaving surfaces/processes or replacing unrelated selections.
3. Installed and uninstalled media use the same groups without unpacking executable item source.
4. Empty search, offline catalogue, paused downloads, compatibility errors and failed installs show usable actions/reasons.
5. All retained themes must follow the platform style/palette and use current v2 APIs; hardware integrations are reported separately from isolated runtime checks.

## Tasks

### 1. Catalogue and platform audit

- [x] Inventory every retained item, provider, legacy source and Hub route; identify actual component boundaries and current API failures.
- [x] Preserve baseline refs and write findings/evidence in this plan's ledger.

### 2. Retired offerings and browse routes

**Files:** Store `barstyles/{nacre,obi,sumi}`, category registries/measurements; core `ryoku/apps/ryostore/backend/{catalog,routing,product_selection}.go`, QML store navigation, and relevant regression tests.

- [x] Add regression coverage for retired browse/install routes and retained Fastfetch under Decor.
- [x] Remove catalogue implementations and retire obsolete providers/navigation; retain removal compatibility when needed.
- [x] Verify catalogue build, Go provider/routing tests and QML navigation tests.

### 3. Shima and Nomarchy

**Files:** Store `subshells/iris/**`, `subshells/nomarchy/**` (moved from `barstyles/`); core changes only after coordinator review.

- [x] Inspect each real implementation; separate bundle extras/bar/dock/launcher where present and preserve public contribution IDs.
- [x] Bump versions, update metadata/README/credits and add independence/routing checks.
- [x] Run real isolated native load/switch/unload checks and capture multiple full/component states with matching wallpaper.

### 4. Tansu

**Files:** Store `subshells/tansu/**`; generic platform requirements go to coordinator.

- [x] Separate components that exist, reuse shared services, migrate private settings safely and keep the full preset meaningful.
- [x] Run independent/full/mixed native checks; document the folder tree and capture every supplied component.

### 5. QS Bar, Ricelin, Dynamic Island, Karuma, Orbit and Sukunabikona

**Files:** each named Store `barstyles/<id>/**`.

- [x] Audit and update each item for the current platform; bar-only offerings remain focused bars.
- [x] Separate any actual independently useful dock/launcher/extras and declare only supported presets.
- [x] Test load/switch/unload and capture several readable showcase states for each.

### 6. Remaining retained themes

**Files:** retained Chroma/Lumania and previously migrated Gokko/Python/Imi sources/metadata/tests.

- [x] Audit every retained theme against current v2 interfaces/style/palette; fix found compatibility defects.
- [x] Reuse existing verified media when still accurate; refresh anything rendered inaccurately.
- [x] Keep Caelestia explicitly unavailable rather than claiming it passes.

### 7. Hub and Store discovery/installation

**Files:** core `ryoku/hub/quickshell/{pages,components/shells,registry,schema}`, `ShellIndex.js`; Store QML/backend model and tests.

- [x] Reuse the current section hierarchy and Lithic tokens; remove retired editor rows/imports and dead routes.
- [x] Add usable local catalogue search/filtering, clear bundled/installed/available/paused states, install progress/error recovery, and grouped modal previews.
- [x] Verify the pages natively at useful window sizes, search/deep links and selection isolation.

### 8. Contributor documentation and templates

**Files:** Store `CONTRIBUTING.md`, `docs/{items,shells,modular-subshells,review}.md`, focused porting/capture guides and `templates/**`.

- [x] Write a complete start-to-finish v2 tutorial, folder contract, porting checklist, shared-service ownership rules, component interfaces, safe settings migration and troubleshooting.
- [x] Include minimal working full/bar/dock/launcher examples and explain when not to split an item.
- [x] Document reproducible install/runtime/mix/unload/media/resource checks and update generated/new-item templates to follow the same contract.

### 9. Integration and visual handoff

- [x] Regenerate all affected manifests and registries once workers have finished; no concurrent generated-file writes.
- [x] Run catalogue/item/backend/Hub tests, fatal QML lint, style/binding/delivery checks and a separate final review.
- [x] Record native evidence and genuine remaining release gates per item.
- [x] Present every final showcase image in an inline grouped gallery with zoom/modal and link developer guides/folder maps.
- [x] Confirm both checkouts stay local and no push occurred.

## Evidence ledger

- Baseline Store: `3ef8aa04646c89a03b7e7d8bc5c9279ad07440c2`, clean `modular-subshells` before this work. Core: existing uncommitted modular work on `hyperion`; preserve it.
- Prowl CLI is unavailable; use focused filename/literal searches as fallback.
- Resource constraints: `/tmp` had ~1.1 GiB free; home ~5.2 GiB free. Run private sessions with a bounded task-specific scratch root and remove only their disposable caches after collecting evidence.
- Ruling: modernize the existing QML/Go UI and component contract without a replacement visual design; this follows the owner's request to proceed and preserves existing user flows.

### Integration progress

- Removed Nacre/Obi/Sumi sources and their resource records from this catalogue. Legacy source is isolated on local branch `hyperion-catalogue-retirement`; retired rices/skins/art/bundles/installers removed there. Core default providers and install routing reject retired offerings, including alternate-source requests; installed legacy receipts retain removal. Fastfetch and emblems are grouped under Decor.
- Shima (`iris`) and Nomarchy move from barstyles to subshells without changing IDs. Packed-receipt reclassification is covered by Go tests, preserving independent choices and refusing locally modified payloads.
- Hub adds searchable galleries for bars/subshells and component discovery shelves for docks/launchers. Component installs use the owning package; selection changes only the chosen component. Media stays metadata-only and uses existing grouped modal previews. Native page probe caught missing local QML exports and a wrong retry control; corrected.
- One `Ryoku.Ui.Singletons.StylePalette` maps legacy colour roles onto Lithic. Both shell `Theme` and older `Tokens` follow it. `tests/ui/shell-style-check.py` passed 96 live design/source/contrast/tint/mode combinations for both APIs. `StyleRect` is the shared surface adapter with opt-in canonical child clipping; native four-style gradient/border/overflow probe passes.
- Private native desktop tooling now stages checkout Ui/Lithic modules and their fonts, rather than accidentally testing deployed Ui. `QML_XHR_ALLOW_FILE_READ=1` is set in private environments; production shell already declares it and Store now does too.
- Evidence: `/tmp/hyperion-catalogue-backend.log` full Go suite passes; `/tmp/hyperion-ui-style-green.log` 96 live combinations; `/tmp/hyperion-hub-pages.log` every registered Hub page compiles; `/tmp/hyperion-store-flow.log` install/failure/search/context restoration passes; `/tmp/hyperion-store-shell.log` Discover/Library at 1180x760 and 980x640 pass. Remaining final checks are recorded below as they finish.
- Worker evidence is preliminary until final native/capture/packed results land. No resource records have been relabelled and no release gates are claimed satisfied by screenshots.

### Final verification progress

- Eight bars and their two real launchers have final native and packed-install evidence in `barstyles/qsbar/tests/VALIDATION.md` and scratch `bars/final-validation.json`. Tansu 2.0.0 has 9 focused tests, 13 native scenarios, four file-selected styles, real package checks and 20 native lossless images; its `tests/evidence.json` records exact runs and honest helper-only changes after capture.
- Nomarchy final actual-payload native matrix passed 9 modes and private install/preset/mixed/removal. Shima's final visual pass found first-paint text loss in a prewarmed settings mask; final media acceptance remains open while that rendering issue is investigated.
- Gokko/Python/Imi are receiving the final shared-style/surface audit; prior approved layouts remain the baseline. A fresh QML import caught null CommonJS `module` values in shared JS helpers. A regression reproduces it; all nine shared libraries now guard null modules and the complete shared JS suite passes.
- Current-source native scaffold verification passes all five independent entries using the long scratch root. The shared Desktop automatically owns short runtime socket aliases and source Ui/Lithic/font staging. Shell IPC Go tests pass. Hub catalogue native checks pass real image readiness, fitted/100% panning, selected-part isolation, owning-package installation, paused gating, search/empty states and catalogue-error recovery.
- The broad Hub backend Go suite is outside the changed backend surface (`git diff --quiet HEAD -- ryoku/hub/backend` passes). It fails on this host due to absent `cwebp`/bubblewrap media tooling and an existing card protocol-key fixture failure. The unrelated backend was not changed to make that suite green; focused changed Hub QML checks pass. Keep that environment limit visible in the final validation record.
- A fresh independent read-only review is running over core catalogue transactions, retirement, shared style APIs, Store UI and Hub discovery/media flows. Central generated catalogue files remain untouched until all source workers finish.

- The independent integration review confirmed five issues. Backend regressions reproduce unsafe packed migration cleanup, mixed-preset ACTIVE state, missing shipped launcher preset declarations and retirement bypass through automatic requirement repair; focused fixes are being implemented. The fifth issue (entrypoints without local-file XHR permission) is fixed in welcome, keys-hint and ryopin. `tests/ui/style-entrypoints-probe.sh` reproduces Lithic/dark without permission and passes Material/light for all three using their production pragmas. Final fatal QML lint passes the Hub, Store, Ui, shared services/barkit and those entrypoint trees.
- Core user/developer docs now describe the current Appearance/Desktop routes, complete versus independent selection, metadata-only galleries, retired editors and supported Store providers. Obsolete marketplace/installer instructions were removed rather than left as current guidance. The legacy catalogue README no longer links deleted authoring guides.
- Resource policy remains strict: `build.py --check` also reports an existing record whose version differs from its candidate, even when paused. Retain those truthful old records and report the release gate; do not relabel them or weaken the checker to obtain a green release result.

- All five confirmed integration issues and the follow-up full-identity mismatch now have passing regressions. Packed cleanup preserves unreceipted data; preset activity is consistent across catalogue/shipped/unlisted/offline paths; applying Kairos/Orpheus selects the declared launcher; requirement repair cannot reinstall retired bars. Root rebuilt the corrected backend and reran `go test -count=1 ./...` successfully. The original independent review's four Go repros also pass.
- Final root checks: 29 changed/shared JS suites passed, 90 revamped-tooling tests passed, 139 legacy-tooling tests passed; legacy catalogue/product validation passed. Fatal QML lint passes; binding scan finds no repeated property in 49 changed/new QML files. Source-only keyword/doc edits after native probes do not change the tested flows.
- Gallery review caught QS Bar's duplicate Layout state. A fresh source-backed native capture uses public `qsbar settings layout`, shows the actual populated Layout page, and captures its shorter window directly. Its final live-style/load/switch/unload case passed. The shared bar test helper now reuses Desktop runtime aliases; other captures preserve original helper hashes and exact archived source rather than pretending they were recaptured.
- A second independent review is checking the corrected integration and final item contracts/documentation. Final Shima migration/media and Gokko/Python/Imi export/package evidence are still being finalized; central source generation remains sequential after their source freeze.

- Final item command runner passed: 16 items, 0 failed (Caelestia/profile have no tests; the legacy QS size probe requires a session and was skipped under the private runtime, while the retained source-backed native bar check passed). `/tmp/hyperion-all-items-final.log` contains exact commands/results.
- Follow-up review found two additional edge cases: Tansu advertised settings owned only by full extras, and long scaffold IDs exceeded component limits. Optional `shell.settings.requiresSubshell` now travels through schema/tooling/backend/index and gates Hub by the selected complete subshell; the native action regression and JSON/TOML tests passed after failing before the fix. Tansu private package check passed at `tansu-install-nvoigxww`. Generator replacement is single-pass, with stable bounded contribution IDs; regression cases include names containing the original template placeholder. All 93 tooling tests and fresh complete backend tests pass.
- Final source-backed bar gallery contains 37 distinct native images and has been rendered inline. Other bar capture records retain exact original helper SHA/timestamps; archived/reconstructed source snapshots verify every recorded harness hash. Subshell gallery waits Shima final first-presented-frame diagnosis and final retained package evidence.
- The image renderer has a 25 MiB inlined-page limit. Galleries paginate the original native files below that limit, with no resizing or pixel edits. Both Tansu pages have been visually checked and rendered inline, covering all 20 distinct images. The Gokko/Python/Imi gallery waits replacement of Python’s empty powered-off network capture with a useful real calendar scene and the last dock-ink palette correction.
- Final dead-source audit removed the now-unreferenced core `NacreConfig.js` editor module. Remaining `SumiEdge` is a shared public edge primitive used by current frame menus, rather than a retired selectable Sumi implementation. Official account-profile bootstrap data remains separate from the retired rice catalogue; existing profile functionality was preserved. Hosting docs now distinguish retired offerings from official-only supported categories and state the current 4096-file/measurement rules.

- Final retained-theme proof: `/home/nero/.cache/ryoku-hyperion-catalogue/retained/final-proof-20261129T090817Z/proof.json`; root verified its expected SHA and all 84 archived file hashes. Gokko/Python/Imi cover 576 source/packed live appearance states, 39 source lifecycle modes and packed representative suites, with 35 accepted native images plus previews.
- Shima latest actual-payload native run passes all 11 modes, including 22 widgets, generic launcher routing, palette changes and unload. Strict settings first-buffer checks pass eight opens after public morph settlement and queued frame presentation; prior blank sampling was taken during animation. Production and full-scene media hashes remain exact. Nomarchy runtime/package checks pass; only five media closeups are being tightened with new native timestamps.
- Catalogue generation passed. The release check reports exactly 13 existing older measurement records and no generated-file errors; Lumania remains paused without a current record. No historical measurement was relabelled. Root delivery and window-manager isolation checks pass. Native image pages paginate unchanged original files under the renderer limit; final total is 121 distinct pictures.

### Final local handoff

- All implementation, documentation, generation and visual handoff tasks are complete. All 121 distinct native pictures were presented across six interactive pages without resizing or editing their pixels. Every item retains its folder map, capture provenance and validation commands.
- Shima's final actual package passed 11 native cases, including eight settled first-buffer Settings checks; Nomarchy passed nine cases plus two fresh framing modes. The final five Nomarchy closeups have genuine new native timestamps and narrower direct regions. The final private packages match 1116 Shima and 412 Nomarchy authored files. Exact evidence is in `/home/nero/.cache/ryoku-hyperion-catalogue/shima-nomarchy/IMPLEMENTATION.md` and its audit indices.
- Final sequential generation succeeds. `tools/build.py --check` exits 1 solely for 13 historical measurement-version gaps, with no stale generated file or other error. All 14 changed designs remain paused until fresh resource measurements and owner acceptance. Caelestia remains explicitly skipped. Imi and Tansu retain their declared Hyprland requirements.
- Final local branches and HEADs remain unchanged: core `hyperion` at `06bea4e74df4f134ac10b2d993e3d0d3960f5126`, revamped Store `modular-subshells` at `3ef8aa04646c89a03b7e7d8bc5c9279ad07440c2`, legacy retirement `hyperion-catalogue-retirement` at `3b47b0f668e10feca4c3f4b41a683b88224dcdb7`. All three whitespace checks pass. No commits, pushes, merges, deployments, package installations or live configuration edits were made during this continuation.
- The final validation index is `/home/nero/.cache/ryoku-hyperion-catalogue/validation/functional-summary.json`. It preserves the unrelated unchanged Hub backend suite's host-tool and existing fixture failures, alongside the passing changed-surface checks and release gates.

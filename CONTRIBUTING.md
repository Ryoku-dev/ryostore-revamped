# Contributing to RyoStore

Keep one item in one folder, with a clear owner and independently usable parts.
Python 3.11 or newer runs the catalogue tools. Native checks also need the current
Ryoku v2 Hyperion checkout and its packaged QML dependencies.

1. Create a local branch and scaffold an item:
   `python3 tools/new.py subshell my-desktop` (add `--bar-only` for a bar without a complete preset).
   New shell templates start unlisted. Replace the sample preview and author details.
2. Follow [the modular subshell guide](docs/modular-subshells.md) to build a new
   design, or [the porting walkthrough](docs/porting.md) to bring existing code.
   Use [the platform API](docs/shells.md) and [metadata reference](docs/items.md).
3. Keep each real bar, dock, launcher and full-desktop extra separate. Declare
   only the parts the code actually supplies. Test every entry alone and mixed
   with another package before calling it modular.
   Preserve authored shapes and typography for the optional Subshell design
   mode; both that mode and the four Ryoku styles keep the Settings palette.
   Include the [shortcut ledger and announcement](docs/upstream-maintenance.md#shortcut-ownership-and-contribution-gates).
   Preserve Ryoku's wallpaper, clipboard, control-menu and Hub actions.
4. Capture real, readable previews using [the showcase guide](docs/showcases.md).
   Every supplied component needs its own images; a wallpaper alone is not a preview.
5. Bump `version`, run `python3 tools/build.py subshells/<id>`, then
   `python3 tools/test.py subshells/<id>`. Run tooling tests with
   `python3 -m unittest discover -s tests -p 'test_*.py'`.
   Generated manifests and registries belong in the change; never hand-edit them.
6. Include native load/show/hide/unload and mixed-selection evidence, source and
   wallpaper provenance, dependency/file/network details, and the folder map in
   the item's README. Review [the acceptance gates](docs/review.md), including
   current resource measurements. `python3 tools/build.py --check` is the final
   generated-file and measurement gate.
7. Submit a focused pull request with maintenance contact and upstream credits.
   Do not describe isolated screenshots as hardware or release certification.

Ryoku ships Kairos and Orpheus. Their implementations stay in Ryoku. Optional
subshells live here. Nacre, Obi, Sumi, legacy rices, Ryotunes skins, decor/launcher
art, account profiles and software/tool installation bundles are retired offerings. Fastfetch
presets and emblems remain in the legacy catalogue under Decor; developer tools
in this repository are maintained tooling, not products to install.

You maintain what you submit. Preserve upstream licences, NOTICE and provenance;
explain how future upstream changes will be ported. Keep incomplete work
`listed = false`. To show an existing candidate while preventing downloads, use
`downloadPaused = true` with an honest `downloadPauseReason`. Installed copies
remain removable. Removing a pause is a release decision after the checks pass.

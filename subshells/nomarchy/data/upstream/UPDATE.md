## Upstream update: nomarchy

- [basecamp/omarchy](https://github.com/basecamp/omarchy): [9bc01e7ce6f1 → 12955d194b66](https://github.com/basecamp/omarchy/compare/9bc01e7ce6f1b1f30fde9605acc64a86fe11b08b...12955d194b6634b047d2e776c6a0ed6cf231d158) (pin kept)

Upstream is merged per file after the item's import transforms. A conflicting file keeps its previous local content and is listed below; the pin advances regardless. `build.py --check` fails until every conflict is resolved. No automatic merge or installation is enabled.

### Conflicts to resolve

Resolve each file by hand, then run `tools/upstream.py resolve nomarchy <file>`.

- [ ] qml/plugins/panels/weather/Panel.qml (shell/plugins/panels/weather/Panel.qml): overlapping upstream and local edits

### Blockers

- Candidate static validation failed: subshells/nomarchy/data/upstream/conflicts.json: unresolved upstream conflict in qml/plugins/panels/weather/Panel.qml: overlapping upstream and local edits (resolve it, then run tools/upstream.py resolve nomarchy qml/plugins/panels/weather/Panel.qml)

### Warnings

- Upstream changed the source of Ryoku adapter bin/omarchy-agent-account-add: bin/omarchy-agent-account-add (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-account-exec: bin/omarchy-agent-account-exec (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-account-state: bin/omarchy-agent-account-state (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-agent-account-use: bin/omarchy-agent-account-use (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-default-editor: bin/omarchy-default-editor (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-launch-floating-terminal-with-presentation: bin/omarchy-launch-floating-terminal-with-presentation (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-launch-terminal: bin/omarchy-launch-terminal (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-system-lock: bin/omarchy-system-lock (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter bin/omarchy-weather-location: bin/omarchy-weather-location (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter data/config/omarchy/shell.json: config/omarchy/shell.json (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter data/default/omarchy/omarchy-menu.jsonc: default/omarchy/omarchy-menu.jsonc (Ryoku adapter (protected in schema 1).)
- Derive on upstream head failed: default/hypr/looknfeel.lua: unrecognised Lua
- 227 keybinding ledger finding(s) still need a decision; see data/KEYBINDINGS.md

### Review and acceptance

- [ ] Verify independent/full/mixed entry loading and complete unload.
- [ ] Verify Settings palette and Ryoku/authored design modes.
- [ ] Review keybinding ports and announce remaps/exclusions.
- [ ] Capture changed UI and run version-matched resource measurements.
- [ ] Owner review; downloads stay paused until accepted.

### Ryoku platform shortcuts

Items never bind these chords; Ryoku routes them to the selected component.

| Shortcut | Ryoku command |
| --- | --- |
| SUPER+W | `ryogami wallpaper ui` |
| SUPER+V | `ryoku-shell clipboard` |
| SUPER+ESCAPE | `ryoku-shell quicksettings` |
| SUPER+COMMA | `ryoku-shell hub open` |
| SUPER+PERIOD | `ryoku-shell subshell-settings` |
| SUPER+SPACE | `ryoku-shell launcher` |
| SUPER+K | `ryoku-shell cheatsheet` |
| SUPER+TAB | `ryoku-shell overview` |
| SUPER+L | `ryoku-shell lock` |

The item’s `data/KEYBINDINGS.md` records each port, remap, exclusion and outstanding definition. Compositor keymaps are excluded automatically; only global shortcut and IPC definitions need a decision.

### Affected files and components

| Source | Port | Components | Result |
| --- | --- | --- | --- |
| agents/skills/mise-tools.md | outside port | shared | outside port |
| bin/omarchy-agent-account-add | bin/omarchy-agent-account-add | shared | Ryoku adapter |
| bin/omarchy-agent-account-dispatch | outside port | shared | outside port |
| bin/omarchy-agent-account-exec | bin/omarchy-agent-account-exec | shared | Ryoku adapter |
| bin/omarchy-agent-account-state | bin/omarchy-agent-account-state | shared | Ryoku adapter |
| bin/omarchy-agent-account-use | bin/omarchy-agent-account-use | shared | Ryoku adapter |
| bin/omarchy-agent-resume | outside port | shared | outside port |
| bin/omarchy-agent-usage-agy | outside port | shared | outside port |
| bin/omarchy-agent-usage-cursor | outside port | shared | outside port |
| bin/omarchy-agent-usage-grokbot | outside port | shared | outside port |
| bin/omarchy-boot-partitions | outside port | shared | outside port |
| bin/omarchy-boot-switch | outside port | shared | outside port |
| bin/omarchy-boot-sync | outside port | shared | outside port |
| bin/omarchy-crash-watch | outside port | shared | outside port |
| bin/omarchy-default-editor | bin/omarchy-default-editor | shared | Ryoku adapter |
| bin/omarchy-dock | outside port | dock | outside port |
| bin/omarchy-drive-automount | outside port | shared | outside port |
| bin/omarchy-install-ai-cli | outside port | shared | outside port |
| bin/omarchy-install-and-launch | outside port | shared | outside port |
| bin/omarchy-install-flatpak | outside port | shared | outside port |
| bin/omarchy-install-gaming-geforce-now | outside port | shared | outside port |
| bin/omarchy-install-video-decode | outside port | shared | outside port |
| bin/omarchy-launch-floating-terminal-with-presentation | bin/omarchy-launch-floating-terminal-with-presentation | shared | Ryoku adapter |
| bin/omarchy-launch-terminal | bin/omarchy-launch-terminal | shared | Ryoku adapter |
| bin/omarchy-remove-gaming-steam | outside port | shared | outside port |
| bin/omarchy-snapshot | outside port | shared | outside port |
| bin/omarchy-system-factory-reset | outside port | shared | outside port |
| bin/omarchy-system-lock | bin/omarchy-system-lock | shared | Ryoku adapter |
| bin/omarchy-system-reboot-tiny | outside port | shared | outside port |
| bin/omarchy-system-stats-memory | outside port | shared | outside port |
| bin/omarchy-theme-set-splash-colors | outside port | shared | outside port |
| bin/omarchy-theme-set-vscode | outside port | shared | outside port |
| bin/omarchy-update-system-pkgs-when-conflicted | outside port | shared | outside port |
| bin/omarchy-weather-location | bin/omarchy-weather-location | shared | Ryoku adapter |
| config/btop/btop.conf | outside port | shared | outside port |
| config/omarchy/shell.json | data/config/omarchy/shell.json | shared | Ryoku adapter |
| default/agents/skills/omarchy/SKILL.md | outside port | shared | outside port |
| default/agents/skills/omarchy/system.md | outside port | shared | outside port |
| default/bash/completions | outside port | shared | outside port |
| default/bash/env-bootstrap | outside port | shared | outside port |
| default/bash/init | outside port | shared | outside port |
| default/hypr/apps/games.lua | outside port | shared | outside port |
| default/hypr/apps/steam.lua | outside port | shared | outside port |
| default/hypr/bindings/dictation.lua | outside port | shared | outside port |
| default/hypr/dictation-backend.lua | outside port | shared | outside port |

All 421 file changes are retained in `data/upstream/report.json`.

### Changed shortcut definitions

- default/hypr/bindings/dictation.lua: 1 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/agents/Panel.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/menu/Menu.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/menu/MenuModel.js: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.

### Contributor credit

Upstream commits (original authors and links):

- [80d88d53c86a](https://github.com/basecamp/omarchy/commit/80d88d53c86af26582562923fc387c9be05fe257) — Emir Beganović: Insert Secure Boot kernel switches before -- (#21252)
- [f0dc841c9926](https://github.com/basecamp/omarchy/commit/f0dc841c9926b495d07fe6abfa725425179f903f) — Emir Beganović: Keep trial entry in BootOrder and finalize on stale BootCurrent (#21261)
- [3563cc9e028f](https://github.com/basecamp/omarchy/commit/3563cc9e028fa088c5b4e2b8931abb2ac52429ca) — Marcelo Alcantara: Enable Apple Silicon GPU support in btop (#21186)
- [d6497e8f1dc4](https://github.com/basecamp/omarchy/commit/d6497e8f1dc4cfefe5936dc11dd6d138c5592fc6) — Omarchybot: Dual boot Windows on systemd-boot with Omarchy&#x27;s images on an XBOOTLDR partition (#21250)
- [35a994f32124](https://github.com/basecamp/omarchy/commit/35a994f32124d84be5633a7d731f96bc94daebfb) — Yinan Zhou: Fix boot-sync signing with ukify 262 (#21084)
- [8210b67b7f0d](https://github.com/basecamp/omarchy/commit/8210b67b7f0d59d8944e60382fe652d77dcd9061) — Omarchybot: Make the dock glassy by default, set like the bar&#x27;s background (#21224)
- [952b9dd31159](https://github.com/basecamp/omarchy/commit/952b9dd3115968358154d1a0ed71a9eb24c6c8e2) — David Heinemeier Hansson: Tag Proton games launched outside Steam, and keep every game from idling (#21283)
- [be7119ce1966](https://github.com/basecamp/omarchy/commit/be7119ce19664c8fbd5dee17afb709d0c775c479) — Omarchybot: Update translations (#21297)
- [765a40cc43b6](https://github.com/basecamp/omarchy/commit/765a40cc43b69d7ce83683554e7511097a32d6e3) — Omarchybot: Give a KEYMAP-only console its XKB layout while the splash&#x27;s hooks wait on a .pacnew (#21290)
- [b918a78db076](https://github.com/basecamp/omarchy/commit/b918a78db0764ee1d215d66a609f8bc3df49517e) — David Heinemeier Hansson: Quit Steam before removing it (#21309)
- [b1170260ce80](https://github.com/basecamp/omarchy/commit/b1170260ce80826fc8287bd02dd5d77a404a82d3) — Omarchybot: Call the Cursor editor Grok Build, with Grok&#x27;s mark (#21307)
- [e6079f6725af](https://github.com/basecamp/omarchy/commit/e6079f6725aff883ffec14d965e3b0b9c6da476c) — Omarchybot: Update translations (#21317)
- [a900c1f706e4](https://github.com/basecamp/omarchy/commit/a900c1f706e4b87bc901044e5e15c02fd521e720) — David Heinemeier Hansson: Make agent notifications consistent: ready again, title and description, agent logos (#21128)
- [5742de23cc30](https://github.com/basecamp/omarchy/commit/5742de23cc307c79b37f25e5b6b5134882035ba3) — David Heinemeier Hansson: Add Auto Dock: a glassy shelf only once the workspace has a window (#21145)
- [b6127f6c0914](https://github.com/basecamp/omarchy/commit/b6127f6c0914cd48a83ccea000af2d5e72c39332) — Emir Beganović: Fix T2 repo migration for providers and included files (#21281)
- [70a06cf45b6b](https://github.com/basecamp/omarchy/commit/70a06cf45b6b4d53529478ea4b0d7a40aaeb8ebb) — Emir Beganović: Quiet T2 Mac fan curve under bursty loads (#21316)
- [639b13a5c1b6](https://github.com/basecamp/omarchy/commit/639b13a5c1b6359f8f79316d705ed2de5ec7aed3) — Omarchybot: Update translations (#21318)
- [b06379149f71](https://github.com/basecamp/omarchy/commit/b06379149f71ddf04210418c4128732a5d282b4a) — Emir Beganović: Keep agent dispatchers out of the package tree (#21109)
- [10fd49cba371](https://github.com/basecamp/omarchy/commit/10fd49cba37102cd8daf991ccd5ad0e17fa20dc6) — Emir Beganović: Skip NVIDIA DRM devices in omarchy-splash-hold (#21280)
- [10fcf81879d6](https://github.com/basecamp/omarchy/commit/10fcf81879d6a640bc28c5fbad7100c3f0a7e2d5) — Jaša Šonc: Retry mounting a freshly unlocked drive until UDisks2 allows it (#21151)
- [ead317fb5461](https://github.com/basecamp/omarchy/commit/ead317fb5461efe10f349606b6c7ed85fc0181d5) — Omarchybot: Update translations (#21319)
- [4ec0b8c8dc51](https://github.com/basecamp/omarchy/commit/4ec0b8c8dc510fccbce3af9c4033d4dedfa225ba) — Emir Beganović: Wait for a connected native display before leaving firmware splash (#21279)
- [a072450ce493](https://github.com/basecamp/omarchy/commit/a072450ce49391bfbdcfd0a609c99dca1fd8e207) — Birk Skyum: Keep KillMode=process intact and wait for network in omarchy-agent-resume (#21296)
- [0985624a956d](https://github.com/basecamp/omarchy/commit/0985624a956de9330661d7371f0bbbe4c2af7d13) — Birk Skyum: Keep terminals alive when a child process hits the OOM cap (#21315)
- [9cbb9068269b](https://github.com/basecamp/omarchy/commit/9cbb9068269bf3c5db79b8a6e34c9db561e7d0b8) — Birk Skyum: Give the HP OmniBook Ultra 14 working speakers and microphones (#21328)
- [2ac6b0f9450d](https://github.com/basecamp/omarchy/commit/2ac6b0f9450d79c765b2213f57c137db0b36e15d) — Omarchybot: Update translations (#21331)
- [4d0085be3422](https://github.com/basecamp/omarchy/commit/4d0085be342243ad8c67a902b73c50ffe05d8b87) — Birk Skyum: Defer app-graphical.slice MemorySwapMax cap from #21315 (#21332)
- [dbc2c902f532](https://github.com/basecamp/omarchy/commit/dbc2c902f5322caf933469c38120215b421b55da) — Alexander Holbreich: Recover device trees a snapshot restore left behind (#20861)
- [874548a37e5b](https://github.com/basecamp/omarchy/commit/874548a37e5b0da0846db7f80f3f3011a6f9bcd4) — Jake Potrebic: Wait for the next track&#x27;s title before showing the media skip OSD (#19556)
- [73d9734780be](https://github.com/basecamp/omarchy/commit/73d9734780be44073226235e3848efcc54638dbc) — Vishal Agrawal: Keep Antigravity usage refreshes from opening sign-in tabs (#21313)
- [149315c3e686](https://github.com/basecamp/omarchy/commit/149315c3e686334de462043a89abeed0f358df21) — Omarchybot: Add --local-model, --provider, and --every-login to omarchy agent resume (#21372)
- [2847263b515d](https://github.com/basecamp/omarchy/commit/2847263b515d2a1871aaf200c247ff21d4bca3dd) — David Heinemeier Hansson: Add Tiny: lean Hyprland session and Ctrl+Reboot menu variant (#20674)
- [f21ee8558720](https://github.com/basecamp/omarchy/commit/f21ee8558720871b39fb51070cb3afe66bb9c426) — Omarchybot: Update translations (#21379)
- [7783a2466660](https://github.com/basecamp/omarchy/commit/7783a2466660e66fc3a107d81631f292d20c7bf5) — Birk Skyum: Fix multi-kernel ESP exhaustion and duplicate hook rebuilds during systemd-boot sync and switch finalize (#21377)
- [157f6a4a9d4e](https://github.com/basecamp/omarchy/commit/157f6a4a9d4e17eef69de6b55392183aca96e63d) — Birk Skyum: Keep 95-omarchy-boot-trial.hook on disk until pacman -U finishes (#21383)
- [38a148313902](https://github.com/basecamp/omarchy/commit/38a1483139022390eaee2b95cb60a3f79de81b80) — David Heinemeier Hansson: Add omarchy system stats memory for real memory and model headroom (#21385)
- [44b06cf9dd64](https://github.com/basecamp/omarchy/commit/44b06cf9dd6484fb60754124602d3844038c8234) — David Heinemeier Hansson: Start the document portal only where Flatpak or Snap is installed (#21387)
- [6bf049bc9171](https://github.com/basecamp/omarchy/commit/6bf049bc9171a6746b2cb1a98d0c2d002a407904) — David Heinemeier Hansson: Count per-CPU free pagesets as free in omarchy system stats memory (#21388)
- [d75c48196a64](https://github.com/basecamp/omarchy/commit/d75c48196a648e1de1197a6b60ee765cbafcf03d) — David Heinemeier Hansson: Keep dictation and the crash watcher off in Tiny (#21386)
- [322523c11279](https://github.com/basecamp/omarchy/commit/322523c11279ed36451049859d56d5b9c048b9ad) — Emir Beganović: Keep weather units accurate when wttr.in is unavailable (#21397)
- [87788b5d532b](https://github.com/basecamp/omarchy/commit/87788b5d532b6aa42ea76d9f5a95264f03e6198b) — Omarchybot: Update translations (#21398)
- [625fb3828922](https://github.com/basecamp/omarchy/commit/625fb38289229b5f797e5fd95d96be9258fe8f90) — Birk Skyum: Select V4L2 video decoder in Chromium on Snapdragon laptops (#21353)
- [12955d194b66](https://github.com/basecamp/omarchy/commit/12955d194b6634b047d2e776c6a0ed6cf231d158) — Birk Skyum: Enable s2idle deep sleep and USB power management on HP OmniBook Ultra 14 (#21408)

Local port contributors: carlos.
Original licences and notices are retained. Credit is recorded without attribution trailers.

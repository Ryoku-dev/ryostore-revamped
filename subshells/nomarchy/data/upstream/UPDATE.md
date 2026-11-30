## Upstream update: nomarchy

Source: [basecamp/omarchy](https://github.com/basecamp/omarchy).
[d9b970dd626d → 5b024bd9a1cc](https://github.com/basecamp/omarchy/compare/d9b970dd626da8fdf8174dada67c5e564664e2f8...5b024bd9a1ccf20cfaa444e2c357f014ac14732e)

Ryoku adapters and contributor edits are preserved by a mapped three-way merge. No automatic merge or installation is enabled.

### Review and acceptance

- Protected Ryoku adapter changed upstream: bin/omarchy -&gt; bin/omarchy
- Protected Ryoku adapter changed upstream: bin/omarchy-agent -&gt; bin/omarchy-agent
- Protected Ryoku adapter changed upstream: bin/omarchy-agent-account-add -&gt; bin/omarchy-agent-account-add
- Protected Ryoku adapter changed upstream: bin/omarchy-agent-account-exec -&gt; bin/omarchy-agent-account-exec
- Protected Ryoku adapter changed upstream: bin/omarchy-agent-account-home -&gt; bin/omarchy-agent-account-home
- Protected Ryoku adapter changed upstream: bin/omarchy-agent-account-list -&gt; bin/omarchy-agent-account-list
- Protected Ryoku adapter changed upstream: bin/omarchy-agent-account-mode -&gt; bin/omarchy-agent-account-mode
- Protected Ryoku adapter changed upstream: bin/omarchy-agent-account-remove -&gt; bin/omarchy-agent-account-remove
- Protected Ryoku adapter changed upstream: bin/omarchy-agent-account-rename -&gt; bin/omarchy-agent-account-rename
- Protected Ryoku adapter changed upstream: bin/omarchy-agent-account-state -&gt; bin/omarchy-agent-account-state
- Protected Ryoku adapter changed upstream: bin/omarchy-agent-account-use -&gt; bin/omarchy-agent-account-use
- Protected Ryoku adapter changed upstream: bin/omarchy-agent-prompt -&gt; bin/omarchy-agent-prompt
- Protected Ryoku adapter changed upstream: bin/omarchy-agent-usage-claude -&gt; bin/omarchy-agent-usage-claude
- Protected Ryoku adapter changed upstream: bin/omarchy-agent-usage-codex -&gt; bin/omarchy-agent-usage-codex
- Protected Ryoku adapter changed upstream: bin/omarchy-agent-usage-update -&gt; bin/omarchy-agent-usage-update
- Protected Ryoku adapter changed upstream: bin/omarchy-audio-input-mute -&gt; bin/omarchy-audio-input-mute
- Protected Ryoku adapter changed upstream: bin/omarchy-audio-input-set-default -&gt; bin/omarchy-audio-input-set-default
- Protected Ryoku adapter changed upstream: bin/omarchy-audio-output-set-default -&gt; bin/omarchy-audio-output-set-default
- Protected Ryoku adapter changed upstream: bin/omarchy-audio-output-sink -&gt; bin/omarchy-audio-output-sink
- Protected Ryoku adapter changed upstream: bin/omarchy-audio-output-switch -&gt; bin/omarchy-audio-output-switch
- Protected Ryoku adapter changed upstream: bin/omarchy-audio-output-volume -&gt; bin/omarchy-audio-output-volume
- Protected Ryoku adapter changed upstream: bin/omarchy-audio-sink-availability -&gt; bin/omarchy-audio-sink-availability
- Protected Ryoku adapter changed upstream: bin/omarchy-bar -&gt; bin/omarchy-bar
- Protected Ryoku adapter changed upstream: bin/omarchy-bar-text-color -&gt; bin/omarchy-bar-text-color
- Protected Ryoku adapter changed upstream: bin/omarchy-battery-low -&gt; bin/omarchy-battery-low
- Protected Ryoku adapter changed upstream: bin/omarchy-battery-status -&gt; bin/omarchy-battery-status
- Protected Ryoku adapter changed upstream: bin/omarchy-bluetooth-power -&gt; bin/omarchy-bluetooth-power
- Protected Ryoku adapter changed upstream: bin/omarchy-brightness-display -&gt; bin/omarchy-brightness-display
- Protected Ryoku adapter changed upstream: bin/omarchy-brightness-keyboard -&gt; bin/omarchy-brightness-keyboard
- Protected Ryoku adapter changed upstream: bin/omarchy-capture-screenrecording -&gt; bin/omarchy-capture-screenrecording
- All 810 blockers are retained in `data/upstream/report.json`.
- [ ] Verify independent/full/mixed entry loading and complete unload.
- [ ] Verify Settings palette and Ryoku/authored design modes.
- [ ] Review keybinding ports and announce remaps/exclusions.
- [ ] Capture changed UI and run version-matched resource measurements.
- [ ] Owner review; downloads stay paused until accepted.

### Ryoku-owned shortcuts

| Shortcut | Owner/action |
| --- | --- |
| Super+W | Ryogami wallpaper picker |
| Super+V | Ryoku clipboard |
| Super+Escape | Ryoku control menu |
| Super+, | Ryoku Hub |

The item’s `data/KEYBINDINGS.md` records each port, remap, exclusion and outstanding definition.

### Affected files and components

| Source | Port | Components | Result |
| --- | --- | --- | --- |
| .github/ci-qemu/Dockerfile | outside port | dock | outside port |
| .github/pull_request_template.md | outside port | shared | outside port |
| .github/workflows/ci-qemu-image.yml | outside port | shared | outside port |
| .github/workflows/i18n-check.yml | outside port | shared | outside port |
| .github/workflows/i18n-sync.yml | outside port | shared | outside port |
| .github/workflows/test.yml | outside port | shared | outside port |
| .github/workflows/visual-evidence.yml | outside port | shared | outside port |
| .greptile/files.json | outside port | shared | outside port |
| .oligarchyrc | outside port | shared | outside port |
| AGENTS.md | outside port | shared | outside port |
| agents/skills/audio-tuning.md | outside port | shared | outside port |
| agents/skills/command-metadata.md | outside port | shared | outside port |
| agents/skills/icon-font.md | outside port | shared | outside port |
| agents/skills/install-scripts.md | outside port | shared | outside port |
| agents/skills/migrations.md | outside port | shared | outside port |
| agents/skills/mise-tools.md | outside port | shared | outside port |
| agents/skills/motion.md | outside port | shared | outside port |
| agents/skills/oligarchy-tests.md | outside port | shared | outside port |
| agents/skills/shell-dev.md | outside port | shared | outside port |
| agents/skills/snapdragon-power-tuning.md | outside port | shared | outside port |
| agents/skills/visual-verification.md | outside port | shared | outside port |
| applications/Activity Monitor.desktop | outside port | desktop | outside port |
| applications/Amap.desktop | outside port | desktop | outside port |
| applications/Basecamp.desktop | outside port | desktop | outside port |
| applications/Bilibili.desktop | outside port | desktop | outside port |
| applications/ChatGPT.desktop | outside port | desktop | outside port |
| applications/DeepSeek.desktop | outside port | desktop | outside port |
| applications/Discord.desktop | outside port | desktop | outside port |
| applications/Game Vibes.desktop | outside port | desktop | outside port |
| applications/Google Contacts.desktop | outside port | desktop | outside port |
| applications/Google Maps.desktop | outside port | desktop | outside port |
| applications/Google Messages.desktop | outside port | desktop | outside port |
| applications/Google Photos.desktop | outside port | desktop | outside port |
| applications/HEY.desktop | outside port | desktop | outside port |
| applications/Herdr.desktop | outside port | desktop | outside port |
| applications/Netflix.desktop | outside port | desktop | outside port |
| applications/Qwen.desktop | outside port | desktop | outside port |
| applications/Spotify.desktop | outside port | desktop | outside port |
| applications/Weibo.desktop | outside port | desktop | outside port |
| applications/WhatsApp.desktop | outside port | desktop | outside port |
| applications/X.desktop | outside port | desktop | outside port |
| applications/YouTube.desktop | outside port | desktop | outside port |
| applications/Zoom.desktop | outside port | desktop | outside port |
| applications/icons/Amap.png | outside port | shared | outside port |
| applications/icons/Bilibili.png | outside port | shared | outside port |

All 5471 file changes are retained in `data/upstream/report.json`.

### Changed shortcut definitions

- bin/omarchy-menu-herdr-keybindings: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- bin/omarchy-menu-keybindings: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- bin/omarchy-menu-tmux-keybindings: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- config/hypr/bindings.lua: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/hypr/bindings/applications.lua: 5 added/changed, 17 removed/changed definitions. Full old/new inventories are in the report.
- default/hypr/bindings/clipboard.lua: 1 added/changed, 1 removed/changed definitions. Full old/new inventories are in the report.
- default/hypr/bindings/dictation.lua: 1 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/hypr/bindings/input-method.lua: 3 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/hypr/bindings/jis.lua: 1 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/hypr/bindings/media.lua: 5 added/changed, 2 removed/changed definitions. Full old/new inventories are in the report.
- default/hypr/bindings/regions/cn.lua: 5 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/hypr/bindings/regions/global.lua: 14 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/hypr/bindings/tiling.lua: 25 added/changed, 19 removed/changed definitions. Full old/new inventories are in the report.
- default/hypr/bindings/utilities.lua: 19 added/changed, 14 removed/changed definitions. Full old/new inventories are in the report.
- default/hypr/bindings/voxtype.lua: 0 added/changed, 3 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/ar/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/bg/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/bn/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/ca/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/cs/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/da/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/de/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/el/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/en/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/es-MX/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/et/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/fa/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/fi/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/fil/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/fr/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/ga/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/he/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/hi/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/hr/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/hu/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/id/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/is/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/it/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/ja/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/ko/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/lt/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/lv/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/ms/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/nl/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/no/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/pl/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/pt-BR/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/pt/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/ro/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/ru/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/si/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/sk/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/sl/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/sr/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/sv/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/sw/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/ta/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/th/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/tr/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/uk/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/ur/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/uz/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/vi/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/zh-CN/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/i18n/zh-TW/keybindings.json: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- default/omarchy/shortcuts: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/Commons/Border.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/Commons/Color.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/Commons/IpcRegistry.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/Commons/Util.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/Ui/BarWidget.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/Ui/Dropdown.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/Ui/MultiSelect.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/Ui/OverlayWindow.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/Ui/SearchableDropdown.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/Ui/SpeedTestOverlay.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/agents/Main.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/agents/Panel.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/bar/Bar.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/bar/widgets/Indicators.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/bar/widgets/Microphone.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/bar/widgets/Tray.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/bar/widgets/Workspaces.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/emojis/Emojis.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/image-picker/ImagePicker.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/menu/Menu.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/menu/MenuModel.js: 9 added/changed, 2 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/notifications/Service.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/panels/audio/Panel.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/panels/bluetooth/Panel.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/panels/elsewhen/Globe.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/panels/elsewhen/MiniGlobe.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/panels/elsewhen/Model.js: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/panels/elsewhen/Panel.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/panels/monitor/Panel.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/panels/network/Panel.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/panels/tailscale/Panel.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/plugins/services/media/Service.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/services/AppLibrary.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- shell/services/PluginRegistry.qml: 7 added/changed, 2 removed/changed definitions. Full old/new inventories are in the report.
- shell/shell.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- test/shell.d/keybindings-menu-test.sh: 3 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- test/shell.d/shell-shortcuts-test.sh: 4 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.

### Contributor credit

Upstream commits (original authors and links):

- [3e7f598ef588](https://github.com/basecamp/omarchy/commit/3e7f598ef58817adc6432357465d276d99d3dc53) — Mwikala Kangwa: Keep scratchpad separate from Quake console
- [4720209976be](https://github.com/basecamp/omarchy/commit/4720209976bed526b1cda56b2a8e6f4a68fb9af8) — Mwikala Kangwa: Document separate scratchpad workspaces
- [24a70bb1522a](https://github.com/basecamp/omarchy/commit/24a70bb1522ae055b144574032f5f993c995a065) — Mwikala Kangwa: Clarify scratchpad navigation guide
- [0e69ec9b21f0](https://github.com/basecamp/omarchy/commit/0e69ec9b21f0b3db38f7b1440b6aab35a420d979) — J. S. Brown: Gate calculator bindings with preinstalls
- [230fcd3dfdfd](https://github.com/basecamp/omarchy/commit/230fcd3dfdfd1077fa96b10124e73ca5adb0de7a) — David Heinemeier Hansson: Repair the Copy URL shortcut for Brave Origin profiles
- [15530f1ca755](https://github.com/basecamp/omarchy/commit/15530f1ca755352aa014a3e7edc0c9f2d3fd118f) — David Heinemeier Hansson: Merge quattro and carry the console split through the centered panel
- [44f68f4329e7](https://github.com/basecamp/omarchy/commit/44f68f4329e75fa61dfa8cc01e4737c15e48f8c2) — acrogenesis: Require approval for new USB devices by default
- [7309746ac842](https://github.com/basecamp/omarchy/commit/7309746ac842a30774be8da850ce358306bc76df) — acrogenesis: Fix USB approval alerts after policy changes and reconnects
- [4ea410d6a1af](https://github.com/basecamp/omarchy/commit/4ea410d6a1afe9b4d8a964be23d2fd9f578065ec) — acrogenesis: Retry USB approval notifications after delivery failure
- [666800eb0c06](https://github.com/basecamp/omarchy/commit/666800eb0c06e11de5bf7bd04282e4b112eef5de) — acrogenesis: Persist USB boot policy in Limine snapshot manifests
- [79db1a182696](https://github.com/basecamp/omarchy/commit/79db1a182696ad696af8f09ee9b8b9efa36beab5) — acrogenesis: Allow USB authorization setup with an empty device inventory
- [9e20c2a185fd](https://github.com/basecamp/omarchy/commit/9e20c2a185fdb2e5abb88e507ce443314e2041c8) — acrogenesis: Retry USB approval delivery when notifications become available
- [54bacefbf4be](https://github.com/basecamp/omarchy/commit/54bacefbf4be83b16f1d42b29b89386991dc6aeb) — acrogenesis: Explain USB availability in older recovery snapshots
- [d5fd7d09c888](https://github.com/basecamp/omarchy/commit/d5fd7d09c88837f7406a224dbfedf10b60f8fd0e) — Taksh: Let cups-browsed removal proceed when CUPS isn’t running
- [f8bb01629cbf](https://github.com/basecamp/omarchy/commit/f8bb01629cbf3240ec47fb18a6b27decb257f0bb) — Taksh: fix: force English lpstat messages in cups-browsed migration
- [67d173c9f942](https://github.com/basecamp/omarchy/commit/67d173c9f942649f3d030b9b0f7505d959327c50) — acrogenesis: Defer USB enrollment until owner provisioning completes
- [58a9c95bf6f3](https://github.com/basecamp/omarchy/commit/58a9c95bf6f3f0eab49b2f75ce2a39c9f867cf74) — acrogenesis: Verify USB approval before reporting success
- [afad8530622c](https://github.com/basecamp/omarchy/commit/afad8530622c871b64f7b775a96cbe50e26c1218) — acrogenesis: Disable restored USB policy until factory owner enrollment
- [90d604f41d6a](https://github.com/basecamp/omarchy/commit/90d604f41d6ae52c6e53ca26ab3de311c7580420) — acrogenesis: Expire USB approval deduplication across daemon and watcher restarts
- [db6ab5a8bf92](https://github.com/basecamp/omarchy/commit/db6ab5a8bf928f78bcabe04a19030d7df579159e) — acrogenesis: Resume USB approval verification after transient failures
- [de72b64872ce](https://github.com/basecamp/omarchy/commit/de72b64872cec8987a1c5db27e9727f5dae80d50) — acrogenesis: Re-sign historical UKIs before changing USB boot policy
- [e12c8ed45214](https://github.com/basecamp/omarchy/commit/e12c8ed4521403a691fb6992e1952f679ff977d7) — acrogenesis: Restore signed boot files when USB boot policy changes fail
- [27bbbb2fe991](https://github.com/basecamp/omarchy/commit/27bbbb2fe991e0e8a328557a47110a06acba9d08) — acrogenesis: Merge quattro into USB authorization branch
- [7d4773311e77](https://github.com/basecamp/omarchy/commit/7d4773311e77d3543395223254da9a5a2565df33) — Afonso Oliveira: Pin factory-reset elevation to the packaged command
- [4dd5414bfcd6](https://github.com/basecamp/omarchy/commit/4dd5414bfcd60994b492c1474fe99bbef0e8a5d5) — Afonso Oliveira: Test factory-reset elevation paths and arguments
- [45a64331394f](https://github.com/basecamp/omarchy/commit/45a64331394f62b0b853bf5a14805f94e66bdc7c) — Afonso Oliveira: Refuse factory reset handoff to a different installed version
- [99e3c8ca2f17](https://github.com/basecamp/omarchy/commit/99e3c8ca2f17a89b1e34090d4dee9c59d61a00a4) — Afonso Oliveira: Test factory reset version mismatches and packaged invocation
- [4d2ea3d06f23](https://github.com/basecamp/omarchy/commit/4d2ea3d06f23d1be652aed560f028f72e22611f6) — Taksh Kothari: fix LC_MESSAGES comment; retry when CUPS-down still has discovery queues
- [60d6b255da42](https://github.com/basecamp/omarchy/commit/60d6b255da422592c63234903fc908104247c2e6) — acrogenesis: Require approval for new Thunderbolt accessories
- [4c42601a9209](https://github.com/basecamp/omarchy/commit/4c42601a920945e9fe18537ce6d628d6262ddbcd) — Kros Dai: 🐛 fix(reset): keep other systems&#x27; boot entries
- [7ab7e5a35d55](https://github.com/basecamp/omarchy/commit/7ab7e5a35d554712475d622420a2ef6b6a08fa1d) — Kros Dai: ✅ test(reset): cover limine entries on a shared esp
- [b83fd9225d5a](https://github.com/basecamp/omarchy/commit/b83fd9225d5ac28255d5b461fc5c0e7f256df1bc) — Kros Dai: 🐛 fix(provision): keep other systems&#x27; boot entries at first boot
- [ef313a256828](https://github.com/basecamp/omarchy/commit/ef313a25682833d5c2f0aa4a0686710f1297b50b) — Kros Dai: ✅ test(provision): cover first-boot boot entries on a shared esp
- [c3cdcb1e826a](https://github.com/basecamp/omarchy/commit/c3cdcb1e826a5655f87eeb787a5b28ad6e5c892b) — acrogenesis: Keep USB approvals portable and preserve approval prompts
- [3e23bef22145](https://github.com/basecamp/omarchy/commit/3e23bef22145eef89524ad8e672a17043bdcd372) — Taksh: fix: inspect saved CUPS queues with privilege before removal
- [0ed11daeb4e2](https://github.com/basecamp/omarchy/commit/0ed11daeb4e2d5fe5c0c13f97e28923c91318ef7) — Taksh: test: cover empty CUPS queues with inherited locales
- [232feb2bd2f5](https://github.com/basecamp/omarchy/commit/232feb2bd2f560cc8c7081a832eb2f4e7ad9fa06) — Omarchybot: Merge quattro, keeping the Copy URL migration test
- [4c4f3465b1e4](https://github.com/basecamp/omarchy/commit/4c4f3465b1e44d07d3bc34794bde339ec2cab1e4) — Omarchybot: Rerun the Copy URL repair on Brave Origin&#x27;s roots alone
- [1f141142e1ab](https://github.com/basecamp/omarchy/commit/1f141142e1ab2a4b52e24a60fe5bdd9e00115e6a) — manuaudio: Theme existing T3 Code installs without opening T3 Code
- [75743c8da4de](https://github.com/basecamp/omarchy/commit/75743c8da4de9edbf5948bd0613bff6fb26be463) — Kros Dai: 🐛 fix(reset): restore boot files when staging fails
- [b882c5b6801f](https://github.com/basecamp/omarchy/commit/b882c5b6801fa15f604eb53b90e6cbb2300fec5d) — Kros Dai: 🐛 fix(provision): retry a rebuild that left no kernels
- [2298b640aea2](https://github.com/basecamp/omarchy/commit/2298b640aea26971f581bb504271976cb21a7cc2) — Kros Dai: 🐛 fix(reset): keep boot recovery armed until root switch
- [375e7546e795](https://github.com/basecamp/omarchy/commit/375e7546e79553bc605a02dda8ddfe2e84ac02bf) — Kros Dai: ✅ test(reset): fail the commit order check when reversed
- [087e91cf4930](https://github.com/basecamp/omarchy/commit/087e91cf49304d7da1acf93a23450f85d57db085) — Kros Dai: 🐛 fix(reset): keep cleanup and staged reset from aborting
- [106b068ce612](https://github.com/basecamp/omarchy/commit/106b068ce612ff59955865ff374b0e204540a128) — Kros Dai: 🐛 fix(reset): undo a root switch that fails halfway
- [79fcff50b747](https://github.com/basecamp/omarchy/commit/79fcff50b747fc7a7254485815c226d875e14a01) — manuaudio: Test T3 migration with real theme helpers
- [0a55a3c55449](https://github.com/basecamp/omarchy/commit/0a55a3c5544931bd314342e2a1f00bada577c574) — David Heinemeier Hansson: Keep overlays sharp without parked surfaces (#14458)
- [060c57b4aa41](https://github.com/basecamp/omarchy/commit/060c57b4aa416022343893c1a2e4eadae255257e) — Rob Zolkos: Enable overlay scrollbars in Chromium (#14456)
- [a137760c892a](https://github.com/basecamp/omarchy/commit/a137760c892a34c5f223aa01dbb2b4d8fc0d3f01) — David Heinemeier Hansson: Reuse SSH connections for Herdr theme sync (#14460)
- [902fd8aebd98](https://github.com/basecamp/omarchy/commit/902fd8aebd98b6eedaa58276886a2f9f2876755f) — z8: Play matching background intros at boot and on theme switches (#9639)
- [27935481a4d1](https://github.com/basecamp/omarchy/commit/27935481a4d1c8eade46188d9beda445340effe5) — Kros Dai: 🐛 fix(reset): keep factory boot files after a late signal
- [44a7417b5b62](https://github.com/basecamp/omarchy/commit/44a7417b5b62b25993018302d80164f5edaf43ad) — Kros Dai: 🐛 fix(reset): drop rebuilt boot files a restore replaces
- [b83d3df08405](https://github.com/basecamp/omarchy/commit/b83d3df0840504299d3099ebf391eb8110527edd) — David Heinemeier Hansson: Qualify shell palette references for Qt 6.12 (#14553)
- [34016cfb2713](https://github.com/basecamp/omarchy/commit/34016cfb27137510278dde88a075d832b1a23e76) — David Heinemeier Hansson: Prioritize the Omarchy package repository
- [717a0e9c5045](https://github.com/basecamp/omarchy/commit/717a0e9c50457f8d5b6a24da539980a0427bb538) — David Heinemeier Hansson: Keep OPR priority migration independent of Quickshell
- [1554a522ccd6](https://github.com/basecamp/omarchy/commit/1554a522ccd641a603d94aae28c495ce30afa428) — David Heinemeier Hansson: Update packages after prioritizing OPR
- [a54bf5fd9572](https://github.com/basecamp/omarchy/commit/a54bf5fd9572996d65bc446ce115509254b05e11) — manuaudio: [verified] Repair background links after WebP conversion
- [b6844dcc331a](https://github.com/basecamp/omarchy/commit/b6844dcc331aa4192fe5ea90e06f4cd3b45780a6) — manuaudio: Fix WebP background migration boundaries
- [c24889096e12](https://github.com/basecamp/omarchy/commit/c24889096e12fbb053df1308877adefc3da1caac) — David Heinemeier Hansson: Add selectable Voxtype and Superwhisper dictation (#14552)
- [5ad44d62f632](https://github.com/basecamp/omarchy/commit/5ad44d62f6323e7a293eca4bdbc7e07693446d76) — David Heinemeier Hansson: Alphabetical order
- [02d28d273a1b](https://github.com/basecamp/omarchy/commit/02d28d273a1b0f45d9beb19243b2ee6caf5e7a7d) — David Heinemeier Hansson: Fix Superwhisper setup with existing Right Alt shortcut
- [50d687a1f270](https://github.com/basecamp/omarchy/commit/50d687a1f27063513cf42e6f33c3a4fcb17c24ed) — David Heinemeier Hansson: Ship Superwhisper cloud dictation by default (#14625)
- [057681b33c05](https://github.com/basecamp/omarchy/commit/057681b33c05ae85f666035503cec715aed8af7d) — Emir Beganovic: Unpack the bundled Node tarball for the machine&#x27;s architecture
- [15b3529ef29b](https://github.com/basecamp/omarchy/commit/15b3529ef29ba18aa29f5445b310e3dfd763825a) — Emir Beganovic: Test that each architecture unpacks its own Node tarball
- [c352b62d6745](https://github.com/basecamp/omarchy/commit/c352b62d67456f56ca898d0e23effc1b20c25ca6) — Emir Beganović: Merge pull request #14637 from omacom/install/node-tarball-by-architecture
- [be052339d882](https://github.com/basecamp/omarchy/commit/be052339d88226d6a2e8f9212766230d1220e19f) — Ayaan Hafeez: Fix lopsided cursor highlight on network panel header actions (#8787)
- [7f95505dec2d](https://github.com/basecamp/omarchy/commit/7f95505dec2ddc10ce00c5dc01e39fc457d8ad34) — David Heinemeier Hansson: Slow down the reveal effect a little on background changes
- [d38b70c3c2d7](https://github.com/basecamp/omarchy/commit/d38b70c3c2d7c10a52f4234dbeb6a04be8f900c7) — David Heinemeier Hansson: Add Starship as a default theme (#14705)
- [fcf9eeb5c454](https://github.com/basecamp/omarchy/commit/fcf9eeb5c454739f3f23cdfd7d57d77b12961025) — David Heinemeier Hansson: Show the image picker instantly, with no backdrop (#14709)
- [988f44ea1a16](https://github.com/basecamp/omarchy/commit/988f44ea1a16250785eee1c73cbaf558080589db) — David Heinemeier Hansson: Delete extra themes from the theme picker (#14713)
- [54fc12db76fb](https://github.com/basecamp/omarchy/commit/54fc12db76fbb6ed06575ff57839e73c7dbbf817) — Neil Chudleigh: Stop push-to-talk even when other keys are pressed during the hold (#14645)
- [9d48fc402edf](https://github.com/basecamp/omarchy/commit/9d48fc402edf51ae089a7c8c1f7b1a8611744bd8) — David Heinemeier Hansson: Install gliff by default and show when a remote session is active (#14712)
- [5cb31317b488](https://github.com/basecamp/omarchy/commit/5cb31317b488dce2734c867fd9dc21f9fb7a7e9a) — Erik Melton: Merge pull request #11874 from acrogenesis/feature/usb-device-authorization
- [2519fd9a97b7](https://github.com/basecamp/omarchy/commit/2519fd9a97b78c7906330dbb8abdea49dd039983) — Erik Melton: Merge pull request #13047 from AFOliveira/fix/factory-reset-packaged-path-20260923
- [f03bf06742a2](https://github.com/basecamp/omarchy/commit/f03bf06742a2ed4535d326e3220c685bca5aa0ed) — Emir Beganovic: Stop the boot from waiting on a black screen for the console to answer
- [295a926ffdd8](https://github.com/basecamp/omarchy/commit/295a926ffdd8115edf1a3ecd710e43856fae5dbf) — Emir Beganovic: Test the boot image migration as omarchy-migrate runs it, and a failed rebuild
- [3824577c123b](https://github.com/basecamp/omarchy/commit/3824577c123bcaa0badd821338127c52a32ac620) — Emir Beganovic: Mark the boot image migration done only when a boot entry has the parameter
- [452835da8b5e](https://github.com/basecamp/omarchy/commit/452835da8b5e9d7de621191c78f1d9b045c30eae) — Emir Beganovic: Read the boot loader&#x27;s config only where the migration needs it
- [187a145ad555](https://github.com/basecamp/omarchy/commit/187a145ad5550177ba7442d4c2b24f79c6dc14fb) — Emir Beganović: Merge pull request #14603 from manuaudio/fix/repair-webp-background-links
- [61263219b552](https://github.com/basecamp/omarchy/commit/61263219b55250b79a7332d4d8ab3904b8cdecbb) — Emir Beganović: Merge pull request #14771 from omacom/boot/console-no-ansi-query
- [e1b0e5e9bb72](https://github.com/basecamp/omarchy/commit/e1b0e5e9bb72b15dc494458925655bf32656382b) — Omarchybot: Converge omarchy-mac and omarchy-mx-mac into upstream Omarchy (#14431)
- [55fc353e47b8](https://github.com/basecamp/omarchy/commit/55fc353e47b8c8dc7f83ef8bdcc82039df41ae8c) — Emir Beganovic: Enable first-run units one at a time, and test that units are shipped
- [5489418c9de9](https://github.com/basecamp/omarchy/commit/5489418c9de9bd82d6ec403087905bc2e68e6cdd) — Emir Beganovic: Require the unit copy to come before the enable, and compare first-run to a clean run
- [7cc6a55f24fa](https://github.com/basecamp/omarchy/commit/7cc6a55f24fab194fdaacddc801a28acb0fe4810) — Emir Beganović: Merge pull request #14796 from omacom/fix/user-units-not-shipped
- [dd05114e95de](https://github.com/basecamp/omarchy/commit/dd05114e95de5679c0eb7d0b5a0a7da9445618cb) — Emir Beganovic: Find the caller of the Bash startup check the way /proc numbers it
- [0801356155c0](https://github.com/basecamp/omarchy/commit/0801356155c0ea58583f9297da1cbe3dda51a52a) — Emir Beganovic: Test the startup check from a subshell, with a decoy -p, and rejecting in a PID namespace
- [a15636b59eb4](https://github.com/basecamp/omarchy/commit/a15636b59eb4b25355383231c24e1993e193d821) — Emir Beganović: Merge pull request #14799 from omacom/fix/bash-startup-check-in-chroot
- [51717f10bad8](https://github.com/basecamp/omarchy/commit/51717f10bad8b703ba75af3bade2dd909f3ccc71) — outfoxxed: Patch all QtQuick imports to 6.11 to work around plugin Color bug
- [077ac1da939d](https://github.com/basecamp/omarchy/commit/077ac1da939de00d061c1035e1a1d00587a119b8) — outfoxxed: Merge pull request #14845 from omacom/fix-qt612-color
- [242f2412bb14](https://github.com/basecamp/omarchy/commit/242f2412bb14bede02ad0ebb1bab9328160fa0fc) — Scott Jones: Confirm a resumed drive password change&#x27;s new slot before removing a key
- [77bfaca408d2](https://github.com/basecamp/omarchy/commit/77bfaca408d2993018d928e72cf84561480e5188) — David Heinemeier Hansson: Place Elsewhen after the clock by default (#14870)
- [6fee7105af1c](https://github.com/basecamp/omarchy/commit/6fee7105af1cea7bea6600d941a39ec5b0424753) — Marcelo Alcantara: Re-check Bolt less often while there is no Thunderbolt controller (#14931)
- [f2a39c4dca05](https://github.com/basecamp/omarchy/commit/f2a39c4dca051d6fc2dd06bad7d38bb4bcc4ea14) — David Heinemeier Hansson: Drop the Azerbaijani keyboard choice, which installed French AZERTY (#14877)
- [f5170dd07066](https://github.com/basecamp/omarchy/commit/f5170dd07066a9703ab57f059d14a9cc9218fad8) — Spencer Bull: Recover the startup cursor across Hyprland reloads
- [0b9dace01837](https://github.com/basecamp/omarchy/commit/0b9dace01837edd87eb65f20789063abcd5cf491) — David Heinemeier Hansson: Unify input methods with installer keyboard selection (#14433)
- [1b5222be74a9](https://github.com/basecamp/omarchy/commit/1b5222be74a900ab23fe3b3203864a06ffcd855c) — David Heinemeier Hansson: Return Caps Lock to normal and make Shift + Caps Lock the compose key (#14939)
- [04b374a989c4](https://github.com/basecamp/omarchy/commit/04b374a989c49bdeda72542f194106ea0c3da3ff) — David Heinemeier Hansson: Add Starship theme preview (#14942)
- [315544b5f530](https://github.com/basecamp/omarchy/commit/315544b5f530fdb86d26795ace2071d48d6f0265) — Omarchybot: Merge quattro into fix/factory-reset-shared-esp
- [0bcb6a2559f8](https://github.com/basecamp/omarchy/commit/0bcb6a2559f85851fc46b7196ce0c5299af47b54) — Spencer Bull: Keep the default cursor alias on ordinary boots
- [98301428347d](https://github.com/basecamp/omarchy/commit/98301428347de3a189074bcc0bcfe50c020329f0) — Spencer Bull: Merge pull request #14935 from omacom/startup-cursor-recovery
- The complete commit/author list is in `data/upstream/credits.json` and the report.

Local port contributors: carlos.
Original licences and notices are retained. Credit is recorded without attribution trailers.

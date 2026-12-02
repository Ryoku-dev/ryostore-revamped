## Upstream update: python

- [ilyamiro/serpantinum](https://github.com/ilyamiro/serpantinum): [361968924cd7 → 492ed93fbf57](https://github.com/ilyamiro/serpantinum/compare/361968924cd7c954affbd00e6dc30340c6c4cb80...492ed93fbf57f8d4d0cf8a30ff07c51e97010511)

Upstream is merged per file after the item's import transforms. A conflicting file keeps its previous local content and is listed below; the pin advances regardless. `build.py --check` fails until every conflict is resolved. No automatic merge or installation is enabled.

### Conflicts to resolve

Resolve each file by hand, then run `tools/upstream.py resolve python <file>`.

- [ ] licenses/qylock/LICENSE (licenses/qylock/LICENSE): upstream licence/notice changed; review and preserve credit
- [ ] qml/assets/languages/ar.json (src/assets/languages/ar.json): overlapping upstream and local edits
- [ ] qml/assets/languages/az.json (src/assets/languages/az.json): overlapping upstream and local edits
- [ ] qml/assets/languages/bg.json (src/assets/languages/bg.json): overlapping upstream and local edits
- [ ] qml/assets/languages/de.json (src/assets/languages/de.json): overlapping upstream and local edits
- [ ] qml/assets/languages/en.json (src/assets/languages/en.json): overlapping upstream and local edits
- [ ] qml/assets/languages/es.json (src/assets/languages/es.json): overlapping upstream and local edits
- [ ] qml/assets/languages/fa.json (src/assets/languages/fa.json): overlapping upstream and local edits
- [ ] qml/assets/languages/fr.json (src/assets/languages/fr.json): overlapping upstream and local edits
- [ ] qml/assets/languages/hi.json (src/assets/languages/hi.json): overlapping upstream and local edits
- [ ] qml/assets/languages/hy.json (src/assets/languages/hy.json): overlapping upstream and local edits
- [ ] qml/assets/languages/id.json (src/assets/languages/id.json): overlapping upstream and local edits
- [ ] qml/assets/languages/it.json (src/assets/languages/it.json): overlapping upstream and local edits
- [ ] qml/assets/languages/ja.json (src/assets/languages/ja.json): overlapping upstream and local edits
- [ ] qml/assets/languages/ko.json (src/assets/languages/ko.json): overlapping upstream and local edits
- [ ] qml/assets/languages/nl.json (src/assets/languages/nl.json): overlapping upstream and local edits
- [ ] qml/assets/languages/pl.json (src/assets/languages/pl.json): overlapping upstream and local edits
- [ ] qml/assets/languages/pt.json (src/assets/languages/pt.json): overlapping upstream and local edits
- [ ] qml/assets/languages/ru.json (src/assets/languages/ru.json): overlapping upstream and local edits
- [ ] qml/assets/languages/tr.json (src/assets/languages/tr.json): overlapping upstream and local edits
- [ ] qml/assets/languages/ua.json (src/assets/languages/ua.json): overlapping upstream and local edits
- [ ] qml/assets/languages/vi.json (src/assets/languages/vi.json): overlapping upstream and local edits
- [ ] qml/assets/languages/zh.json (src/assets/languages/zh.json): overlapping upstream and local edits
- [ ] qml/assets/languages/zh_tw.json (src/assets/languages/zh_tw.json): overlapping upstream and local edits
- [ ] qml/assets/shaders/effects/liquid_glass.frag.qsb (src/assets/shaders/effects/liquid_glass.frag.qsb): binary changes require review
- [ ] qml/bar/Bar.qml (src/quickshell/bar/Bar.qml): 1 global shortcut/IPC definition(s) need a ported or excluded decision in data/keybindings.json
- [ ] qml/bar/BarModuleRegistry.qml (src/quickshell/bar/BarModuleRegistry.qml): overlapping upstream and local edits
- [ ] qml/bar/SideBar.qml (src/quickshell/bar/SideBar.qml): add/delete conflicts with local contribution
- [ ] qml/bar/TopBar.qml (src/quickshell/bar/TopBar.qml): add/delete conflicts with local contribution
- [ ] qml/bar/faces/bat/BatFace.qml (src/quickshell/bar/faces/bat/BatFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/bt/BtFace.qml (src/quickshell/bar/faces/bt/BtFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/focus/FocusFace.qml (src/quickshell/bar/faces/focus/FocusFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/info/InfoFace.qml (src/quickshell/bar/faces/info/InfoFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/kb/KbFace.qml (src/quickshell/bar/faces/kb/KbFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/left/LeftFace.qml (src/quickshell/bar/faces/left/LeftFace.qml): add/delete conflicts with local contribution
- [ ] qml/bar/faces/media/MediaFace.qml (src/quickshell/bar/faces/media/MediaFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/timedate/BadgeFace.qml (src/quickshell/bar/faces/timedate/BadgeFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/timedate/TimeDateFace.qml (src/quickshell/bar/faces/timedate/TimeDateFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/tray/TrayFace.qml (src/quickshell/bar/faces/tray/TrayFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/vis/VisFace.qml (src/quickshell/bar/faces/vis/VisFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/vol/VolFace.qml (src/quickshell/bar/faces/vol/VolFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/weather/WeatherFace.qml (src/quickshell/bar/faces/weather/WeatherFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/wifi/WifiFace.qml (src/quickshell/bar/faces/wifi/WifiFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/workspaces/NumbersFace.qml (src/quickshell/bar/faces/workspaces/NumbersFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/workspaces/PacmanFace.qml (src/quickshell/bar/faces/workspaces/PacmanFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/workspaces/PillsFace.qml (src/quickshell/bar/faces/workspaces/PillsFace.qml): overlapping upstream and local edits
- [ ] qml/bar/faces/workspaces/WorkspacesFace.qml (src/quickshell/bar/faces/workspaces/WorkspacesFace.qml): overlapping upstream and local edits
- [ ] qml/calendar/CalendarPopup.qml (src/quickshell/calendar/CalendarPopup.qml): overlapping upstream and local edits
- [ ] qml/dock/PythonDock.qml (src/quickshell/dock/Dock.qml): overlapping upstream and local edits
- [ ] qml/guide/AboutTab.qml (src/quickshell/guide/AboutTab.qml): overlapping upstream and local edits
- [ ] qml/guide/DockTab.qml (src/quickshell/guide/DockTab.qml): overlapping upstream and local edits
- [ ] qml/guide/GuidePopup.qml (src/quickshell/guide/GuidePopup.qml): overlapping upstream and local edits
- [ ] qml/guide/GuideSearchResults.qml (src/quickshell/guide/GuideSearchResults.qml): overlapping upstream and local edits
- [ ] qml/guide/GuideSidebar.qml (src/quickshell/guide/GuideSidebar.qml): overlapping upstream and local edits
- [ ] qml/guide/LauncherTab.qml (src/quickshell/guide/LauncherTab.qml): overlapping upstream and local edits
- [ ] qml/guide/OnScreenDisplayTab.qml (src/quickshell/guide/OnScreenDisplayTab.qml): overlapping upstream and local edits
- [ ] qml/guide/bar/BarModulesTab.qml (src/quickshell/guide/bar/BarModulesTab.qml): overlapping upstream and local edits
- [ ] qml/guide/bar/modules/BarBatteryCard.qml (src/quickshell/guide/bar/modules/BarBatteryCard.qml): removed or moved upstream but still listed in the Ryoku adapter qml/guide/bar/modules/qmldir; update both by hand
- [ ] qml/guide/bar/modules/BarBluetoothCard.qml (src/quickshell/guide/bar/modules/BarBluetoothCard.qml): removed or moved upstream but still listed in the Ryoku adapter qml/guide/bar/modules/qmldir; update both by hand
- [ ] qml/guide/bar/modules/BarKeyboardCard.qml (src/quickshell/guide/bar/modules/BarKeyboardCard.qml): removed or moved upstream but still listed in the Ryoku adapter qml/guide/bar/modules/qmldir; update both by hand
- All 154 conflicts are retained in `data/upstream/report.json`.

### Warnings

- Upstream changed the source of Ryoku adapter qml/panels/Host.qml: src/quickshell/Main.qml (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/bar/faces/christmas/qmldir: src/quickshell/bar/faces/christmas/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/bar/faces/media/qmldir: src/quickshell/bar/faces/media/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/bar/faces/sysmon/qmldir: src/quickshell/bar/faces/sysmon/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/bar/faces/tray/qmldir: src/quickshell/bar/faces/tray/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/bar/faces/workspaces/qmldir: src/quickshell/bar/faces/workspaces/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/bar/qmldir: src/quickshell/bar/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/calendar/qmldir: src/quickshell/calendar/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/guide/bar/modules/qmldir: src/quickshell/guide/bar/modules/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/guide/general/qmldir: src/quickshell/guide/general/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/guide/notifications/qmldir: src/quickshell/guide/notifications/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/launcher/qmldir: src/quickshell/launcher/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/media/qmldir: src/quickshell/media/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/network/qmldir: src/quickshell/network/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/qmldir: src/quickshell/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/quickactions/actions/qmldir: src/quickshell/quickactions/actions/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/quickactions/qmldir: src/quickshell/quickactions/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/reusables/canvas/qmldir: src/quickshell/reusables/canvas/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/reusables/qmldir: src/quickshell/reusables/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/singletons/audio/Cava.qml: src/quickshell/singletons/audio/Cava.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/audio/Spectrum.qml: src/quickshell/singletons/audio/Spectrum.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/environment/Gamma.qml: src/quickshell/singletons/environment/Gamma.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/environment/Location.qml: src/quickshell/singletons/environment/Location.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/environment/Weather.qml: src/quickshell/singletons/environment/Weather.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/info/SysData.qml: src/quickshell/singletons/info/SysData.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/system/Brightness.qml: src/quickshell/singletons/system/Brightness.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/system/Caching.qml: src/quickshell/singletons/system/Caching.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/system/Compositor.qml: src/quickshell/singletons/system/Compositor.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/system/Config.qml: src/quickshell/singletons/system/Config.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/system/Connectivity.qml: src/quickshell/singletons/system/Connectivity.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/system/Updater.qml: src/quickshell/singletons/system/Updater.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/singletons/theme/ThemeBackend.qml: src/quickshell/singletons/theme/ThemeBackend.qml (Ryoku seam: keeps upstream&#x27;s members over Ryoku&#x27;s services.)
- Upstream changed the source of Ryoku adapter qml/syspanel/qmldir: src/quickshell/syspanel/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/volume/qmldir: src/quickshell/volume/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/battery/qmldir: src/quickshell/widgets/faces/battery/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/christmas/qmldir: src/quickshell/widgets/faces/christmas/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/clock/qmldir: src/quickshell/widgets/faces/clock/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/github/qmldir: src/quickshell/widgets/faces/github/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/image/qmldir: src/quickshell/widgets/faces/image/qmldir (Ryoku adapter (protected in schema 1).)
- Upstream changed the source of Ryoku adapter qml/widgets/faces/music/qmldir: src/quickshell/widgets/faces/music/qmldir (Ryoku adapter (protected in schema 1).)
- All 56 warnings are retained in `data/upstream/report.json`.

### Adopted upstream files

- qml/assets/languages/hr.json
- qml/assets/languages/sr.json
- qml/assets/logo-pixel.png
- qml/assets/pushy-christmas.gif
- qml/assets/pushy2-christmas.gif
- qml/assets/shaders/effects/candy_frame.frag
- qml/assets/shaders/effects/candy_frame.frag.qsb
- qml/assets/shaders/effects/candy_ring.frag
- qml/assets/shaders/effects/candy_ring.frag.qsb
- qml/assets/shaders/effects/festive_bulbs.frag
- qml/assets/shaders/effects/festive_bulbs.frag.qsb
- qml/assets/shaders/effects/festive_glow.frag
- qml/assets/shaders/effects/festive_glow.frag.qsb
- qml/assets/shaders/effects/festive_snow.frag
- qml/assets/shaders/effects/festive_snow.frag.qsb
- qml/assets/shaders/effects/festive_snowfall.frag
- qml/assets/shaders/effects/festive_snowfall.frag.qsb
- qml/assets/shaders/effects/festive_star.frag
- qml/assets/shaders/effects/festive_star.frag.qsb
- qml/assets/shaders/effects/soft_edge_mask.frag
- qml/assets/shaders/effects/soft_edge_mask.frag.qsb
- qml/assets/shaders/gauges/christmas_bauble.frag
- qml/assets/shaders/gauges/christmas_bauble.frag.qsb
- qml/assets/shaders/ui/checkbox.frag
- qml/assets/shaders/ui/checkbox.frag.qsb
- qml/assets/shaders/ui/icon_recolor.frag
- qml/assets/shaders/ui/icon_recolor.frag.qsb
- qml/assets/shaders/ui/rounded_image.frag
- qml/assets/shaders/ui/rounded_image.frag.qsb
- qml/assets/shaders/ui/surface_field.frag
- qml/assets/shaders/ui/surface_field.frag.qsb
- qml/assets/shaders/ui/surface_field_tex.frag
- qml/assets/shaders/ui/surface_field_tex.frag.qsb
- qml/assets/shaders/widgets/candy_stripes.frag
- qml/assets/shaders/widgets/candy_stripes.frag.qsb
- qml/assets/shaders/widgets/snake.frag
- qml/assets/shaders/widgets/snake.frag.qsb
- qml/assets/shaders/widgets/workspace_morph.frag
- qml/assets/shaders/widgets/workspace_morph.frag.qsb
- qml/assets/sounds/notifications/Sleigh.mp3
- All 226 adopted files are retained in `data/upstream/report.json`.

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
| .gitignore | outside port | shared | outside port |
| CHANGELOG.md | outside port | shared | outside port |
| README.md | outside port | shared | outside port |
| bin/serpantinum | outside port | shared | outside port |
| bin/serpantinumd | outside port | shared | outside port |
| compositors/hyprland/config/autostart.lua | outside port | shared | outside port |
| compositors/hyprland/config/env.lua | outside port | shared | outside port |
| compositors/hyprland/config/keybinds.lua | outside port | shared | outside port |
| compositors/mango/config/autostart.conf | outside port | shared | outside port |
| compositors/mango/config/keybinds.conf | outside port | shared | outside port |
| compositors/niri/config/autostart.kdl | outside port | shared | outside port |
| compositors/niri/config/env.kdl | outside port | shared | outside port |
| compositors/niri/config/keybinds.kdl | outside port | shared | outside port |
| compositors/niri/config/layout.kdl | outside port | shared | outside port |
| compositors/sway/configDir/autostart | outside port | shared | outside port |
| compositors/sway/configDir/keybinds | outside port | shared | outside port |
| compositors/umbriel/config.toml | outside port | shared | outside port |
| compositors/umbriel/config/autostart.toml | outside port | shared | outside port |
| compositors/umbriel/config/input.toml | outside port | shared | outside port |
| compositors/umbriel/config/keybinds.toml | outside port | shared | outside port |
| compositors/umbriel/config/layout.toml | outside port | shared | outside port |
| config/cava/config_base | outside port | shared | outside port |
| config/fastfetch/config.jsonc | outside port | shared | outside port |
| config/kitty/kitty.conf | outside port | shared | outside port |
| config/sddm/themes/material-you/Main.qml | outside port | shared | outside port |
| config/sddm/themes/material-you/bg.jpg | outside port | shared | outside port |
| config/sddm/themes/material-you/bg.png | outside port | shared | outside port |
| config/sddm/themes/material-you/bg_dark.jpg | outside port | shared | outside port |
| config/sddm/themes/material-you/font/GoogleSansFlex.ttf | outside port | shared | outside port |
| config/sddm/themes/material-you/shaders/fluid_wave.frag.qsb | outside port | shared | outside port |
| config/sddm/themes/material-you/shaders/wallpaper_transition.frag.qsb | outside port | shared | outside port |
| config/sddm/themes/material-you/theme.conf | outside port | shared | outside port |
| config/serpantinum/settings.json | outside port | settings | outside port |
| docs/Overview.md | outside port | shared | outside port |
| docs/assets/previews/preview_3.png | outside port | shared | outside port |
| docs/cli/client.md | outside port | shared | outside port |
| docs/cli/daemon.md | outside port | shared | outside port |
| docs/components/serpantinum-audio.md | outside port | shared | outside port |
| docs/components/serpantinum-core.md | outside port | shared | outside port |
| docs/components/serpantinum-gamma.md | outside port | shared | outside port |
| docs/configure/AppTheming.md | outside port | shared | outside port |
| docs/configure/Configure.md | outside port | shared | outside port |
| docs/configure/compositors/hyprland.md | outside port | shared | outside port |
| docs/configure/compositors/mango.md | outside port | shared | outside port |
| docs/configure/compositors/niri.md | outside port | shared | outside port |

All 1080 file changes are retained in `data/upstream/report.json`.

### Changed shortcut definitions

- compositors/hyprland/config/keybinds.lua: 50 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- compositors/mango/config/keybinds.conf: 65 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- compositors/niri/config/keybinds.kdl: 67 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- compositors/sway/configDir/keybinds: 66 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/Main.qml: 0 added/changed, 2 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/ShellOverlayWindow.qml: 2 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/bar/Bar.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/bar/SideBar.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/bar/TopBar.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/bar/faces/bt/BtFace.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/bar/faces/media/MediaFace.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/bar/faces/timedate/BadgeFace.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/bar/faces/wifi/WifiFace.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/bar/faces/workspaces/NumbersFace.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/bar/faces/workspaces/PillsFace.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/bar/faces/workspaces/WorkspacesFace.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/calendar/CalendarPopup.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/guide/DockTab.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/guide/GuidePopup.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/guide/bar/general/BarGeneralState.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/guide/bar/modules/BarModulesSettings.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/guide/general/LocationInfo.qml: 0 added/changed, 2 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/guide/notifications/NotificationsSoundSection.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/guide/notifications/NotificationsTab.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/guide/wellbeing/WellbeingState.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/media/MusicEqView.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/media/MusicEqualizerState.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/media/MusicPlayerState.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/media/MusicPopup.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/network/NetworkCardLayer.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/network/NetworkControls.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/network/NetworkCoreLayer.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/network/NetworkPopup.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/notifications/Notification.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/notifications/NotificationManager.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/notifications/NotificationPopups.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/notifications/types/Screenshot.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/notifications/types/Update.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/popouts/SideMusicPopout.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/popouts/TrayBase.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/quickactions/Floating.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/quickactions/actions/Calculator.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/quickactions/actions/Dock.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/quickactions/actions/DrawAction.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/quickactions/actions/Notes.qml: 0 added/changed, 2 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/quickactions/actions/Timer.qml: 0 added/changed, 2 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/reusables/behavior/ScreenPositionSelector.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/reusables/display/GlassFill.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/reusables/display/NotificationBox.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/reusables/display/focustimer/FocusPomodoroPanel.qml: 2 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/reusables/display/focustimer/FocusStopwatchPanel.qml: 2 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/reusables/display/focustimer/FocusTimerPanel.qml: 2 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/reusables/guide/SettingsRow.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/reusables/inputs/Dropdown.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/reusables/inputs/FilePicker.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/reusables/inputs/Input.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/reusables/inputs/NumberSelector.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/reusables/inputs/Switch.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/reusables/inputs/TimeSelector.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.
- src/quickshell/reusables/media/Visualizer.qml: 0 added/changed, 0 removed/changed definitions. Full old/new inventories are in the report.

### Contributor credit

Upstream commits (original authors and links):

- [c72133f0f1ab](https://github.com/ilyamiro/serpantinum/commit/c72133f0f1ab5e3c6e1b545ec44f7b178cb96efc) — ilyamiro: feat(install): add Void Linux support with an xbps backend
- [891cc5727dad](https://github.com/ilyamiro/serpantinum/commit/891cc5727dad0476bc3bea2e8bf89cbdea1dbf52) — ilyamiro: docs: document the serpantinum-audio engine and drop EasyEffects from the guides
- [1d05dcd852e4](https://github.com/ilyamiro/serpantinum/commit/1d05dcd852e4f67fad0e3bbc45d20fbdf1de043e) — ilyamiro: feat(audio): replace EasyEffects with the serpantinum-audio engine and add a dynamic EQ toggle
- [46191dd19972](https://github.com/ilyamiro/serpantinum/commit/46191dd1997255ffa95613620cfd26a102049448) — ilyamiro: feat(media): show the dynamic EQ as a labelled button with a toggle and let Toggle take a track size
- [8ddd7d98ec1e](https://github.com/ilyamiro/serpantinum/commit/8ddd7d98ec1ec8367662de17d9561d8b35a9e198) — ilyamiro: fix(nix): put serpantinum-audio on PATH alongside the shell binaries
- [3b3eb976364c](https://github.com/ilyamiro/serpantinum/commit/3b3eb976364c92c4ae8b8d2afd8304345c3af2c6) — ilyamiro: fix(audio): limit the EasyEffects handover to what Serpantinum set up and notify once instead of killing it on every start
- [304fd897749a](https://github.com/ilyamiro/serpantinum/commit/304fd897749a70580c5417b3306f96e0474a4134) — ilyamiro: docs: describe the narrower EasyEffects handover and how to turn EasyEffects off
- [4f4854f17baa](https://github.com/ilyamiro/serpantinum/commit/4f4854f17baa1670ad4f6e6d8a8b4bd5983fb570) — ilyamiro: fix(media): restore the test tone paths so the audio test plays through serpantinum-audio
- [c83321cdd0ef](https://github.com/ilyamiro/serpantinum/commit/c83321cdd0ef4d21c10e9ecb9a15d4baccbd6cad) — ilyamiro: chore: release 2.3.2
- [b3d9b5f5c5be](https://github.com/ilyamiro/serpantinum/commit/b3d9b5f5c5be4cf5343159c2b1cff8238af2d379) — Ekzzzzzz: fix(network): connect after pairing once the pairing link drops (#514)
- [d282c4c018da](https://github.com/ilyamiro/serpantinum/commit/d282c4c018da78c87cd6d7a82f65fa01ccda354c) — ilyamiro: chore: bump bundled Ski to 0.4.1 in the AUR packages and flake lock
- [68b02226c012](https://github.com/ilyamiro/serpantinum/commit/68b02226c01298fd5fcc501cd22b6b4b127e85c0) — ilyamiro: fix(audio): use the real default output now that serpantinum-audio 0.2.0 routes streams instead of taking the default
- [b5e23370101e](https://github.com/ilyamiro/serpantinum/commit/b5e23370101e15a42e1e2e84c394fbebc4965bc3) — ilyamiro: chore: bump bundled Ski to 0.4.3 in the AUR packages and flake lock
- [1759df5e402b](https://github.com/ilyamiro/serpantinum/commit/1759df5e402ba0c72396ff0957fea4caac48d245) — Ekzzzzzz: fix(lock): don&#x27;t auto-repeat characters in the password field (#513)
- [b55d88c77d6f](https://github.com/ilyamiro/serpantinum/commit/b55d88c77d6fce828ed72aa0016a5e6b71de35a0) — ilyamiro: fix(audio): ignore the serpantinum-audio output stream when detecting active playback
- [c8938e59706a](https://github.com/ilyamiro/serpantinum/commit/c8938e59706a1a373516198172d9aea80bb1574b) — ilyamiro: feat(widgets): add text widget
- [e6e1d48ce2e9](https://github.com/ilyamiro/serpantinum/commit/e6e1d48ce2e9338257daadac7d901274c3b7c408) — ilyamiro: feat(widgets): group the redactor widget picker into categories with search
- [ca874e912d90](https://github.com/ilyamiro/serpantinum/commit/ca874e912d90e9227f269a0fcc2df933fe275bf0) — ilyamiro: fix(widgets): polish the widget picker layout, search and category placement
- [b309ad4ca0a7](https://github.com/ilyamiro/serpantinum/commit/b309ad4ca0a70c2d0faca91baa7984a642dd2546) — ilyamiro: perf(lock): load the lock backdrop before image widgets
- [04872f8598f9](https://github.com/ilyamiro/serpantinum/commit/04872f8598f94cf220ae40a063d10f78ea2493ea) — ilyamiro: style(widgets): redesign the widget picker with live previews and a flatter dock
- [6f2665094f15](https://github.com/ilyamiro/serpantinum/commit/6f2665094f15a9673db2a1ad9d4000267571b2a0) — ilyamiro: style(widgets): open widget categories as a drawer merged into the picker dock
- [d1cdb085627d](https://github.com/ilyamiro/serpantinum/commit/d1cdb085627d22225c5c77cc86778aea136ae65a) — ilyamiro: feat(widgets): cycle picker groups with tab and arrows and fit the drawer to its widgets
- [9fbbdc4c0009](https://github.com/ilyamiro/serpantinum/commit/9fbbdc4c00093cec61338b21530a85d64bea63ee) — ilyamiro: fix(music): bound device and source pills so long device names stay inside the popup
- [5f7c7cec4c98](https://github.com/ilyamiro/serpantinum/commit/5f7c7cec4c98591e8fec4ed523fe7db365ad43f4) — ilyamiro: refactor(widgets): remove search from the widget picker
- [5951a1312f27](https://github.com/ilyamiro/serpantinum/commit/5951a1312f27e99b991166223274c0892f8ab1f3) — ilyamiro: feat(widgets): remember the last picker category, thicken the dock and strengthen the redactor dim
- [faed6a0f9d30](https://github.com/ilyamiro/serpantinum/commit/faed6a0f9d30c2d6d6b620f418112371657e787d) — ilyamiro: chore: release 2.3.3
- [e3e2c87475ea](https://github.com/ilyamiro/serpantinum/commit/e3e2c87475ea28389d7cdd61a19b511ee7bc002f) — ilyamiro: chore: bump bundled Ski to 0.4.5 in the AUR packages
- [070fb9a491a1](https://github.com/ilyamiro/serpantinum/commit/070fb9a491a104dab1c41c9101a2137b0c81ca08) — ilyamiro: chore: update flake.lock
- [8e4fad180feb](https://github.com/ilyamiro/serpantinum/commit/8e4fad180febb523588f63ca19ac049f37512272) — ilyamiro: fix(music): size device and source pills from the popup width so they no longer collapse to ellipses
- [727ceb76fe4a](https://github.com/ilyamiro/serpantinum/commit/727ceb76fe4ab105560d7bc9b7635f84c781c411) — ilyamiro: fix(install): parse lowercase Quickshell versions and upgrade Fedora installs from the COPR
- [4ee894fb164c](https://github.com/ilyamiro/serpantinum/commit/4ee894fb164c49bcb9545ed624957119343f33bc) — ilyamiro: fix(install): fall back to a full system upgrade when Quickshell can&#x27;t be upgraded alone on Void
- [7960e8e16e60](https://github.com/ilyamiro/serpantinum/commit/7960e8e16e600f1da40b822b3a37d26d214218dd) — ilyamiro: chore: bump bundled serpantinum-audio to 0.3.0
- [d1cfb0fb4a25](https://github.com/ilyamiro/serpantinum/commit/d1cfb0fb4a2545ef6176e619531d210faf11ead9) — ilyamiro: chore: bump bundled Ski to 0.4.6 in the AUR packages and flake lock
- [01b31ec07ab8](https://github.com/ilyamiro/serpantinum/commit/01b31ec07ab87058f25eea5b11d5931e7238842f) — ilyamiro: fix(nix): keep the saved version in sync with the installed package so updates show the new version
- [9abfce349974](https://github.com/ilyamiro/serpantinum/commit/9abfce34997434698ffca73a6108cfb21dbba01a) — ilyamiro: chore: update flake.lock
- [1fadf9ed38eb](https://github.com/ilyamiro/serpantinum/commit/1fadf9ed38ebf7f7570cda6bd33ac110c161b4a1) — ilyamiro: feat(lock): reveal the wallpaper behind curvier, layered intro waves
- [21897abeeb2d](https://github.com/ilyamiro/serpantinum/commit/21897abeeb2dbde1c837ce76058ba38630449405) — ilyamiro: fix(network): clear stuck connect state when the popup closes
- [8985b6762142](https://github.com/ilyamiro/serpantinum/commit/8985b6762142fed5d462faa4218c066257b34a42) — ilyamiro: chore(aur): bundle Ski 0.4.8
- [b4e470abb3a1](https://github.com/ilyamiro/serpantinum/commit/b4e470abb3a101f4dfa835471177b22a35a909bb) — ilyamiro: feat(bar): add option to hide the media widget when nothing is playing
- [f3af638b061d](https://github.com/ilyamiro/serpantinum/commit/f3af638b061db2b8e2ff6b85f5646b7c8fdf51e9) — ilyamiro: chore(aur): bundle Ski 0.5.0
- [3342bfd7d041](https://github.com/ilyamiro/serpantinum/commit/3342bfd7d041023761ba615cbb2373bae5553424) — ilyamiro: feat(install): remember SDDM and wallpaper preferences between runs
- [eac9a7f5e68c](https://github.com/ilyamiro/serpantinum/commit/eac9a7f5e68cfec6c319afb5a53e6e0eeeea6ec9) — ilyamiro: fix(idle): keep idle locking active in performance mode
- [79e5feaa88ab](https://github.com/ilyamiro/serpantinum/commit/79e5feaa88ab2290887fef54cca1676fe6e22124) — ilyamiro: fix(settings): toggle embedded settings from the bar and user widget buttons
- [a9c7424bc39d](https://github.com/ilyamiro/serpantinum/commit/a9c7424bc39d189791f3ef523758f45a7d754635) — ilyamiro: fix(settings): toggle embedded settings from the desktop menu and system panel
- [4e548f258854](https://github.com/ilyamiro/serpantinum/commit/4e548f258854540e46ecc9599f1e7110aa05c7ae) — ilyamiro: chore(aur): bundle Ski 0.5.1
- [08fed8e4270a](https://github.com/ilyamiro/serpantinum/commit/08fed8e4270a19cc65ebb1ee77d87f39f7a2b3d3) — ilyamiro: perf: drop redundant polling, duplicate reads and shell-spawned file writes
- [d472df0a84a1](https://github.com/ilyamiro/serpantinum/commit/d472df0a84a16d857b1373b42e6592fe009dd867) — ilyamiro: fix(install): deploy an up-to-date version.txt so updates stop reporting a stale version
- [3b089ff0b9e2](https://github.com/ilyamiro/serpantinum/commit/3b089ff0b9e297fcf19d4e395b07ee6e3948b888) — ilyamiro: fix(notifications): keep live notification after popup closes so center actions invoke
- [b46cd15cae8e](https://github.com/ilyamiro/serpantinum/commit/b46cd15cae8e276f9fb991032a5511b910faa77e) — ilyamiro: docs(nix): install Ski alongside the package when skipping the system module
- [759f88ca4fd0](https://github.com/ilyamiro/serpantinum/commit/759f88ca4fd00f83b7434a2a3f53d9700ce6f0fd) — ilyamiro: fix(website): link Arch card to the distro list in docs instead of the overflowing popout
- [569600a94cef](https://github.com/ilyamiro/serpantinum/commit/569600a94cefca3e529a869105c86839c8cf8182) — ilyamiro: perf(sway): share one IPC event stream through a SwayState singleton
- [8e0e56e75d7b](https://github.com/ilyamiro/serpantinum/commit/8e0e56e75d7b24bc722d0dbb04d125d4b296ace3) — ilyamiro: feat(workspaces): track the active workspace per monitor on Hyprland and Sway
- [11389d00bcec](https://github.com/ilyamiro/serpantinum/commit/11389d00bcec80f52eaf134537c5882c70a99ad9) — ilyamiro: feat(idle): add idle status IPC call reporting gate and action state
- [a28f955b89fe](https://github.com/ilyamiro/serpantinum/commit/a28f955b89fe193f73d59748adeb9770539c4fc8) — ilyamiro: feat(cli): add serpantinum info idle to print idle system status
- [4decae8d5891](https://github.com/ilyamiro/serpantinum/commit/4decae8d58914a0adf8018c5c4b7dcf18c8df035) — ilyamiro: refactor(cli): fold info caffeine into info idle
- [9275ece03ad0](https://github.com/ilyamiro/serpantinum/commit/9275ece03ad04e6092a6123f233f613a2f07f96f) — ilyamiro: refactor(cli): fold info dock-autohide into info dock
- [93fdaf078e59](https://github.com/ilyamiro/serpantinum/commit/93fdaf078e59383ec368e16a86aff9e2812ec85d) — ilyamiro: refactor(cli): group info, set and trigger commands under logical parents
- [ac3084a4f072](https://github.com/ilyamiro/serpantinum/commit/ac3084a4f07259812ad4f219bf6c147d8bcdf23a) — ilyamiro: refactor(msg): group notifications clear, network airplane and bar autohide under parents
- [1f3a63877fec](https://github.com/ilyamiro/serpantinum/commit/1f3a63877fec74ffb367bb7410537626b49c553e) — ilyamiro: fix(msg): keep msg toggle autohide working as a deprecated alias
- [0f9554704adc](https://github.com/ilyamiro/serpantinum/commit/0f9554704adc116e07d8b0e785ea998a3eb98549) — ilyamiro: perf(wellbeing): drive focus tracking from compositor events and cut disk syncs
- [3871974a2a08](https://github.com/ilyamiro/serpantinum/commit/3871974a2a08f0ff111b0fa3c26ad2857c50a9d7) — ilyamiro: perf(bar): track focus and keyboard layout in-process and drop kb_wait.sh
- [bd5124478b64](https://github.com/ilyamiro/serpantinum/commit/bd5124478b642e201040ebdeac86c7e9a5e1e413) — ilyamiro: fix(niri): clear stale focus when an opened window takes focus
- [6c76b5442d11](https://github.com/ilyamiro/serpantinum/commit/6c76b5442d1125738de4bca8b86580521af9a905) — ilyamiro: feat(idle): log screensaver inhibitors and simulated activity to the journal
- [961918ae90e3](https://github.com/ilyamiro/serpantinum/commit/961918ae90e392c7ecef3b40a3fab6688428cd6a) — ilyamiro: refactor(settings): remove the separate settings window
- [d3b5bb666e1e](https://github.com/ilyamiro/serpantinum/commit/d3b5bb666e1e444da4e606310718fd2fe628f6ad) — ilyamiro: refactor(settings): call shell singletons directly instead of spawning quickshell ipc
- [950636510975](https://github.com/ilyamiro/serpantinum/commit/950636510975d3f4662bc13da970290c01d3d9b1) — ilyamiro: refactor(cli): remove the launch widgetredactor runner mode
- [851738f2949c](https://github.com/ilyamiro/serpantinum/commit/851738f2949c0e382456b328b984ebdffcd6bf05) — ilyamiro: refactor(cli): move lock-redactor from launch to a top-level command
- [1f78e2984bcd](https://github.com/ilyamiro/serpantinum/commit/1f78e2984bcdba7643961dbd70919533b1b81544) — ilyamiro: perf(wellbeing): skip unchanged live data, slow per-app polling and roll over at midnight
- [8283c5107f93](https://github.com/ilyamiro/serpantinum/commit/8283c5107f9357c27501406f0175752c486bb5b6) — ilyamiro: perf(niri): rely on the event stream&#x27;s initial state instead of polling on subscribe
- [595d593795d0](https://github.com/ilyamiro/serpantinum/commit/595d593795d0a0f6c258126aa377853b46c64e48) — ilyamiro: perf(screenshot): drop shell spawns for file removal and QR result read
- [a6c5c1220b8f](https://github.com/ilyamiro/serpantinum/commit/a6c5c1220b8fd83f711e7c861ac887715565cacf) — Tim: fix(screenshot): only require the tools the chosen mode uses (#538)
- [94ebd4024f32](https://github.com/ilyamiro/serpantinum/commit/94ebd4024f32d65db255cd7c0289387d0ded4cdc) — ilyamiro: perf: replace shell-based file reads and writes with FileView
- [503513a78db2](https://github.com/ilyamiro/serpantinum/commit/503513a78db270048ae3b76b87aad8306eb6398e) — ilyamiro: fix(widgets): refresh the open redactor when a preset is applied
- [4fd3aa62de33](https://github.com/ilyamiro/serpantinum/commit/4fd3aa62de33f477ec7b4eeea874c8d5dafc4fe2) — ilyamiro: fix: silence missing-file warnings from new FileViews and skip preloading write-only ones
- [dc85d4415d0b](https://github.com/ilyamiro/serpantinum/commit/dc85d4415d0b290ddd30b7a1fe2b40bcd0ad55e2) — ilyamiro: fix: quote-safe wallpaper apply command and load saved draw palettes
- [59001d83c91c](https://github.com/ilyamiro/serpantinum/commit/59001d83c91c8da9c0fc2ec47382a4a1f363156e) — ilyamiro: chore: release 2.3.4
- [c343b1b85b0e](https://github.com/ilyamiro/serpantinum/commit/c343b1b85b0e817930b864c11635810ea266387a) — ilyamiro: flake.lock update
- [787d02ff18c5](https://github.com/ilyamiro/serpantinum/commit/787d02ff18c572355121798af1acfed0108b4d09) — ilyamiro: feat(screenshot): choose the screenshot save directory in settings
- [95ae2e7eecb8](https://github.com/ilyamiro/serpantinum/commit/95ae2e7eecb8be5cb2dd1dd17daefc69384a2a9c) — ilyamiro: chore: drop Qt5 and qt5compat dependencies, port SDDM theme to MultiEffect
- [94cfef81bfa1](https://github.com/ilyamiro/serpantinum/commit/94cfef81bfa1863ce15d0243727087fd6552ebc0) — ilyamiro: feat(sddm): redesign theme with Material clock, lock-style password input, dark mode and animated theme toggle
- [540c7ff6d7e4](https://github.com/ilyamiro/serpantinum/commit/540c7ff6d7e440b1c5d8235a287249c05d79aec0) — ilyamiro: chore: remove unused matugen_reload script
- [72d8345b07bf](https://github.com/ilyamiro/serpantinum/commit/72d8345b07bf37fd96b5ca6a2e70513177422de2) — ilyamiro: feat(theme): app theming for GTK, Qt, terminals and other apps without overwriting their configs
- [d07f3144168e](https://github.com/ilyamiro/serpantinum/commit/d07f3144168e1357b441428599c4c7f071ad609d) — ilyamiro: refactor(theme): drop custom app creation, show app theming issues in a popup
- [7db408248978](https://github.com/ilyamiro/serpantinum/commit/7db4082489785d97bd8025e0e5e9e7bf26c1ada5) — ilyamiro: feat(theme): pick themed apps from a searchable popup instead of a dropdown
- [81d84ee6e174](https://github.com/ilyamiro/serpantinum/commit/81d84ee6e174f700c2e31de447dfdfd0faa6c0aa) — ilyamiro: feat(theme): add 42 themed apps and json, each and lines_from integrations
- [baf246026966](https://github.com/ilyamiro/serpantinum/commit/baf2460269661bb1c168833164e2eb7bb273eb67) — ilyamiro: fix(weather): retranslate cached forecast on language change without refetching
- [a275098239d3](https://github.com/ilyamiro/serpantinum/commit/a275098239d36145fddfe81dc7fca67e3039a883) — ilyamiro: feat(bluelight): replace wl-gammarelay-rs with serpantinum-gamma
- [c3560e56e60c](https://github.com/ilyamiro/serpantinum/commit/c3560e56e60c25fe3b2ed5f13ef591acbb7f693a) — ilyamiro: refactor(bluelight): drive serpantinum-gamma through its own CLI instead of busctl
- [61645fee25c9](https://github.com/ilyamiro/serpantinum/commit/61645fee25c9cc508e852e14cc439b876cbe8f20) — ilyamiro: fix(spotify-player): use a valid color name for the playing track
- [b0820586d818](https://github.com/ilyamiro/serpantinum/commit/b0820586d8188f6ae6a705d0547a1c71517f60d7) — ilyamiro: fix(wofi): import the theme by absolute path so GTK can resolve it
- [3c3e2c3a9ad3](https://github.com/ilyamiro/serpantinum/commit/3c3e2c3a9ad36bc2cb512ff042adbcbe231a84ce) — ilyamiro: fix(lsd): point color.theme at the generated file so lsd loads it
- [14ec5ba49953](https://github.com/ilyamiro/serpantinum/commit/14ec5ba49953421dba00644a46f3b0f04c38007a) — ilyamiro: fix(theme): remove ini config files created by app theming when switching off
- [4780332d0a98](https://github.com/ilyamiro/serpantinum/commit/4780332d0a98535b0ddf1d53b6b40f1cedef566c) — ilyamiro: fix(theme): remove the padding blank line added before a block on undo
- [01f4daf17cb7](https://github.com/ilyamiro/serpantinum/commit/01f4daf17cb747589a1fda4b86b64c977249d7f5) — ilyamiro: fix(theme): restore the original JSON bytes on undo
- [efea24fff70c](https://github.com/ilyamiro/serpantinum/commit/efea24fff70c0fa6c411ae36401cb5e92b8bea6d) — ilyamiro: fix(audio): update serpantinum-audio to 0.3.1 to keep voice chat apps off the engine
- [39e60f0b9249](https://github.com/ilyamiro/serpantinum/commit/39e60f0b9249b04e27e42238de8e42d5c5633c47) — ilyamiro: docs(audio): split the audio engine page and document excluded voice chat apps
- [3c881014f1a2](https://github.com/ilyamiro/serpantinum/commit/3c881014f1a27e97659d56fe3c14a1758d82ea27) — ilyamiro: refactor(theme): move app themes that could not be verified into .backup
- [e21dae5b2d8f](https://github.com/ilyamiro/serpantinum/commit/e21dae5b2d8fd47496e046ae28e4f10ce147c8b4) — ilyamiro: refactor(theme): move zed, tilix, xfce terminal, fcitx5 and spicetify into .backup
- [55bab26aff77](https://github.com/ilyamiro/serpantinum/commit/55bab26aff779a9450173ceba99169dc9496f07e) — ilyamiro: fix(zen): set the background variables on the element Zen paints the sidebar with
- [b59c13d4cbb3](https://github.com/ilyamiro/serpantinum/commit/b59c13d4cbb37173811b012b9b51f76b505d69f1) — ilyamiro: refactor(theme): move discord and steam into .backup
- The complete commit/author list is in `data/upstream/credits.json` and the report.

Local port contributors: carlos.
Original licences and notices are retained. Credit is recorded without attribution trailers.

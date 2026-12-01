# Gokko

Based on MacShell by Rickky (0-ss) (https://github.com/0-ss/MacShell).

A macOS-inspired Liquid Glass subshell. Every part can be chosen on its own in
Ryoku Hub, or all together as Desktop > Subshells > Gokko (`gokko-default`).

**0.5.0 is a candidate. Downloads stay paused until a nested-compositor load
check, new native images, a resource measurement and the owner's acceptance.**

| Part | Contribution | Reached by |
|---|---|---|
| Menu bar, notifications, Clock and About apps | bar `gokko` | Appearance > Bar |
| Dock (and MacShell's Settings window) | `gokko-dock` | Appearance > Dock |
| Spotlight | `gokko-spotlight` | Super+Space |
| Clipboard (Spotlight's clipboard panel) | `gokko-clipboard` | Super+V |
| Control Center | `gokko-control-center` | Super+Escape |
| Window switcher | `gokko-switcher` | Super+Tab |
| Wallpaper picker (Ryogami applies) | `gokko-wallpapers` | Super+W |
| Volume and brightness popup | `gokko-osd` | Ryoku's OSD |
| MacLock lock screen | `gokko-lock` | Super+L |
| Weather, Calendar, Clock, Player, Image widgets | `gokko-widgets` | Desktop widgets |

## How it is built

`qml/macshell/` and `qml/maclock/` are MacShell's own folders at `a4144b3`, kept
byte for byte wherever Ryoku allows. MacShell reads its compositor through
Quickshell's `Hyprland` singleton; Gokko registers a facade under that name
(`qml/macshell/ryoku/Hyprland.qml`) that answers from Ryoku's provider-neutral
`Wm`, so the same files run on Hyprland, niri and Wayfire. `MacHost` hands
session actions, the wallpaper, Night Shift, Keep Awake, Do Not Disturb and
updates to Ryoku. `qml/gokko/runtime/Runtime.qml` replaces MacShell's
`shell.qml`: it loads each MacShell part only while one of Gokko's entries uses
it, feeds the bar Ryoku's notifications and Ryogami's wallpaper, and holds
MacShell's accent and light/dark to Ryoku Settings while writing the user's own
values back to MacShell's files.

The patches and adapters are listed in `data/upstream/integration.json`; the
update bot carries new MacShell commits in. Apple's logo is replaced by the
current Ryoku logo.

## Existing user data

Gokko uses MacShell's own files in place: `~/.config/macbar/settings.json`,
`~/.config/macdock/settings.json` and `pinned.json`, `~/.config/macshell/` and
`~/.config/maclock/`. Nothing is copied or migrated; keys Ryoku drives
(accent, light/dark, wallpaper, part switches) keep the user's saved values in
those files.

## Validation

See [tests/README.md](tests/README.md) and [tests/validation.md](tests/validation.md).

## Credits

MacShell by Rickky (0-ss) and contributors, MIT. See [LICENSE](LICENSE),
[NOTICE](NOTICE) and [PROVENANCE.txt](PROVENANCE.txt).

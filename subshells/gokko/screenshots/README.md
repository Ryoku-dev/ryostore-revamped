# Gokko screenshot groups

These are real output captures from the current 0.4.0 candidate. The full
subshell loads its extras, bar, dock and launcher entries. Each standalone group
loads only its own entry. `grim` captures the output or a direct region; there
is no compositing or retouching. See ../tests/README.md for reproduction.

- Subshell: [desktop](subshell/desktop.png), [Control Center](subshell/control-center.png), [widget editing](subshell/widgets.png).
- Dock: [default](dock/desktop.png), [magnification](dock/hover.png), [compact](dock/compact.png).
- App launcher: [application search](launcher/home.png), [app categories](launcher/apps.png), [emoji](launcher/emoji.png).
- Bar: [menu bar](bar/desktop.png), [Control Center](bar/control-center.png), [calendar](bar/calendar.png).

The neutral backdrop is original artwork at ../tests/capture-wallpaper.svg.
Papirus-Dark supplies the installed application icons. These pictures verify
rendering, not hardware control, resource use or owner acceptance.

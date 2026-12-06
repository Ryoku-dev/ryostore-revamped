# Glasspane

A familiar Windows 11-inspired taskbar and Start menu for Ryoku Hyperion.
Glasspane is a subshell, not a desktop environment or window manager.

Development version 0.1.6 is unlisted. The bar and launcher use native Ryoku
application, window, workspace, tray, notification, audio and power services.
Pins and recent applications are stored in Glasspane's own settings file.
No proprietary Microsoft assets are included.

See tests/HANDOFF.md for development status and testing.


## Using Glasspane

The taskbar's left edge shows the active desktop and number of occupied/active
workspaces on the monitor. The gear opens Glasspane Settings, where appearance,
accent, taskbar sizing and alignment, icon visibility, pin lists and animation
preferences can be changed. Quick settings also has a dark mode toggle.

Start opens the pinned grid; Search opens a separate search view. The keyboard
button reads the current Ryoku shortcut inventory on demand. Window previews
use one-shot compositor captures only while hovering, with an app icon fallback.
The tray displays real SNI items and their published menus.

Glasspane's own settings do not change the compositor or the global Ryoku theme.
The optional notification contribution can be selected separately in Ryoku
Settings. The original app icon is used when the platform has one; apps with
no registered icon use a neutral, original application illustration.

Local development install uses source glasspane-development and the bar,
launcher/glasspane-start, notification/glasspane-toast and
settings/glasspane-settings parts. This candidate is not listed or published.

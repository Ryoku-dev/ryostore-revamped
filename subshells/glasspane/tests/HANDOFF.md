# Glasspane development

Branch: feat/glasspane. Unlisted development candidate. Do not publish without approval.

Initial implementation: bottom taskbar, real desktop entry icons and app grouping,
per-item pins, Start menu, search, all apps, recent applications, power, quick
settings, calendar, notification history, tray and workspace navigation.
Independent launcher and native settings contribution.

Remaining: native visual refinement, settings coverage, notification toast
contribution, richer app hover previews, independent component and cross-WM
validation, multi-monitor edge cases, resource measurement, genuine screenshots
and release evidence. No Microsoft assets included. No changes to compositor
or keybindings. Existing Arcane work is separate.

0.1.3 native validation: live bottom taskbar and Start, Quick Settings and
calendar popups loaded on DP-1. First-launch settings persistence tested in
a temporary XDG config directory. Four app-model tests passed. Prior bar and
launcher selection saved at ~/.local/state/glasspane-dev-recovery/previous-selection.json.
The preview file is still a scaffold; replace with a genuine showcase before listing.

## 0.1.6 refinement

Reworked taskbar, separate search surface, on-demand real keybind guide,
compact tray with DBus menu handling, original vector status icons and
generic application icon, workspace count, Windows-inspired settings,
theme toggle in quick settings, hover snapshot previews, optional toast design.

Live checks cover panel construction and dimensions, palette propagation,
and existing host selection. Manual hover capture quality, every menu action,
cross-WM tests, full clean installation and resource measurements remain
release gates. The showcase is still a scaffold. No publication.

Verified installed 0.1.6: all eight main panels have positive dimensions and
load without Glasspane QML errors on DP-1. Both monitors report dark appearance.
The tray flyout is anchored at the right-hand chevron. Native shortcut source
returned 119 rows including category headings. Unknown local app IDs retain
the original generic application icon rather than using a dot grid. The
notification component was installed but the existing notification design was
not replaced.

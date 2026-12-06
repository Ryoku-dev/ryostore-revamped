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

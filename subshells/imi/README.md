# Imi

Imi 2.1.1 is an installable subshell with an independently selectable bar and dock.
Its optional implementation lives in this item; Ryoku supplies the platform,
loaders, shared state and desktop services. Kairos remains part of Ryoku.

## Live desktop appearance

Common and dock appearance adapters forward the same shared roles/cuts. Private palette editing pages and an unused swatch picker are removed. The ResourceUsage compatibility adapter forwards the platform sampler and demand. Shape masks, media art, clocks and device hue/temperature inputs keep their data geometry.

Style, colour source, contrast, tint and light/dark mode follow Ryoku Settings
live. Layout and content options remain item-specific. See
[the Hyperion validation record](tests/validation.md) and
[all current images](screenshots/README.md).

## Choose the whole desktop or individual parts

- Desktop > Subshells > Imi applies the bundle: Imi's bar, sidebars, session
  screen and supporting surfaces, plus its dock.
- Appearance > Bar selects only Imi's bar. Replacing it later keeps the selected
  full subshell's extras.
- Appearance > Dock selects only Imi's dock, labelled Imi with the existing `ii`
  contribution id. Dock placement, pins and design preferences keep their values.
- Imi contains no separate app launcher. Search opens the user's selected
  launcher; the workspace button opens Ryoku's overview. Applying Imi preserves
  the launcher selection.

The bundle identity is `shell.json` `subshell`; the independent bar uses
`barStyle`. The dock uses `dock.design`. They do not infer each other's state.

## Folder map

```text
imi/
├── item.toml                # Entries, preset, requirements and preview groups
├── manifest.json            # Generated file hashes
├── bin/migrate-settings     # Preserve legacy settings on first use
├── qml/
│   ├── Scene.qml            # Full-bundle extras only, hosted once
│   ├── GlobalStates.qml     # Cross-surface state and compatibility actions
│   ├── bar/
│   │   ├── Main.qml         # Independent bar and feedback lifecycle
│   │   ├── Bar.qml          # Horizontal bar
│   │   ├── vertical/        # Vertical bar
│   │   ├── widgets/         # Bar controls
│   │   ├── island/          # Dynamic island
│   │   └── feedback/        # OSD and notification banners
│   ├── dock/
│   │   ├── Main.qml         # One output host, publishes its surface
│   │   ├── Runtime.qml      # One actions/auxiliary host across outputs
│   │   ├── Auxiliaries.qml  # Drawing, media, alarm and dismissal hosts
│   │   ├── bridge/          # Shared Ryoku dock store/theme/state adapters
│   │   ├── settings/        # Optional design settings and utility controls
│   │   ├── widgets/         # Dock controls, app menus and stacks
│   │   └── utilities/       # Dock utility catalogue and tiles
│   ├── extras/              # Sidebars, session screen and full-desktop tools
│   ├── shared/
│   │   ├── Runtime.qml      # Role counts, one IPC target and lazy settings
│   │   ├── Routes.qml       # Public Ryoku surface handoff
│   │   ├── common/          # Imi configuration, theme and widget kit
│   │   ├── services/        # Shared models and platform adapters
│   │   ├── editor/          # Imi's bar editor
│   │   ├── clock/           # Reusable clock controls
│   │   ├── dashboard/       # Shared dashboard cards
│   │   ├── menus/           # Common menu controls
│   │   └── shortcuts/       # Common shortcut menus
│   ├── settings/            # Imi's settings window and pages
│   ├── defaults/            # Item default dependency declarations
│   ├── assets/              # Item-owned fonts, images and icons
│   └── scripts/             # Item-owned helpers
├── screenshots/             # Real native previews, grouped by component
├── tests/                   # Migration, install, lifecycle and capture checks
└── PROVENANCE.txt           # Source and licence credits
```

A component entry loads only its own surfaces. Shared runtime counts keep IPC,
settings and dock actions singular across output hosts, then release them after
last use. `dock/qmldir` aliases shared helper implementations instead of copying
source; `tests/deduplicated.json` records the initial consolidation. Generic
phone images, calendar sync and LocalSend helpers remain in Ryoku because the
platform uses them without Imi installed.

## Configuration

Imi settings live in `~/.config/ryoku/subshells/imi/`. First use copies the old
`~/.config/ryoku/barstyle-imi/` folder, including presets, only if the new folder
is absent. The original stays intact; an existing canonical folder wins.
Private UI state lives in that folder's `states.json`, safely snapshotted from
the old shared state on first use. Imi never writes the platform's state adapter.
Dock preferences remain in Ryoku's shared `shell.json` `dock` and `dock.ii`
sections. Its utility preferences, shared alarm/timer engines and sound settings
retain the platform's existing owner. Existing platform values win if old Imi
and platform alarm/timer or sound preferences differ; the old private settings
remain preserved. Imi-specific formatting and world-clock preferences stay
private. Choosing another design preserves the platform preferences.

Double-click the bar for its layout editor. The Imi settings action opens its
settings window on demand. Ryoku's dock editor loads `dock/settings/Options.qml`
through the optional contribution contract; no Imi settings page is imported
statically by Ryoku.

## Dependencies and limits

Imi retains its existing Hyprland requirement: several legacy controls still use
that compositor directly. Its requirements also declare KDE syntax highlighting.
Tests use the actual native compositor and Quickshell with an isolated HOME and
bus; hardware devices and live account/network integrations are not certified.

The old private AI backend is absent from current Ryoku. Its sidebar entry opens
Ryoku's command bar. Imi's old search-tool intents are not a launcher contract;
which tools appear is determined by the selected launcher. Some legacy optional
settings still refer to pages absent in the original item; see the test guide.

Downloads remain paused until version-matched resource measurements and owner
acceptance are recorded. Automated tests do not provide owner acceptance.

## Develop and verify

Read [the modular subshell guide](../../docs/modular-subshells.md), then start with
`item.toml` and the three entries. Add a feature under its owning component,
reuse shared helpers, and keep its settings beside it. See [tests/README.md](tests/README.md)
for reproducible checks and [screenshots/README.md](screenshots/README.md) for capture provenance.

GPL-3.0-only; see PROVENANCE.txt and the included asset licences.

The optional keyring JSON now uses `$XDG_STATE_HOME/ryoku/subshells/imi/keyring.json`.
The migration copies an older category-state file atomically with private permissions
only when the canonical file is absent, retaining the original.

# Build a modular subshell

A subshell package contains its independently usable parts and, when supplied,
a complete desktop preset. Users
install one package, then can use its bar with somebody else's launcher or dock.
The package owns its source; Ryoku owns generic hosts, desktop services and the
user's selections. Kairos and Orpheus remain shipped in Ryoku. Caelestia remains
skipped and unavailable while its known runtime problems are unresolved.

## Start from working structure

```sh
python3 tools/new.py subshell paper-desktop
```

The generator gives each component its own ID. Long item IDs use a shortened prefix and stable hash to keep dock and launcher IDs within the 31-character limit; the generated preset uses those same IDs.

The template produces this structure:

```text
subshells/paper-desktop/
├── item.toml
├── README.md
├── LICENSE
├── preview.webp
└── qml/
    ├── bar/Main.qml
    ├── dock/Main.qml
    ├── launcher/
    │   ├── Main.qml
    │   └── Preview.qml
    └── shared/LauncherBody.qml
```

`bar/Main.qml` owns only the bar. `dock/Main.qml` exposes a dock surface and
receives the screen/visibility from Ryoku. `launcher/Main.qml` implements the
launcher controller contract. The visual-only launcher preview reuses its body;
it starts no processes and launches no applications. `shared/` contains only
code used by more than one part. A component must never import a sibling's root
just to reach a helper.

Add `qml/extras/Main.qml` only when the full desktop has extra features. Use
focused folders such as `services/`, `controls/` and `widgets/` rather than an
unexplained copy of an upstream home directory. Non-QML assets go in `data/`,
owned commands in `bin/`, and checks/capture fixtures in `tests/`. Explain the
actual map in the README; do not preserve empty component folders.

## Decide whether to split

Every item lives under `subshells/<id>/`, including designs that only draw a bar
and attached panels. Those set `[shell] componentsOnly = true` and
`standaloneBar = true`; they omit a full preset. Scaffold one with
`python3 tools/new.py subshell my-bar --bar-only`. An actual
searchable app launcher can be a launcher contribution. An application strip
that works without the bar can be a dock contribution. A panel's row of shortcut
icons alone is not a separate dock. Shima has a bar, dock, launcher and desktop
widgets; Tansu has a bar, phone launcher and full-desktop phone extras, with no
dock. Nomarchy has a bar, launcher and full-desktop extras, with no dock. These
boundaries follow source behavior rather than a requirement to fill every slot.

## Metadata describes ownership

A bundle with full-desktop extras and independent components uses:

```toml
[shell]
entry = "qml/extras/Main.qml"
barEntry = "qml/bar/Main.qml"
standaloneBar = true
frameHost = "each"
owns = []
subshellOwns = ["notifications", "osd"]
modules = []
barScreenshots = ["screenshots/bar/calendar.webp"]

[shell.preset]
dock = "paper-dock"
launcher = "paper-search"

[[provides.dock]]
id = "paper-dock"
name = "Paper Dock"
entry = "qml/dock/Main.qml"
screenshots = ["screenshots/dock/apps.webp"]

[[provides.launcher]]
id = "paper-search"
name = "Paper Search"
entry = "qml/launcher/Main.qml"
preview = "qml/launcher/Preview.qml"
screenshots = ["screenshots/launcher/search.webp"]
```

This example assumes the extras really implement notifications and OSD. Remove
unsupported ownership claims. A template with no full-only extras uses the bar
as `entry` and omits `barEntry`/`subshellOwns`; its complete preset still selects
all declared parts. Never point `entry` and `barEntry` at the same root. Never
instantiate the contributed dock or launcher inside either entry.

Every preset value names a contribution from this item. Omitted preset keys
preserve the user's independent choice. Top-level `screenshots` show the full
desktop; `shell.barScreenshots` show the bar; each contribution's `screenshots`
show that component. See [items.md](items.md) for the complete schema.

`subshell` is the complete bundle identity in `shell.json`; `barStyle` is the
independent bar choice. Applying a bundle calls `ryoku-shell shells apply <id>`;
choosing its bar calls `ryoku-shell barstyle <id>`. A component-only choice changes
`dock.design` or `launcher.json` `variant`. It must not apply the whole preset.
Do not rename every `barStyle` reference to `subshell`: each has a different job.

## Entries and shared services

Use the exact [Scene, dock, launcher and widget contracts](shells.md). A Scene
receives `modelData`; a dock receives `screen`, `surfaceVisible`, `stageEditing`
and exposes `surface`; a launcher exposes `shown`, `show(mon)`, `hide()`,
`toggle(mon)` and `stateDump()`.

Send launcher buttons through
`Ryoku.ShellState.requestSurface("launcher", screen.name)`. The selected launcher
is authoritative, even when the bar comes from another package. Use `Wm`
capabilities/actions for windows and workspaces, `AppLaunch.run(entry)` for XDG
apps, and shared audio, weather, telemetry and spectrum services. Claim demand
only while your component needs it and release it on destruction. Do not keep
another poller or daemon for data Ryoku already owns.

## Follow Hyperion's appearance live

Settings > Appearance > Style has a **Desktop component design** choice.
**Ryoku style** follows Lithic, Material, Adwaita or Fluent. **Subshell design**
retains the selected components' authored shapes and typography; mixed parts
each retain their own design. Both use the Settings palette and light/dark
choices. The shared preference is `theme.subshellDesign` (`system` by default,
or `original`), available as `Theme.useSubshellDesign`. Keep colour roles bound
to `Theme` in both modes.

Pass authored radii to `StyleRect`; its default design follows that preference.
When a sizing token differs, use
`Theme.designRadius(28, Theme.cuts.large)`. For an authored face use
`Theme.designFont("Inter")`. These bindings switch live. Do not overwrite the
authored values with shared cut tokens, or native mode cannot recover them.
Per-corner radii, gradients and `clipContent` follow the same choice. Existing
explicit `design` overrides remain authoritative.

Import `shell.services as Ryoku` for `Ryoku.Theme` and `shell.barkit as Style` for
`Style.StyleRect`. Ordinary backgrounds and controls use canonical shape/palette:

```qml
Style.StyleRect {
    color: Ryoku.Theme.surface
    radius: Ryoku.Theme.designRadius(18, Ryoku.Theme.cuts.mid)
    border.width: 1
    border.color: Ryoku.Theme.outlineVariant
    clipContent: true
}
```

In Ryoku style mode, `cut`, `radius` and per-corner radii are logical sizes
converted by Lithic, Material, Adwaita or Fluent. In Subshell design mode they
are exact authored radii, bounded only by the surface dimensions.
Use `clipContent` when children must follow the surface's shaped boundary; an
ordinary QQuick `clip: true` only clips a rectangle. Leave clipping off when it
is unnecessary. Geometric/data primitives such as progress tracks, image masks,
circles and morph geometry keep their specific implementation.

`Theme` exposes design, colours, contrast, tint, dark, cuts and live Material role
names. `Ryoku.Ui.Singletons.Tokens` uses the same palette bridge for older controls.
Use canonical role pairs for text/background; outline is a border role, not
secondary body text. Never add an item-specific style, colour or mode picker.
Open `ryoku-shell hub open style` for the desktop choice. Private processes using
Lithic need `QML_XHR_ALLOW_FILE_READ=1`, as the production shell declares.

## Settings and upgrades

Ryoku's daemon is the only writer of shared `shell.json` choices. Store-owned
preferences live under `~/.config/ryoku/subshells/<id>/`, with state/cache in the
matching XDG roots. A private preference is not a public platform key merely
because an upstream stored it in its own shell.json.

Migrate legacy private files with one owner: read the old path only if the new
one is absent, copy bytes atomically without replacing an existing destination,
leave the old file intact, and make repeated runs harmless. Test conflicting
old/new files, malformed data, absent parents and write failure. Existing daemon
namespaces such as Shima's `inir` remain compatibility keys until a deliberate
shared migration replaces them. Folder cleanup must not discard user settings.

Category moves preserve item IDs. The Store verifies the old packed receipt
before migrating installations from the retired category into subshells, then removes the old
receipt only after the new installation is complete. Never delete or silently
replace a locally modified payload. Keep selection, application and installation
as separate transactions.

## Prove the boundaries

For every declared part: load it alone, interact, hide it, unload it, and check
layers, processes and demand counters return to baseline. Test the complete
preset, two monitors, a generic selected launcher, a foreign bar/dock/launcher,
and switching away while a popup is open. An inactive package must draw nothing.
Exercise normal and high contrast, both colour sources, light/dark, tint and all
four styles through live files in one process. Test an upgrade with real private
receipts, removal and safe fallback. Static imports alone cannot prove this.

Use [porting.md](porting.md), [showcases.md](showcases.md) and
[review.md](review.md) for reproducible evidence and release gates. Work item by
item when reviewing a port; do not treat one candidate's pass as evidence for
another. Owner acceptance and native runtime checks are recorded separately.

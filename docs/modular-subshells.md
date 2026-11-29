# Write a subshell people can mix

A subshell is a complete desktop choice built from independently selectable
parts. One item folder owns its source, shared controls, metadata, tests, credits
and preview. Users install that package once and can select its parts separately.

Start with [the metadata reference](items.md) and the item selected for the
current review cycle. **Kairos remains shipped with Ryoku and must not be moved
to the store.** The owner has reviewed Gokko and Python and authorized Imi next. Caelestia is explicitly skipped because it is broken; do not begin another item until the owner tests Imi and says to continue.
Each candidate retains its own measurement and release gates.

## Boundaries

Put a bar in `qml/bar/`, a dock in `qml/dock/`, a launcher in `qml/launcher/`,
and genuinely shared code in `qml/shared/` or a focused controls folder.
Include only parts the design actually has. A launcher may import common icons
or a clock, but it must not import the bar merely to reach those helpers.

Each entry works without another entry being loaded. State is supplied by the
Ryoku platform services and owned settings commands, not by hidden sibling
objects. The bar must call Ryoku's selected launcher rather than instantiating
its own. Code never installs or patches Ryoku itself.

## Declare parts and the complete preset

For a bar and launcher bundle:

```toml
[shell]
entry = "qml/Scene.qml"
barEntry = "qml/bar/Main.qml"
subshellOwns = ["widgets"]
standaloneBar = true
frameHost = "each"
owns = []
modules = []

[shell.preset]
launcher = "paper-search"

[[provides.launcher]]
id = "paper-search"
name = "Paper Search"
entry = "qml/launcher/Main.qml"
preview = "qml/launcher/Preview.qml"
```

With `barEntry`, `entry` contains only full-bundle extras and the bar has its own
entry. `subshellOwns` applies to those extras; `owns` applies to the selected bar.
The full-bundle host remains selected when the user swaps its bar. Omit
`barEntry` when a bundle has no separate extras. Never point both fields at the
same Scene, which would instantiate it twice.

The existing contribution contracts define launcher and dock properties; see
[shells.md](shells.md#contributions). Declare a dock with `provides.dock`, then
add its id to `shell.preset.dock` if it belongs in the complete preset.
Every preset value must name a contribution from the same item. Missing preset
keys preserve the user's independent selections. Selecting a bar alone changes
only `barStyle`; applying a full subshell records its `subshell` identity and
selects its bar and declared preset. Full bundles are never identified only by
a bar-style variable.

`standaloneBar` is an explicit opt-in after examining the code. Do not set it on
an opaque Scene that forces its own dock or launcher. Existing items without it
stay in Desktop > Subshells while they wait for their own migration.

The daemon's `ryoku-shell shells apply <id>` is the complete-bundle command.
`ryoku-shell barstyle <id>` chooses the bar alone. Hub and Store use those same
paths. An inactive item stays packed; selecting just one of its contributions
unpacks the package but loads only that contribution's entry.

## Screenshot groups

Use top-level `screenshots` for the complete subshell, `shell.barScreenshots`
for its independent bar, and `screenshots` on each `provides.dock` or
`provides.launcher` table for that design. Paths live under `screenshots/` and
must exist. Keep the launcher's `preview` pointing at its interactive QML
preview; photographs belong in `screenshots`.

Hub and RyoStore can show these groups without installing or preparing the
item's code. Hub thumbnails open a modal with full-image fitting, previous/next,
arrow keys and Escape. RyoStore keeps its existing zoomable lightbox and adds
group tabs. Capture real surfaces separately; do not label a whole desktop as
an isolated component or substitute a mockup.

## Migration and acceptance

1. Inspect exactly one subshell: entrypoints, shared state, imported code,
   owned surfaces, helpers, settings, dependencies and licences.
2. Separate the parts it actually supplies; remove duplicate code and implicit
   sibling dependencies. Explain the folder map in its README.
3. Keep store-item implementations in this catalogue, with only the generic
   loader, interfaces and compatible settings in Ryoku. Preserve built-in Kairos
   in Ryoku; it is outside store migration scope.
4. Test clean install, bar alone, dock alone when supplied, launcher alone, the
   complete preset, switching, fallback and removal. Run real runtime/resource
   tests in the lab. Keep unvalidated downloads paused.
5. Present that one item and its evidence to the owner. Wait until the owner
   has personally tested it and explicitly says to continue to the next item.
   Do not start another item while waiting.

An item passing automated checks has not automatically received owner approval.

# Arcane

An antique desktop bar with a floating interactive tarot deck and an illuminated
manuscript application launcher. Reliquary uses warm parchment; Nocturne uses
charcoal, ivory and muted rose. Choose the theme in Hub settings.

## The Deck

Click Arcane to open a floating stack of cards in the centre of the screen. Use the mouse wheel, arrow buttons or
keyboard arrows to browse. Click the front card or press Enter to turn it over and reveal its controls.
The Magician opens the Grimoire directly. Click the caption below the card,
click outside, or press Escape to return to the deck. Escape or an outside
click closes the deck when browsing.

| Card | Instrument |
| --- | --- |
| The Magician | The Grimoire application launcher |
| The High Priestess | Notification archive |
| The Hermit | Focus, keep awake and night light |
| Wheel of Fortune | CPU, memory, battery and power menu |
| Temperance | Volume and mute |
| The Star | Wi-Fi and Bluetooth |
| The Moon | Media playback |
| The Sun | Date, time and weather |
| The Chariot | Workspaces on the current output |

The Grimoire opens as a framed search field and reveals matching desktop
entries beneath it as the user types. It is also an independent
launcher contribution. Arcane's bar does not replace the user's other desktop
surfaces. Existing Ryoku shortcuts and recovery routes are preserved.

## Development

- `qml/components/bar/arcane/`: bar, deck, controls and card artwork.
- `qml/shared/`: shared palette and Grimoire implementation.
- `qml/components/launcher/arcane-grimoire/`: independent launcher entry.
- `data/settings/arcane-settings.json`: Hub preferences.
- `qml/Preview.qml`: non-destructive interactive preview.
- `qml/LayoutCheck.qml`: native layout regression fixture.

Version 0.3 is unlisted. Original tarot artwork and source attribution are in
PROVENANCE.txt. The resized and recolored PNG faces have SVG fallbacks.
Inspired by diinki's Linux Antiquity, with no code or assets copied from it.

Native preview and layout tests are development checks, not release evidence.
Full installed integration, cross-compositor testing and release measurement
remain required before listing.

From the catalogue root:

```sh
python3 tools/test.py subshells/arcane
python3 tools/build.py subshells/arcane
```

The bar includes compact settings and a wallpaper gallery. The gallery reads Ryogami’s configured static wallpaper directory and applies selected images on the current output through Ryogami. Advanced wallpaper options remain in Ryogami.

Bar preferences support framed or pill styling, spread or fit arrangement, left/centre/right fit alignment and independent module order and visibility. The deck has a settings shortcut. The wallpaper picker is independently selectable and integrates the usual Ryogami wallpaper shortcut.

Settings has separate scrollable Appearance and Modules views, with persistent deck depth, style, alignment, visibility and ordering. The wallpaper gallery uses the target monitor aspect ratio, a full-size preview and a two-column landscape thumbnail list.

Nocturne switches the tarot illustrations as well as the interface palette.
Each reversed card has an original engraved sigil. Module positions are saved
independently of their order and applied in Spread mode; Fit groups the enabled
modules at the chosen screen alignment. At least one access route to settings
is retained if both the Arcane and Settings modules are hidden.

Arcane Instruments is a separately installable desktop widget contribution:
Astrarium (analogue clock), Muse (media controls), and Wheel (CPU and memory
dials). Widgets use Ryoku's existing placement, scale and editor infrastructure.
They are not enabled automatically.

Nocturne retains the original card pigments and ink while reducing the luminance of the printed artwork. Settings includes illustrated theme swatches and a linked creator credit. The wallpaper gallery has a monitor-proportioned showcase and a horizontally scrollable collection.

Designer, Creator and Maintainer: [aethctl](https://github.com/aethctl).

Arcane Letters is a native notification design. Ryoku retains notification
timing, actions, dismissal, sound policy and Do Not Disturb. Settings offers
two original synthesized bell cues (normal and critical), copied to a stable
user data directory before selecting them through Ryoku's sound settings.

Arcane Instruments additionally includes a circular audio spectrum using the
shared AudioBars service, a horizontal or vertical Deck Quick Access rail,
nine individually placeable decorative cards, and a Weather Almanac using
Ryoku's weather service. Place the rail at a monitor edge using the native
desktop editor; its size selector changes its orientation. It opens individual
card controls directly while the widget itself stays below application windows.
The weather dial is independently implemented, inspired by the elemental
geometry of diinki's Linux Antiquity WeatherWidget.qml.

The Celestial Visualiser is one square widget with a selectable tarot face.
Right-click the widget in the desktop editor and open its custom options to
choose any of the nine cards. The choice is stored in the monitor's widget
options, not in global Arcane settings. The default face is The Star.
The visualiser follows the default playback sink monitor, sharing AudioBars
when it already targets that sink and using a scoped CavaFeed otherwise.
It respects Ryoku's performance and visibility lifecycle.
The visualiser has no backing plate or ornamental frame; only the selected tarot artwork and mirrored spectrum are drawn.

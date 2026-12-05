# Arcane

Arcane is a Reliquary-inspired Ryoku bar. Antique parchment, muted pigments,
ornamental serif typography and nine original illustrated tarot cards form
The Reading, an interactive desktop control deck.

## The Reading

Open Arcane from the bar, or select the clock, network, volume or mail seal.
Choose one of nine Major Arcana cards. The selected card rises out of the
fan and turns over into its corresponding instrument.

| Card | Instrument |
| --- | --- |
| The Magician | Applications, Settings, clipboard and quick settings |
| The High Priestess | Notification archive |
| The Hermit | Focus, keep awake and night light |
| Wheel of Fortune | CPU, memory and battery |
| Temperance | Volume and mute |
| The Star | Wi-Fi and Bluetooth |
| The Moon | Now playing and playback controls |
| The Sun | Date, time and weather |
| The World | Workspaces on the current output |

The bar uses Ryoku services rather than starting system polling processes.
The system monitor and playback clock are held only while their respective
cards are open. The bar does not own the launcher, dock, notifications,
OSD or other desktop surfaces. Existing shortcuts and recovery routes remain
under Ryoku's control.

## Layout

- `qml/components/bar/arcane/Main.qml`: per-output bar and Reading windows.
- `Bar.qml`, `Reading.qml`, `CardControls.qml`: the three main surfaces.
- `ArcanePalette.qml`, `Paper.qml`, `InkButton.qml`, `TarotFace.qml`,
  `Meter.qml`: the visual vocabulary.
- `Cards.js` and `art/`: deck catalogue and original vector illustrations.
- `data/settings/arcane-settings.json`: Hub settings for motion, night parchment,
  media and weather.
- `qml/Preview.qml`: standalone development preview, with system-changing
  controls disabled. This is not the installed bar entry.

## Development status

Version 0.1 is an unlisted independent bar, not yet a complete subshell.
The Grimoire, full Observatory, Messenger, Alchemist and Muse are planned
extensions. The illustrated deck and its nine control views are implemented.

Native rendering has been exercised on the development NixOS desktop.
A temporary host fixture drew the real PanelWindow entry and selected all
nine cards. The separate preview window was rendered into `preview.webp`;
its background is a development canvas rather than a user's desktop.
The active shell was not replaced. Cross-compositor installation, click-by-click
hardware testing, accessibility, release measurements and store publication
are still pending.

From the catalogue root:

```sh
python3 tools/build.py subshells/arcane
python3 tools/test.py subshells/arcane
```

## Artistic reference

Inspired by [diinki's Linux Antiquity](https://github.com/diinki/linux-antiquity)
and historical tarot woodcuts, celestial engravings and illuminated manuscripts.
Arcane is an independent implementation. No Antiquity code or artwork is
redistributed. The SVG illustrations are original to Arcane.

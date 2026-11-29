# Python previews

Thirteen real PNG captures from the organized 1.1.0 candidate:

- `subshell/`: full desktop, quick-action rail, launcher and fully framed Settings.
- `bar/`: independent bar, network panel, audio panel.
- `dock/`: independent dock, its app menu, compact sizing.
- `launcher/`: application list, search, calculator result.

The private desktop runs at 1920x1080. Full images capture the output;
standalone images use direct grim regions and load only their own entry.
There is no compositing or retouching. Hardware/system buses and audio are
isolated, so empty network/audio states are expected and are not hardware tests.
The original forest backdrop is [the Python capture fixture](../tests/capture-wallpaper.png).
Settings is floated at 1400×880 in the private compositor and its Bar page is
opened with real keyboard input. Its complete window fits within the capture,
above the dock. Only this capture fixture changes window placement.
Its surface and input region follow Python's theme radius. The capture disables
the private compositor's stock focus ring and border for Settings so a square
blue frame does not surround the shell's rounded window.
Papirus-Dark supplies installed application icons. See ../tests/README.md.
A separate temporary Quickshell test build handles the X11 DMA-BUF v3 capture
path; the normal installed executable is used for Wayland runtime acceptance.

## Wallpaper provenance

Generated with the built-in imagegen tool for these previews, then loaded as a
real desktop background before capture. The shell, menus and windows are actual
rendered UI; they are not generated or added to the image afterward. This test
asset does not change an installed desktop's wallpaper.

Final generation prompt:

> Use case: stylized-concept. Asset type: Linux desktop wallpaper, landscape 16:9,
> ideally 1920x1080 or larger. Create an original elegant dark atmospheric forest
> landscape for a desktop shell with charcoal pill-shaped panels, muted sage green
> and warm sand-gold typography. Layers of tall conifer silhouettes, distant
> mist-covered ridges and a calm shadowed foreground. Restrained painterly detail
> with fine natural texture; dark graphite, deep desaturated pine and sage, a very
> subtle warm sand glow through the fog. Quiet uninterrupted dark space across the
> top edge for a readable status bar; a balanced spacious composition that stays
> beautiful behind windows. Rich and cohesive, not a flat vector placeholder or
> gradient wallpaper. No text, letters, logos, watermarks, UI, windows, panels,
> dock, computer, animals or characters. Wallpaper artwork only.

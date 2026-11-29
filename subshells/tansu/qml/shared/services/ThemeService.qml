pragma Singleton
import QtQuick
import Quickshell
import shell.services as Ryoku

// Shared phone hardware and artwork roles follow the canonical palette.
Singleton {
    id: root

    readonly property bool dark: Ryoku.Theme.dark
    readonly property bool darker: false
    readonly property string mode: root.dark ? "dark" : "light"

    readonly property var palette: ({
        A: Ryoku.Theme.primary,
        B: Ryoku.Theme.tertiary,
        border: Ryoku.Theme.onSurface,
        deep: Ryoku.Theme.surface,
        divider: Ryoku.Theme.outlineVariant,
        hoverTint: Qt.rgba(Ryoku.Theme.primary.r, Ryoku.Theme.primary.g, Ryoku.Theme.primary.b, 0.12),
        rimHi: Ryoku.Theme.outline,
        bezel: Ryoku.Theme.surfaceContainerHighest,
        hardware: Ryoku.Theme.surfaceContainerLowest,
        lens: Ryoku.Theme.primary,
        glint: Ryoku.Theme.secondary,
        wallLight: Ryoku.Theme.surfaceContainerHigh,
        wallMid: Ryoku.Theme.surfaceContainer,
        wallDark: Ryoku.Theme.surfaceContainerLow,
        boardBg: Ryoku.Theme.surfaceContainerLow,
        boardDot: Ryoku.Theme.outlineVariant,
        lockMint: Ryoku.Theme.primary,
        lockPink: Ryoku.Theme.tertiary,
        mono: false
    })

    readonly property var lockPalette: root.palette
}

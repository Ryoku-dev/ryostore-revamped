pragma Singleton
import QtQuick
import "../services"

QtObject {
    id: root

    readonly property color page: Theme.surface
    readonly property color ink: Theme.ink

    readonly property color tapeTeal: Theme.accentCyan
    readonly property color tapeCoral: Theme.accentMint
    readonly property color tapeMint: Theme.surfaceHover
    readonly property color tag: Theme.accentCyan          // mustard hang-tag
    readonly property color accentCurrent: Theme.accentMint

    readonly property color cork: Theme.surface
    readonly property color corkLight: Theme.surfaceHover
    readonly property color corkDark: Theme.surfaceDivider
    readonly property color corkSpeck: Theme.line
    readonly property color frameWood: Theme.surfaceHover
    readonly property color frameHighlight: Theme.inkSub
    readonly property color frameShade: Theme.lineShadow
    readonly property color noteShadow: Theme.accentMint
    readonly property color pinPink: Theme.surface

    readonly property color filmBase: Theme.ink
    readonly property color filmEdge: Theme.accentCyan
    readonly property color filmFrame: Theme.accentMint
    readonly property color filmScreen: Theme.surfaceHover
    readonly property color filmScreenHover: Theme.accentCyan
    readonly property color filmHole: Theme.accentMint
    readonly property color filmHoleShade: Theme.surface
    readonly property color filmPrint: Theme.surfaceHover
    readonly property color filmPrintSoft: Theme.surfaceDivider

    readonly property color boardBg: ThemeService.palette.boardBg
    readonly property color boardBgClear: Qt.rgba(boardBg.r, boardBg.g, boardBg.b, 0)
    readonly property color boardDot: ThemeService.palette.boardDot
    readonly property color tapePink: Theme.line
    readonly property color accentPink: Theme.surfaceHover
    readonly property color labelPaper: Theme.inkSub
    readonly property color inkSoft: Theme.lineShadow
}

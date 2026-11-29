import QtQuick
import shell.barkit as HyperionShape
import shell.services as HyperionTheme

HyperionShape.StyleRect {
    property color tint: HyperionTheme.Theme.outlineVariant
    property bool dark: HyperionTheme.Theme.dark
    property real cornerR: HyperionTheme.Theme.cuts.mid
    property real lineW: 0.8
    property real amount: 1
    property bool fade: true
    radius: cornerR
    color: "transparent"
    border.width: lineW
    border.color: Qt.alpha(HyperionTheme.Theme.outlineVariant, Math.min(1, amount))
}

import QtQuick
import shell.services as SharedTheme

QtObject {
    id: panelPal
    required property var appearance
    readonly property var root: appearance
    readonly property bool dark: root.panelDarkMode
    readonly property string fam: root.fontFamily
    readonly property color accent: SharedTheme.Theme.primary
    readonly property color fg: SharedTheme.Theme.onSurface
    readonly property color fg2: SharedTheme.Theme.onSurfaceVariant
    readonly property color fg3: SharedTheme.Theme.onSurfaceVariant
    readonly property color tile: SharedTheme.Theme.surfaceContainer
    readonly property color tileBorder: SharedTheme.Theme.outlineVariant
    readonly property color btnOff: SharedTheme.Theme.surfaceContainerHigh
    readonly property color btnHover: SharedTheme.Theme.secondaryContainer
    readonly property color hover: SharedTheme.Theme.surfaceContainerHigh
    readonly property color sep: SharedTheme.Theme.outlineVariant
    readonly property color track: SharedTheme.Theme.surfaceContainerHighest
    readonly property color content: SharedTheme.Theme.surface
    readonly property color card: SharedTheme.Theme.surfaceContainer
    readonly property color cardBorder: SharedTheme.Theme.outlineVariant
    readonly property color switchOff: SharedTheme.Theme.surfaceContainerHighest
    function mix(light, dark) { return root.panelDarkMode ? dark : light; }
}

import QtQuick

QtObject {
    id: panelPal
    required property var appearance
    readonly property var root: appearance
    readonly property bool dark: root.panelDarkMode
    readonly property string fam: root.fontFamily
    readonly property color accent: root.accent
    readonly property color fg: panelPal.mix(Qt.color("#1D1D1F"), Qt.color("#FFFFFF"))
    readonly property color fg2: panelPal.mix(Qt.rgba(0, 0, 0, 0.55), Qt.rgba(1, 1, 1, 0.62))
    readonly property color fg3: panelPal.mix(Qt.rgba(0, 0, 0, 0.32), Qt.rgba(1, 1, 1, 0.34))
    readonly property color tile: dark ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(1, 1, 1, 0.42)
    readonly property color tileBorder: dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(1, 1, 1, 0.70)
    readonly property color btnOff: dark ? Qt.rgba(1, 1, 1, 0.20) : Qt.rgba(0, 0, 0, 0.10)
    readonly property color btnHover: dark ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(0, 0, 0, 0.16)
    readonly property color hover: panelPal.mix(Qt.rgba(0, 0, 0, 0.09), Qt.rgba(1, 1, 1, 0.14))
    readonly property color sep: panelPal.mix(Qt.rgba(0, 0, 0, 0.12), Qt.rgba(1, 1, 1, 0.14))
    readonly property color track: dark ? Qt.rgba(1, 1, 1, 0.20) : Qt.rgba(0, 0, 0, 0.12)
    readonly property color content: dark ? "#1E1E1E" : "#F5F5F7"
    readonly property color card: dark ? "#2B2B2D" : "#FFFFFF"
    readonly property color cardBorder: dark ? Qt.rgba(1, 1, 1, 0.07) : Qt.rgba(0, 0, 0, 0.08)
    readonly property color switchOff: dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.16)
    function mix(light, dark) { return root.panelDarkMode ? dark : light; }
}

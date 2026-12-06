import QtQuick
import shell.services as R
QtObject {
    property string appearance: "light"
    property string accentChoice: "blue"
    property bool translucent: true
    property bool frosted: true
    property real tintStrength: 0.65
    readonly property bool dark: appearance === "dark" || (appearance === "system" && R.Theme.dark)
    readonly property real tint: Math.max(0,Math.min(1,tintStrength))
    readonly property color panel: dark ? "#20262f" : "#f3f6fa"
    readonly property color bar: {
        const neutral=dark ? Qt.rgba(0.12,0.13,0.15,1) : Qt.rgba(0.94,0.95,0.96,1)
        const blue=dark ? Qt.rgba(0.10,0.16,0.24,1) : Qt.rgba(0.80,0.89,0.97,1)
        const amount=frosted ? tint : 0
        return Qt.rgba(neutral.r+(blue.r-neutral.r)*amount,neutral.g+(blue.g-neutral.g)*amount,neutral.b+(blue.b-neutral.b)*amount,translucent ? (dark ? 0.90 : 0.91) : 1)
    }
    readonly property color footer: dark ? "#1b222d" : "#e7edf5"
    readonly property color ink: dark ? "#f1f5fa" : "#202a36"
    readonly property color muted: dark ? "#b5c2d2" : "#556475"
    readonly property color border: dark ? "#3b495b" : "#d4dee9"
    readonly property color hover: dark ? "#354354" : "#e0e9f3"
    readonly property color selected: dark ? "#3e5066" : "#d4e5f7"
    readonly property color field: dark ? "#293340" : "#ffffff"
    readonly property color accent: accentChoice === "system" ? R.Theme.primary : dark ? "#75c5ff" : "#0067c0"
    readonly property color accentText: dark ? "#102030" : "#ffffff"
    readonly property string font: "Noto Sans"
}

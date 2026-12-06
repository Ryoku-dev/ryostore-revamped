import QtQuick
import shell.services as R
QtObject {
    property string appearance: "light"
    property string accentChoice: "blue"
    property bool translucent: true
    readonly property bool dark: appearance === "dark" || (appearance === "system" && R.Theme.dark)
    readonly property color panel: dark ? "#242424" : "#f3f3f3"
    readonly property color bar: dark ? (translucent ? "#ed202020" : "#202020") : (translucent ? "#f2edf3fa" : "#edf3fa")
    readonly property color footer: dark ? "#202020" : "#e8e8e8"
    readonly property color ink: dark ? "#f5f5f5" : "#202020"
    readonly property color muted: dark ? "#b7b7b7" : "#606060"
    readonly property color border: dark ? "#414141" : "#d3d3d3"
    readonly property color hover: dark ? "#383838" : "#e5e5e5"
    readonly property color selected: dark ? "#424242" : "#dce7f3"
    readonly property color field: dark ? "#303030" : "#ffffff"
    readonly property color accent: accentChoice === "system" ? R.Theme.primary : dark ? "#60cdff" : "#0067c0"
    readonly property color accentText: dark ? "#102030" : "#ffffff"
    readonly property string font: "Noto Sans"
}

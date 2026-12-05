import QtQuick

QtObject {
    property bool night: false
    readonly property color paper: night ? "#292721" : "#e4d6b6"
    readonly property color pale: night ? "#343027" : "#f2e6cb"
    readonly property color shadow: night ? "#191813" : "#c5ad84"
    readonly property color ink: night ? "#ead8b3" : "#382c25"
    readonly property color muted: night ? "#b8a78b" : "#766247"
    readonly property color rule: night ? "#8c7654" : "#a88b60"
    readonly property color red: night ? "#d5a09a" : "#763f43"
    readonly property color green: night ? "#a5b69a" : "#53654e"
    readonly property string serif: "Noto Serif"
}

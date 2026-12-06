import QtQuick
Rectangle {
    id: root
    required property var colors
    readonly property real tint: colors.tint
    color: colors.dark ? Qt.rgba(0.125,0.125+tint*0.004,0.125+tint*0.012,colors.translucent?0.985:1) : Qt.rgba(0.945-tint*0.009,0.945-tint*0.003,0.945+tint*0.008,colors.translucent?0.985:1)
    Rectangle {
        anchors.top: parent.top; width: parent.width; height: 1
        color: root.colors.dark ? "#383838" : "#d9d9d9"
    }
}

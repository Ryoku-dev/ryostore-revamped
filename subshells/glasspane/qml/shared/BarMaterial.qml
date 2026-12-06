import QtQuick
Rectangle {
    required property var colors
    color: colors.bar
    Rectangle { anchors.top: parent.top; width: parent.width; height: 1; color: colors.dark ? "#3c3c3c" : "#d5d5d5" }
}

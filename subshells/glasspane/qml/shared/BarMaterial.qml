import QtQuick
Rectangle {
    id: root
    required property var colors
    color: colors.bar
    Rectangle {
        anchors.fill: parent
        visible: root.colors.frosted
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.alpha(root.colors.dark ? "#90b5e2" : "#ffffff",root.colors.tintStrength*0.12) }
            GradientStop { position: 0.55; color: "transparent" }
            GradientStop { position: 1; color: Qt.alpha(root.colors.dark ? "#050d20" : "#6a94c9",root.colors.tintStrength*0.13) }
        }
    }
    Rectangle { anchors.top: parent.top; width: parent.width; height: 1; color: root.colors.dark ? "#50718d" : "#c5d7e9"; opacity: 0.75 }
    Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 1; color: root.colors.dark ? "#102133" : "#b7c8da"; opacity: 0.55 }
}

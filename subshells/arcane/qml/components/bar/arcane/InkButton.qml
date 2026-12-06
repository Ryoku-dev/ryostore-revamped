import QtQuick
import QtQuick.Controls

Button {
    id: root
    required property var colors
    property bool marked: false
    property bool animate: true
    implicitHeight: 34
    implicitWidth: Math.max(40, label.implicitWidth + 24)
    padding: 8
    hoverEnabled: true
    contentItem: Text {
        id: label
        text: root.text
        font.family: root.colors.serif
        font.pixelSize: 12
        font.weight: root.marked ? Font.DemiBold : Font.Normal
        color: root.marked || root.down ? root.colors.onAccent : root.colors.ink
        horizontalAlignment: Text.AlignHCenter
        verticalAlignment: Text.AlignVCenter
        elide: Text.ElideRight
        opacity: root.enabled ? 1 : 0.4
    }
    background: Rectangle {
        color: root.marked || root.down ? root.colors.red : root.hovered ? root.colors.shadow : "transparent"
        border.color: root.activeFocus ? root.colors.red : root.colors.rule
        border.width: root.activeFocus ? 2 : 1
        Behavior on color { enabled: root.animate; ColorAnimation { duration: 150 } }
    }
}

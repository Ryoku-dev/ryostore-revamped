import QtQuick
import QtQuick.Controls
Button {
    id: root
    required property var colors
    property string glyph: ""
    property bool selected: false
    property string hint: ""
    property bool compact: false
    implicitHeight: 34
    implicitWidth: Math.max(40,(glyph ? 26 : 0)+text.length*7+16)
    padding: compact ? 2 : 6
    hoverEnabled: true
    Accessible.name: hint || text
    background: Rectangle {
        radius: root.compact ? 4 : 5
        color: root.selected ? root.colors.selected : root.down || root.hovered || (root.activeFocus && root.visualFocus) ? root.colors.hover : "transparent"
        border.color: root.visualFocus ? root.colors.accent : "transparent"
    }
    contentItem: Row {
        anchors.centerIn: parent
        spacing: 6
        Glyph { visible: !!root.glyph; text: root.glyph; font.pixelSize: 19; color: root.colors.ink }
        Text { visible: !!root.text; text: root.text; font.family: root.colors.font; font.pixelSize: 12; color: root.colors.ink; anchors.verticalCenter: parent.verticalCenter }
    }
    ToolTip.visible: hovered && hint.length>0
    ToolTip.delay: 700
    ToolTip.text: hint
}

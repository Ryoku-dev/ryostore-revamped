import gokko
import QtQuick
import QtQuick.Effects
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import shell.services as Ryoku
import "../lib/I18n.js" as I18n
import "../lib/Fonts.js" as Fonts
import gokko as MacParts

Item {
    property var controller
    readonly property var root: controller

    id: r
    required property var t
    property string title: ""
    property string subtitle: ""
    property url iconSource: ""
    default property alias control: slot.data
    width: parent ? parent.width : 0
    height: Math.max(44, textCol.height + 22, slot.height + 20)

    Rectangle {
        visible: r.y > 0.5
        x: 14
        width: parent.width - 14
        height: 1
        color: r.t.sep
    }
    Image {
        id: ic
        visible: r.iconSource != ""
        source: r.iconSource
        x: 14
        width: 28; height: 28
        anchors.verticalCenter: parent.verticalCenter
        sourceSize: Qt.size(64, 64)
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: true
    }
    Column {
        id: textCol
        x: ic.visible ? 54 : 14
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(0, r.width - x - slot.width - 28)
        spacing: 2
        Text {
            width: parent.width
            text: r.title
            elide: Text.ElideRight
            color: r.t.text
            font.family: root.fontForWeight(Font.Normal, r.t.fam)
            font.pixelSize: 13
        }
        Text {
            visible: r.subtitle !== ""
            width: parent.width
            text: r.subtitle
            wrapMode: Text.WordWrap
            color: r.t.text2
            font.family: root.fontForWeight(Font.Normal, r.t.fam)
            font.pixelSize: 12
        }
    }
    Item {
        id: slot
        anchors.right: parent.right
        anchors.rightMargin: 14
        anchors.verticalCenter: parent.verticalCenter
        width: childrenRect.width
        height: childrenRect.height
    }
}

import gokko
import QtQuick
import shell.services as AuditTheme
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.UPower
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import Quickshell.Services.Notifications
import shell.barkit as BarKit
import "../lib/EmojiData.js" as EmojiData
import "../lib/I18n.js" as I18n
import "../lib/Fonts.js" as Fonts
import gokko as MacParts

Item {
    property var controller
    readonly property var root: controller

    id: ar
    required property var t
    property string title: ""
    property string sub: ""
    property string kind: "speaker"
    property bool selected: false
    signal clicked()
    width: parent ? parent.width : 300
    height: 46
    BarKit.StyleRect {
        anchors.fill: parent
        radius: AuditTheme.Theme.designRadius(12, AuditTheme.Theme.cuts.small)
        color: ar.t.hover
        opacity: arMa.containsMouse ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 90 } }
    }
    BarKit.StyleRect {
        x: 8
        anchors.verticalCenter: parent.verticalCenter
        width: 32; height: 32; radius: AuditTheme.Theme.designRadius(16, AuditTheme.Theme.cuts.mid)
        color: ar.selected ? ar.t.accent : ar.t.btnOff
        Behavior on color { ColorAnimation { duration: 120 } }
        Glyph { controller: ar.controller; anchors.centerIn: parent; width: 16; height: 16; kind: ar.kind; level: 3; color: ar.selected ? AuditTheme.Theme.onPrimary : ar.t.fg }
    }
    Column {
        x: 50
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width - 50 - 14
        spacing: 1
        Text {
            width: parent.width
            elide: Text.ElideRight
            text: ar.title
            color: ar.t.fg
            font.family: root.fontForWeight(ar.selected ? Font.DemiBold : Font.Normal, ar.t.fam); font.pixelSize: 13
            font.weight: ar.selected ? Font.DemiBold : Font.Normal
        }
        Text {
            visible: ar.sub !== ""
            width: parent.width
            elide: Text.ElideRight
            text: ar.sub
            color: ar.t.fg2
            font.family: root.fontForWeight(Font.Normal, ar.t.fam); font.pixelSize: 11
        }
    }
    MouseArea { id: arMa; anchors.fill: parent; hoverEnabled: true; onClicked: ar.clicked() }
}

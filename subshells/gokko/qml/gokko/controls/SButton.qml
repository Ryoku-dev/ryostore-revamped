import gokko
import QtQuick
import shell.barkit as HyperionShape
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

HyperionShape.StyleRect {
    property var controller
    readonly property var root: controller

    id: b
    required property var t
    property string text: ""
    property bool destructive: false
    signal clicked()
    width: lbl.implicitWidth + 26
    height: 24
    radius: Ryoku.Theme.designRadius(6, Ryoku.Theme.cuts.small)
    color: ma.pressed ? t.buttonPressed : t.button
    border.width: 1
    border.color: t.buttonBorder
    Text {
        id: lbl
        anchors.centerIn: parent
        text: b.text
        color: b.destructive ? b.t.danger : b.t.text
        font.family: root.fontForWeight(Font.Normal, b.t.fam)
        font.pixelSize: 13
    }
    MouseArea { id: ma; anchors.fill: parent; onClicked: b.clicked() }
}

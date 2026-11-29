import gokko
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.UPower
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import Quickshell.Services.Notifications
import shell.services as Shell
import shell.barkit as BarKit
import "../lib/EmojiData.js" as EmojiData
import "../lib/I18n.js" as I18n
import "../lib/Fonts.js" as Fonts
import gokko as MacParts

Item {
    property var controller
    readonly property var root: controller

    id: pl
    required property var t
    required property var gx
    property string text: ""
    property bool strong: false
    signal clicked()
    width: plText.implicitWidth + 32; height: 28
    GGlass { controller: pl.controller; anchors.fill: parent; gx: pl.gx; cornerR: 14; thickness: 14; strengthMul: 0.6; shadowAmt: 0; flatInner: 1 }
    MacParts.CornerBorder { z: 2; anchors.fill: parent; cornerR: 14; dark: pl.gx.dark; tint: pl.gx.borderTint; amount: pl.gx.borderAmount; lineW: 0.8 }
    BarKit.StyleRect {
        anchors.fill: parent; radius: Shell.Theme.designRadius(14, Shell.Theme.cuts.mid)
        color: pla.containsMouse ? (pl.t.dark ? Qt.rgba(1, 1, 1, 0.04) : Qt.rgba(1, 1, 1, 0.09)) : Qt.rgba(1, 1, 1, 0)
    }
    Text {
        id: plText
        anchors.centerIn: parent
        text: pl.text
        color: pl.t.fg; font.family: root.fontForWeight(pl.strong ? Font.DemiBold : Font.Normal, pl.t.fam); font.pixelSize: 12
        font.weight: pl.strong ? Font.DemiBold : Font.Normal
    }
    MouseArea { id: pla; anchors.fill: parent; hoverEnabled: true; onClicked: pl.clicked() }
}

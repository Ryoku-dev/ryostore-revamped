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

Text {
    property var controller
    readonly property var root: controller
    id: control

    required property var t
    property bool header: false
    width: parent ? parent.width : 0
    leftPadding: 4
    topPadding: header ? 8 : 0
    wrapMode: Text.WordWrap
    color: t.text2
    font.family: root.fontForWeight(header ? Font.DemiBold : Font.Normal, t.fam)
    font.pixelSize: header ? 12 : 12
    font.weight: header ? Font.DemiBold : Font.Normal
}

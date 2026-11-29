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

    id: card
    required property var t
    default property alias content: col.data
    width: parent ? parent.width : 0
    height: col.implicitHeight
    radius: Ryoku.Theme.designRadius(10, Ryoku.Theme.cuts.small)
    color: t.card
    border.width: 1
    border.color: t.cardBorder
    Column { id: col; width: parent.width }
}

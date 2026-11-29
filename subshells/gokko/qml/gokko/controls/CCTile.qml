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

    id: tile
    required property var t
    required property var gx
    property real radius: 34
    // the whole tile is the button: a click anywhere fires clicked(); the round icon inside only shows the on / off state
    property bool on: false
    property string onTint: ""
    property bool clickable: false
    // small icon-only tiles (the "circle buttons"): when on, the whole tile turns white. Wide tiles keep their glass
    // (only the round icon inside them turns white), so their text colours stay as they are.
    readonly property bool whole: on && width <= 110
    readonly property color fg: AuditTheme.Theme.onSurface
    readonly property color fg2: AuditTheme.Theme.onSurfaceVariant
    signal clicked()
    scale: (clickable && tma.pressed) ? 0.97 : 1
    Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutBack; easing.overshoot: 2.4 } }
    GGlass { controller: tile.controller; anchors.fill: parent; gx: tile.gx; cornerR: tile.radius; thickness: 22; shadowAmt: 0; flatInner: 1 }
    BarKit.StyleRect {     // enabled (small tiles only): the whole tile background is solid white
        anchors.fill: parent
        radius: tile.radius
        color: AuditTheme.Theme.onPrimary
        opacity: tile.whole ? 1 : 0
        Behavior on opacity { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
    }
    BarKit.StyleRect {
        anchors.fill: parent
        radius: tile.radius
        color: (tile.clickable && tma.containsMouse) ? (tile.t.dark ? Qt.rgba(1, 1, 1, 0.025) : Qt.rgba(1, 1, 1, 0.07)) : Qt.rgba(1, 1, 1, 0)
        Behavior on color { ColorAnimation { duration: 320; easing.type: Easing.OutCubic } }
    }
    MacParts.CornerBorder { z: 2; anchors.fill: parent; cornerR: tile.radius; dark: tile.gx.dark; tint: tile.gx.borderTint; amount: tile.gx.borderAmount; lineW: 0.8 }
    MouseArea { id: tma; anchors.fill: parent; enabled: tile.clickable; hoverEnabled: true; onClicked: tile.clicked() }
}

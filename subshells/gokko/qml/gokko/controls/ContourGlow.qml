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

ShaderEffect {
    property var controller
    readonly property var root: controller

    id: cgl
    property real cornerR: 24
    property bool hovered: false
    property point at: Qt.point(width / 2, height / 2)      // cursor, in the shape's coordinates
    property real pad: 14
    property color glowColor: "white"
    anchors.fill: parent
    anchors.margins: -pad
    fragmentShader: Qt.resolvedUrl("../shaders/contourglow.frag.qsb")
    property vector2d itemSize: Qt.vector2d(width, height)
    property vector2d mouse: Qt.vector2d(at.x, at.y)
    property real cornerRadius: cornerR
    property real amount: hovered ? 1 : 0
    Behavior on amount { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
    property real spread: Math.max(40, Math.min(width, height) * 0.9)
    property vector4d tint: Qt.vector4d(glowColor.r, glowColor.g, glowColor.b, 1)
    visible: amount > 0.005
}

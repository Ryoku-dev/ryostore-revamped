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

    id: gg
    required property var gx
    property real cornerR: 22
    property real thickness: 24
    property real strengthMul: 1.0
    property real tintMul: 1.0
    property real shadowAmt: 0.5
    property real flatInner: 0          // 1 = drop the darker inner edge shading (needs the rebuilt liquidglass shader)
    readonly property real pad: 10

    // position inside the popover layer; reads every ancestor's x/y so it re-evaluates when anything moves
    function framePos() {
        var px = 0, py = 0, it = gg;
        while (it && it !== gx.frame) { px += it.x; py += it.y; it = it.parent; }
        return Qt.point(px, py);
    }
    readonly property point fp: framePos()

    Rectangle {
        visible: !gg.gx.liquid
        anchors.fill: parent
        radius: gg.cornerR
        // identical to the Dock's "Normal Blur" pane: a translucent tint over the compositor blur
        color: gg.gx.dark ? Qt.rgba(0.10, 0.10, 0.11, gg.gx.niriTiles === true ? 0.72 : gg.gx.tint) : Qt.rgba(1, 1, 1, gg.gx.niriTiles === true ? 0.75 : gg.gx.tint * 0.55)
        border.width: 1
        border.color: gg.gx.dark ? Qt.rgba(0, 0, 0, 0.45) : Qt.rgba(0, 0, 0, 0.12)
        Rectangle {
            anchors.fill: parent
            visible: gg.gx.whiteEdge
            anchors.margins: 1
            radius: parent.radius - 1
            color: "transparent"
            border.width: 1
            border.color: gg.gx.dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(1, 1, 1, 0.45)
        }
    }
    Loader {
        anchors.fill: parent
        active: gg.gx.liquid && gg.gx.src !== null && gg.visible
        sourceComponent: Item {
            ShaderEffect {
                x: -gg.pad; y: -gg.pad
                width: gg.width + 2 * gg.pad
                height: gg.height + 2 * gg.pad
                fragmentShader: gg.gx.shaderUrl
                onStatusChanged: if (status === ShaderEffect.Error) gg.gx.failed()
                opacity: gg.gx.paneOpacity
                property variant src: gg.gx.src
                property vector2d itemSize: Qt.vector2d(width, height)
                property vector2d glassSize: Qt.vector2d(gg.width, gg.height)
                property vector2d srcSize: Qt.vector2d(gg.gx.srcRect.width, gg.gx.srcRect.height)
                property vector2d srcOffset: Qt.vector2d(gg.fp.x - gg.pad - gg.gx.srcRect.x,
                                                         gg.fp.y - gg.pad - gg.gx.srcRect.y)
                property real pad: gg.pad
                property real radius: gg.cornerR
                property real bezel: Math.min(gg.height * 0.36, 26)
                property real thickness: gg.thickness * gg.gx.strength * gg.strengthMul * gg.gx.liquidMul * 1.6
                property real dispersion: 0.06 * gg.gx.strength * gg.strengthMul * gg.gx.liquidMul * 1.3
                property real magnify: 0.05 * gg.gx.strength * gg.strengthMul * gg.gx.liquidMul * 1.6
                property real rim: gg.gx.rim
                property real grain: gg.gx.grain * 0.2
                property real blurPx: 1.5
                property real tintMix: gg.gx.tint * 0.55 * gg.tintMul
                property real saturation: 1.25
                property real dark: gg.gx.dark ? 1 : 0
                property real debug: gg.gx.debug ? 1 : 0
                property real shadowAmt: gg.shadowAmt
                property real flatInner: gg.flatInner
                property real rimTint: gg.gx.rimTint
                property real ringW: gg.gx.ringW
            }
        }
    }
}

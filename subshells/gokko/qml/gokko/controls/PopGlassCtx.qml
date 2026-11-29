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

    id: pg
    required property Item pop
    required property Item frame
    required property var source
    property real fullW: pop.width
    property real fullH: pop.height
    property bool fromCC: false                 // opened from the Control Center: keeps the global blur setting
    readonly property real topBarBlur: 42       // opened from the top bar: the stronger blur of the old version
    property alias ctx: pgc
    readonly property real m: 64 * root.barPopupScale
    ShaderEffectSource {
        id: pgSrc
        sourceItem: pg.source
        hideSource: true
        live: pg.pop.visible
        visible: false
        sourceRect: Qt.rect(pg.pop.x - pg.m, pg.pop.y - pg.m, pg.fullW * root.barPopupScale + 2 * pg.m, pg.fullH * root.barPopupScale + 2 * pg.m)
    }
    MultiEffect {
        id: pgFx
        source: pgSrc
        width: pgSrc.sourceRect.width; height: pgSrc.sourceRect.height
        blurEnabled: true
        blurMax: 64
        blur: Math.min(1.0, (pgc.blur * pgc.blurMul) * 1.4 / 64.0)
        autoPaddingEnabled: false
        visible: false
    }
    ShaderEffectSource {
        id: pgBlur
        sourceItem: pgFx
        live: pg.pop.visible
        visible: false
    }
    GlassCtx { controller: pg.controller;
        id: pgc
        src: pgBlur
        srcRect: pgSrc.sourceRect
        frame: pg.frame
        liquid: root.liquidActive
        shaderUrl: root.glassShaderUrl
        dark: root.effDark
        tint: root.glassOpacity
        strength: root.glassLiquid
        rim: root.glassRim * 0.25
        rimTint: 1
        ringW: 0
        borderTint: root.menuBorderColor
        borderAmount: 1
        whiteEdge: false
        grain: root.glassGrain
        blur: pg.fromCC ? root.glassBlur : pg.topBarBlur
        debug: root.glassDebug
        onFailed: root.glassFailed()
    }
}

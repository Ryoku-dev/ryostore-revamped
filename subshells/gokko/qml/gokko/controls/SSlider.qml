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

MacParts.GlassSlider {
    property var controller
    readonly property var root: controller
    id: control

    required property var t
    fg: t.text
    fillColor: t.accent
    knobColor: "white"
    knobSize: 1.2
    pressGrow: 0.8
    trackColor: t.track
    labelColor: t.text2
    fontFamily: t.fam
    dark: t.dark
    baseColor: t.dark ? "#2B2B2D" : "#FFFFFF"
    glass: root.settingsGlass
    shaderUrl: root.glassShaderUrl
    glassLiquid: root.glassLiquid
    glassRim: root.glassRim
    glassGrain: root.glassGrain
    glassTint: root.glassOpacity
    borderTint: root.bar ? root.bar.menuBorderColor : "#8A9AB5"
    onGlassFailed: root.glassFailed()
}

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

MacParts.GlassSegmented {
    property var controller
    readonly property var root: controller
    id: control

    required property var t
    segWidth: 72
    dark: t.dark
    textColor: t.text
    fontFamily: t.fam
    fontSize: 12
    trackColor: t.ctrl
    pillColor: t.ctrlSel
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

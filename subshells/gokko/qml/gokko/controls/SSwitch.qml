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

MacParts.GlassSwitch {
    property var controller
    readonly property var root: controller
    id: control

    required property var t
    accentColor: "#30D158"
    offColor: t.switchOff
    knobColor: t.dark ? "#DCDDDA" : "white"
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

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

MacParts.GlassSwitch {
    property var controller
    readonly property var root: controller
    id: control

    required property var t
    accentColor: "#30D158"
    offColor: t.switchOff
    dark: t.dark
    baseColor: t.dark ? "#2B2B2D" : "#FFFFFF"
    glass: root.liquidActive
    shaderUrl: root.glassShaderUrl
    glassLiquid: root.glassLiquid
    glassRim: root.glassRim
    glassGrain: root.glassGrain
    glassTint: root.glassOpacity
    borderTint: root.menuBorderColor
    onGlassFailed: root.glassFailed()
}

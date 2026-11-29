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

QtObject {
    property var controller
    readonly property var root: controller
    id: control

    property var src: null                          // the ShaderEffectSource holding the backdrop
    property rect srcRect: Qt.rect(0, 0, 1, 1)      // where that texture sits, in `frame` coordinates
    property Item frame: null                       // coordinate space of srcRect (the popover layer)
    property bool liquid: false
    property url shaderUrl: ""
    property bool dark: true
    property real tint: 0.4
    property real strength: 1.0
    property real blur: 5               // base backdrop blur radius, px (settings slider)
    property real blurMul: 1.0          // scales the backdrop blur radius of every slab in this context
    property real liquidMul: 1.0        // scales refraction / dispersion / magnify of every slab in this context
    property real paneOpacity: 1.0      // <1 lets the compositor blur show through the shader pane
    property real rim: 0.45
    property real rimTint: 0            // 1 = rim + border line take a brighter shade of the glass's own local colour
    property real ringW: 0              // width (px) of the thin border line along the edge, 0 = none
    property color borderTint: "#8A9AB5"   // wallpaper's dominant colour, for the MenuBorder drawn over each slab
    property real borderAmount: 1          // strength of that MenuBorder
    property bool whiteEdge: true       // the light inner ring of the non-liquid pane (off for Spotlight: dark outline only)
    property real grain: 0.03
    property bool debug: false
    signal failed()
}

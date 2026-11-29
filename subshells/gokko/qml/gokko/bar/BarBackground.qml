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

PanelWindow {
    id: barBgWin

    required property var controller
    readonly property var root: controller
    readonly property var bpal: controller.refBpal
    readonly property var ccPal: controller.refCcPal
    readonly property var clock: controller.refClock
    readonly property var macWm: controller.refMacWm
    readonly property var notifHist: controller.refNotifHist
    readonly property var notifToasts: controller.refNotifToasts
    readonly property var pal: controller.refPal
    readonly property var panelPal: controller.refPanelPal
    readonly property var wifiAfter: controller.refWifiAfter
    required property var modelData
    readonly property var view: barBgWin

    screen: barBgWin.modelData
    visible: !(root.nativeBackdrop) && root.barBgOpacity > 0.001
    implicitHeight: root.barHeight
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "macbarbg"
    // Top, not Bottom: on Bottom it sat under the windows, so it only ever blurred the wallpaper — over a
    // window there was nothing behind it to blur. It is declared before the bar itself, so it stacks under it.
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None

    anchors {
        left: true
        right: true
        top: true
    }

    Rectangle {
        readonly property real barTint: root.nativeBackdrop ? Math.max(0.16, root.barBgOpacity) : root.barBgOpacity

        anchors.fill: parent
        color: root.darkMode ? Qt.rgba(0.1, 0.1, 0.11, barTint) : Qt.rgba(1, 1, 1, barTint)
    }

    mask: Region {
    }

    // Native Niri blur stays clipped to the menu-bar strip.
    BackgroundEffect.blurRegion: Region {
        width: root.nativeBackdrop ? barBgWin.width : 0
        height: root.barHeight
    }

}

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
import "../../lib/I18n.js" as I18n
import "../../lib/Fonts.js" as Fonts
import gokko as MacParts

Column {
    required property var controller
    required property var palette
    required property var navigation
    readonly property var root: controller
    readonly property var pal: palette
    readonly property var prefsWindow: navigation
    readonly property var macWm: controller.refMacWm

    spacing: 10

    SLabel {
        controller: prefsWindow.controller
        t: pal
        header: true
        text: I18n.tr("Wallpaper")
    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Ryogami Wallpaper Manager")
            subtitle: I18n.tr("Manage wallpapers, animations and per-monitor settings in Ryogami.")

            SButton {
                controller: prefsWindow.controller
                t: pal
                text: I18n.tr("Open Ryogami")
                onClicked: Quickshell.execDetached(["ryogami", "wallpaper", "ui"])
            }

        }

    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        text: I18n.tr("The Dock, widgets and glass follow Ryogami's current wallpaper automatically.")
    }

}

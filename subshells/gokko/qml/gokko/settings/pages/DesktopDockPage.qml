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
    id: desktopSettingsPage

    required property var controller
    required property var palette
    required property var navigation
    readonly property var root: controller
    readonly property var pal: palette
    readonly property var prefsWindow: navigation
    readonly property var macWm: controller.refMacWm

    spacing: 18

    Component {
        id: dockPage

        DockPage {
            controller: desktopSettingsPage.controller
            palette: desktopSettingsPage.palette
            navigation: desktopSettingsPage.navigation
        }

    }

    Component {
        id: behaviorPage

        BehaviorPage {
            controller: desktopSettingsPage.controller
            palette: desktopSettingsPage.palette
            navigation: desktopSettingsPage.navigation
        }

    }

    Loader {
        width: parent.width
        sourceComponent: dockPage
    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        header: true
        text: I18n.tr("App Switcher (Alt + Tab)")
    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Style")
            subtitle: I18n.tr("Liquid Glass refracts what's behind it, Frosted blurs it, Opaque is a solid panel")

            SSegmented {
                controller: prefsWindow.controller
                t: pal
                model: ["Liquid Glass", "Frosted", "Opaque"]
                segWidth: 92
                current: Math.max(0, ["glass", "frosted", "opaque"].indexOf(root.bar ? root.bar.switcherStyle : "glass"))
                onPicked: (i) => {
                    if (root.bar)
                        root.bar.switcherStyle = ["glass", "frosted", "opaque"][i];

                }
            }

        }

    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        header: true
        text: I18n.tr("Behavior")
    }

    Loader {
        width: parent.width
        sourceComponent: behaviorPage
    }

}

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

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Language")
            subtitle: I18n.tr("Automatic follows the system language")

            SSegmented {
                readonly property var codes: ["auto", "en", "ru"]

                controller: prefsWindow.controller
                t: pal
                model: ["Automatic", "English", "Русский"]
                segWidth: 96
                current: codes.indexOf(root.bar ? root.bar.language : "auto")
                onPicked: (i) => {
                    if (root.bar)
                        root.bar.language = codes[i];

                }
            }

        }

    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        header: true
        text: I18n.tr("Shell")
    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Dock")
            subtitle: I18n.tr("Show the Dock at the bottom of the screen")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.dockEnabled
                onToggled: (v) => {
                    return root.dockEnabled = v;
                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Menu Bar")
            subtitle: I18n.tr("Show the panel at the top of the screen. Control Center and the calendar belong to it; the app launcher is separate.")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.barEnabled : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.barEnabled = v;

                }
            }

        }

    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        text: I18n.tr("If you turn both off, reopen this window with:  qs -c MacShell ipc call settings open")
    }

}

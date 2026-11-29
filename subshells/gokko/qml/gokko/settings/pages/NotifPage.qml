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
            title: I18n.tr("Show notification banners")
            subtitle: I18n.tr("Off = Do Not Disturb: notifications still go to Notification Center, without banners")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? !root.bar.notifDnd : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.notifDnd = !v;

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Play sound for notifications")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.uiSounds : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.uiSounds = v;

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Screenshot notifications")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.screenshotNotify : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.screenshotNotify = v;

                }
            }

        }

    }

    Row {
        spacing: 8

        SButton {
            controller: prefsWindow.controller
            t: pal
            text: I18n.tr("Send Test Notification")
            onClicked: Quickshell.execDetached(["notify-send", "-a", I18n.tr("Settings"), I18n.tr("Test notification"), I18n.tr("Notifications are working")])
        }

        SButton {
            controller: prefsWindow.controller
            t: pal
            text: I18n.tr("Clear Notification Center")
            onClicked: {
                if (root.bar) {
                    root.bar.notifClearAnimated();
                }
            }
        }

    }

}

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
            title: I18n.tr("Automatically hide and show the Dock")
            subtitle: root.hideMode === "smart" ? I18n.tr("Hides only while a tiled window needs the space") : (root.hideMode === "always" ? "Always hidden until the pointer touches the screen edge" : I18n.tr("Always visible and reserves screen space"))

            SSegmented {
                controller: prefsWindow.controller
                t: pal
                model: ["Smart", "Always", "Never"]
                segWidth: 64
                current: root.hideMode === "smart" ? 0 : (root.hideMode === "always" ? 1 : 2)
                onPicked: (i) => {
                    return root.hideMode = ["smart", "always", "never"][i];
                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            visible: root.hideMode !== "never"
            title: I18n.tr("Hide delay")

            SSlider {
                controller: prefsWindow.controller
                t: pal
                from: 0
                to: 1500
                stepSize: 50
                value: root.hideDelay
                leftLabel: I18n.tr("Instant")
                rightLabel: "1.5 s"
                onMoved: (v) => {
                    return root.hideDelay = Math.round(v);
                }
            }

        }

    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Show Dock on")

            SSegmented {
                controller: prefsWindow.controller
                t: pal
                model: ["All Displays", "Primary Only"]
                segWidth: 96
                current: root.monitor === "" ? 0 : 1
                onPicked: (i) => {
                    if (i === 0)
                        root.monitor = "";
                    else if (Quickshell.screens.length > 0)
                        root.monitor = Quickshell.screens[0].name;
                }
            }

        }

    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Show labels")
            subtitle: I18n.tr("Display an app's name when you hover its icon")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.showLabels
                onToggled: (v) => {
                    return root.showLabels = v;
                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Show window previews")
            subtitle: I18n.tr("Open windows appear as live previews next to the Trash, each with its app's icon")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.showThumbs
                onToggled: (v) => {
                    return root.showThumbs = v;
                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Live window capture")
            subtitle: I18n.tr("Capture open windows for the previews. Turn off and the previews show the app icon instead (Liquid Glass is not affected)")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.windowCapture
                onToggled: (v) => {
                    return root.windowCapture = v;
                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Show indicators for open applications")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.showIndicators
                onToggled: (v) => {
                    return root.showIndicators = v;
                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Animate opening applications")
            subtitle: I18n.tr("Icons bounce while an app is launching")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bounceOnLaunch
                onToggled: (v) => {
                    return root.bounceOnLaunch = v;
                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Show Trash in the Dock")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.showTrash
                onToggled: (v) => {
                    return root.showTrash = v;
                }
            }

        }

    }

}

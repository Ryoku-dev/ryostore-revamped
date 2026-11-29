import gokko
import QtQuick
import shell.services as AuditTheme
import shell.barkit as HyperionShape
import QtQuick.Effects
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import "../../lib/I18n.js" as I18n
import "../../lib/Fonts.js" as Fonts
import gokko as MacParts

Column {
    id: batPane

    required property var controller
    required property var palette
    required property var navigation
    readonly property var root: controller
    readonly property var pal: palette
    readonly property var prefsWindow: navigation
    readonly property var macWm: controller.refMacWm
    readonly property var dev: UPower.displayDevice
    readonly property real pct: dev ? Math.round(dev.percentage <= 1 ? dev.percentage * 100 : dev.percentage) : 0
    readonly property bool charging: dev && (dev.state === UPowerDeviceState.Charging || dev.state === UPowerDeviceState.FullyCharged)
    property string profile: ""

    spacing: 10
    Component.onCompleted: ppGet.running = true

    Process {
        id: ppGet

        command: ["powerprofilesctl", "get"]

        stdout: StdioCollector {
            onStreamFinished: batPane.profile = text.trim()
        }

    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Battery Level")
            subtitle: batPane.charging ? I18n.tr("Charging") : (batPane.dev && batPane.dev.timeToEmpty > 0 ? Math.floor(batPane.dev.timeToEmpty / 3600) + " h " + Math.round(batPane.dev.timeToEmpty % 3600 / 60) + I18n.tr(" min remaining") : I18n.tr("On battery"))

            Row {
                spacing: 8

                HyperionShape.StyleRect {
                    width: 120
                    height: 10
                    radius: AuditTheme.Theme.designRadius(5, AuditTheme.Theme.cuts.small)
                    color: pal.track
                    anchors.verticalCenter: parent.verticalCenter

                    HyperionShape.StyleRect {
                        width: parent.width * batPane.pct / 100
                        height: parent.height
                        radius: AuditTheme.Theme.designRadius(5, AuditTheme.Theme.cuts.small)
                        color: batPane.pct <= 20 && !batPane.charging ? AuditTheme.Theme.error : AuditTheme.Theme.primary
                    }

                }

                Text {
                    text: batPane.pct + "%"
                    color: pal.text
                    font.family: root.fontForWeight(Font.Normal, pal.fam)
                    font.pixelSize: 13
                    anchors.verticalCenter: parent.verticalCenter
                }

            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Energy Mode")
            subtitle: I18n.tr("Power profile used by the system")

            SSegmented {
                controller: prefsWindow.controller
                t: pal
                model: ["Low Power", "Automatic", "High Power"]
                segWidth: 84
                current: ["power-saver", "balanced", "performance"].indexOf(batPane.profile)
                onPicked: (i) => {
                    var p = ["power-saver", "balanced", "performance"][i];
                    Quickshell.execDetached(["powerprofilesctl", "set", p]);
                    batPane.profile = p;
                }
            }

        }

    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        header: true
        text: I18n.tr("Game Mode")
    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Game Mode")
            subtitle: I18n.tr("Turns off blur, shadows, animations and Liquid Glass, pauses an animated wallpaper and uses the performance power profile. Everything comes back when it turns off.")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.gamingMode : false
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.gamingMode = v;

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Turn on automatically for fullscreen games")
            subtitle: root.bar && root.bar.gamingAutoActive ? I18n.tr("On now: a game is fullscreen") : I18n.tr("Steam, Sober (Roblox), Minecraft, Lutris, Heroic and Windows games")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.gamingAuto : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.gamingAuto = v;

                }
            }

        }

    }

}

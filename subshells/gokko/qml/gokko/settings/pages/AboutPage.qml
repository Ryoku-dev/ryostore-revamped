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
    id: aboutCol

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

        Item {
            width: parent.width
            height: 176

            Image {
                x: (parent.width - width) / 2
                y: 16
                width: 84
                height: 84
                source: Qt.resolvedUrl("../../assets/macshell-logo.png")
                sourceSize.width: 256
                sourceSize.height: 256
                fillMode: Image.PreserveAspectFit
                smooth: true
                mipmap: true
            }

            Text {
                y: 108
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Gokko"
                color: pal.text
                font.family: root.fontForWeight(Font.DemiBold, pal.fam)
                font.pixelSize: 21
                font.weight: Font.DemiBold
            }

            Text {
                y: 138
                width: parent.width
                horizontalAlignment: Text.AlignHCenter
                text: "Ryoku • Quickshell"
                color: pal.text2
                font.family: root.fontForWeight(Font.Normal, pal.fam)
                font.pixelSize: 12
            }

        }

    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Configuration")

            Text {
                text: "~/.config/ryoku"
                color: pal.text2
                font.family: root.fontForWeight(Font.Normal, pal.fam)
                font.pixelSize: 13
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Open configuration folder")

            SButton {
                controller: prefsWindow.controller
                t: pal
                text: I18n.tr("Open")
                onClicked: Quickshell.execDetached(["xdg-open", Quickshell.env("HOME") + "/.config/ryoku"])
            }

        }

    }

    // ── Ryoku Gokko credits ──

    SLabel {
        controller: prefsWindow.controller
        t: pal
        header: true
        text: I18n.tr("Credits")
    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: "Aethctl"
            subtitle: "Full port of MacShell to Ryoku (Gokko)"
        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: "Feelyourwarmth"
            subtitle: "Liquid Glass improvements and small UI tweaks"
        }

    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: "Upstream"
            subtitle: "MacShell by 0-ss and contributors"

            SButton {
                controller: prefsWindow.controller
                t: pal
                text: "MacShell repository"
                onClicked: Quickshell.execDetached(["xdg-open", "https://github.com/0-ss/MacShell"])
            }

        }

    }

}

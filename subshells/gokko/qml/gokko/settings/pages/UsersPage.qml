import gokko
import QtQuick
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
    required property var controller
    required property var palette
    required property var navigation
    readonly property var root: controller
    readonly property var pal: palette
    readonly property var prefsWindow: navigation
    readonly property var macWm: controller.refMacWm

    spacing: 14

    Item {
        width: parent.width
        height: 120

        Item {
            id: upic

            property int ver: 0

            anchors.horizontalCenter: parent.horizontalCenter
            width: 84
            height: 84

            Item {
                id: upMask

                anchors.fill: parent
                visible: false
                layer.enabled: true

                HyperionShape.StyleRect {
                    anchors.fill: parent
                    radius: width / 2
                    color: "black"
                }

            }

            HyperionShape.StyleRect {
                anchors.fill: parent
                radius: width / 2
                color: pal.ctrl
            }

            Image {
                anchors.fill: parent
                cache: false
                fillMode: Image.PreserveAspectCrop
                sourceSize: Qt.size(200, 200)
                source: "file://" + Quickshell.env("HOME") + "/.face?" + upic.ver
                layer.enabled: true

                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: upMask
                    maskThresholdMin: 0.5
                    maskSpreadAtMin: 1
                }

            }

        }

        Text {
            anchors.top: upic.bottom
            anchors.topMargin: 8
            anchors.horizontalCenter: parent.horizontalCenter
            text: root.userName
            color: pal.text
            font.family: root.fontForWeight(Font.DemiBold, pal.fam)
            font.pixelSize: 17
            font.weight: Font.DemiBold
        }

    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Full name")

            Text {
                text: root.userName
                color: pal.text2
                font.family: root.fontForWeight(Font.Normal, pal.fam)
                font.pixelSize: 13
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Account name")

            Text {
                text: Quickshell.env("USER")
                color: pal.text2
                font.family: root.fontForWeight(Font.Normal, pal.fam)
                font.pixelSize: 13
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Home folder")

            Text {
                text: Quickshell.env("HOME")
                color: pal.text2
                font.family: root.fontForWeight(Font.Normal, pal.fam)
                font.pixelSize: 13
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Picture")
            subtitle: I18n.tr("Used on the lock screen and here")

            SButton {
                controller: prefsWindow.controller
                t: pal
                text: I18n.tr("Change…")
                onClicked: picProc.running = true
            }

        }

    }

    Process {
        id: picProc

        command: ["sh", "-c", "f=$(zenity --file-selection --title='Choose a picture' --file-filter='Images | *.png *.jpg *.jpeg *.webp' 2>/dev/null || kdialog --getopenfilename \"$HOME/Pictures\" 'image/png image/jpeg image/webp' 2>/dev/null); [ -n \"$f\" ] && magick \"$f\" -resize 512x512^ -gravity center -extent 512x512 \"$HOME/.face\" && echo ok"]

        stdout: StdioCollector {
            onStreamFinished: {
                if (text.indexOf("ok") >= 0) {
                    upic.ver++;
                }
            }
        }

    }

}

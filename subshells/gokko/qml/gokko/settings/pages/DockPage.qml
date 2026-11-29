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

    // live preview
    Rectangle {
        id: pv

        readonly property real base: root.iconSize * 0.5
        readonly property var apps: root.items.filter(function(i) {
            return i.kind === "app" && !i.special;
        }).slice(0, 6)

        width: parent.width
        height: 150
        radius: 10
        clip: true
        border.width: 1
        border.color: pal.cardBorder

        Rectangle {
            id: pbar

            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 10 + root.margin * 0.5
            width: prow.width + 16
            height: pv.base + 14
            radius: root.cornerRadius * 0.6
            color: root.dockDark ? Qt.rgba(0.1, 0.1, 0.11, root.glassOpacity) : Qt.rgba(1, 1, 1, root.glassOpacity * 0.55)
            border.width: 1
            border.color: root.dockDark ? Qt.rgba(1, 1, 1, 0.18) : Qt.rgba(1, 1, 1, 0.45)
        }

        Row {
            id: prow

            anchors.horizontalCenter: pbar.horizontalCenter
            anchors.bottom: pbar.bottom
            anchors.bottomMargin: 7
            spacing: root.spacing * 0.5

            Repeater {
                model: pv.apps

                delegate: Item {
                    id: pi

                    required property var modelData
                    required property int index
                    readonly property int mid: Math.min(2, pv.apps.length - 1)
                    readonly property int d: Math.abs(index - mid)
                    readonly property real f: d === 0 ? 1 : (d === 1 ? 0.5 : (d === 2 ? 0.12 : 0))

                    width: pv.base
                    height: pv.base

                    Image {
                        id: pimg

                        anchors.fill: parent
                        visible: false
                        source: root.iconSrc(pi.modelData.icon)
                        sourceSize: Qt.size(96, 96)
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                    }

                    MultiEffect {
                        anchors.fill: pimg
                        source: pimg
                        saturation: root.iconTint ? -0.75 * root.iconTintStrength : 0
                        colorization: root.iconTint ? 1 * root.iconTintStrength : 0
                        brightness: root.iconTint ? 0.14 * root.iconTintStrength : 0
                        contrast: root.iconTint ? 0.04 * root.iconTintStrength : 0
                        colorizationColor: root.iconTintColor
                        transformOrigin: Item.Bottom
                        scale: root.magnificationEnabled ? 1 + (root.magnification - 1) * pi.f : 1

                        Behavior on scale {
                            NumberAnimation {
                                duration: 120
                            }

                        }

                    }

                }

            }

        }

        gradient: Gradient {
            GradientStop {
                position: 0
                color: "#4158D0"
            }

            GradientStop {
                position: 0.55
                color: "#9B59D0"
            }

            GradientStop {
                position: 1
                color: "#F3805A"
            }

        }

    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Size")

            SSlider {
                controller: prefsWindow.controller
                t: pal
                from: 32
                to: 128
                stepSize: 1
                value: root.iconSize
                leftLabel: I18n.tr("Small")
                rightLabel: I18n.tr("Large")
                onMoved: (v) => {
                    return root.iconSize = Math.round(v);
                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Magnification")
            subtitle: I18n.tr("Enlarge icons as the pointer moves over them")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.magnificationEnabled
                onToggled: (v) => {
                    return root.magnificationEnabled = v;
                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Magnification amount")
            opacity: root.magnificationEnabled ? 1 : 0.45

            SSlider {
                controller: prefsWindow.controller
                t: pal
                enabled: root.magnificationEnabled
                from: 1.1
                to: 2.5
                stepSize: 0.05
                value: root.magnification
                leftLabel: I18n.tr("Min")
                rightLabel: I18n.tr("Max")
                onMoved: (v) => {
                    return root.magnification = v;
                }
            }

        }

    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        header: true
        text: I18n.tr("Icon Tint")
    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Tint Dock icons")
            subtitle: I18n.tr("Re-colours every icon with one colour. Works with any icon pack.")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.iconTint
                onToggled: (v) => {
                    return root.iconTint = v;
                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Colour")
            opacity: root.iconTint ? 1 : 0.45

            Row {
                spacing: 6

                Repeater {
                    model: root.tintChoices

                    delegate: Rectangle {
                        required property var modelData

                        width: 18
                        height: 18
                        radius: 9
                        color: modelData.c
                        border.width: String(root.iconTintColor).toLowerCase() === modelData.c ? 2 : 1
                        border.color: String(root.iconTintColor).toLowerCase() === modelData.c ? pal.text : pal.cardBorder

                        MouseArea {
                            anchors.fill: parent
                            enabled: root.iconTint
                            onClicked: root.iconTintColor = parent.modelData.c
                        }

                    }

                }

                Rectangle {
                    width: 74
                    height: 22
                    radius: 6
                    color: pal.ctrl
                    border.width: 1
                    border.color: pal.cardBorder

                    TextInput {
                        anchors.fill: parent
                        anchors.leftMargin: 7
                        anchors.rightMargin: 7
                        verticalAlignment: TextInput.AlignVCenter
                        clip: true
                        selectByMouse: true
                        enabled: root.iconTint
                        maximumLength: 7
                        color: pal.text
                        selectionColor: pal.accent
                        font.family: root.fontForWeight(Font.Normal, pal.fam)
                        font.pixelSize: 12
                        text: root.iconTintColor
                        onEditingFinished: {
                            if (/^#[0-9a-fA-F]{6}$/.test(text))
                                root.iconTintColor = text.toLowerCase();
                            else
                                text = root.iconTintColor;
                        }
                    }

                }

            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Strength")
            subtitle: I18n.tr("Lower values keep some of the original icon colours")
            opacity: root.iconTint ? 1 : 0.45

            SSlider {
                controller: prefsWindow.controller
                t: pal
                enabled: root.iconTint
                from: 0.1
                to: 1
                stepSize: 0.05
                value: root.iconTintStrength
                leftLabel: I18n.tr("Subtle")
                rightLabel: I18n.tr("Full")
                onMoved: (v) => {
                    return root.iconTintStrength = Math.round(v * 100) / 100;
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
            title: I18n.tr("Icon spacing")

            SSlider {
                controller: prefsWindow.controller
                t: pal
                from: 0
                to: 20
                stepSize: 1
                value: root.spacing
                leftLabel: I18n.tr("Tight")
                rightLabel: I18n.tr("Loose")
                onMoved: (v) => {
                    return root.spacing = Math.round(v);
                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Distance from screen edge")

            SSlider {
                controller: prefsWindow.controller
                t: pal
                from: 0
                to: 40
                stepSize: 1
                value: root.margin
                leftLabel: I18n.tr("Flush")
                rightLabel: I18n.tr("Floating")
                onMoved: (v) => {
                    return root.margin = Math.round(v);
                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Corner radius")

            SSlider {
                controller: prefsWindow.controller
                t: pal
                from: 0
                to: 32
                stepSize: 1
                value: root.cornerRadius
                leftLabel: I18n.tr("Square")
                rightLabel: I18n.tr("Round")
                onMoved: (v) => {
                    return root.cornerRadius = Math.round(v);
                }
            }

        }

    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        text: I18n.tr("Changes apply to the Dock immediately.")
    }

}

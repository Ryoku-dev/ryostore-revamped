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
            title: I18n.tr("Appearance")
            subtitle: I18n.tr("Light, Dark, or Auto for everything: Dock, Menu Bar, menus, Spotlight, Settings and About. The Control Center tile and the Dark Mode menu item use this same setting.")

            Row {
                spacing: 14

                SThemeTile {
                    controller: prefsWindow.controller
                    t: pal
                    label: I18n.tr("Light")
                    dark: false
                    selected: root.appearanceMode === "light"
                    onClicked: root.setAppearance("light")
                }

                SThemeTile {
                    controller: prefsWindow.controller
                    t: pal
                    label: I18n.tr("Dark")
                    dark: true
                    selected: root.appearanceMode === "dark"
                    onClicked: root.setAppearance("dark")
                }

                SThemeTile {
                    controller: prefsWindow.controller
                    t: pal
                    label: I18n.tr("Auto")
                    split: true
                    selected: root.appearanceMode === "auto"
                    onClicked: root.setAppearance("auto")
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
            title: I18n.tr("Accent color")
            subtitle: I18n.tr("Highlights in the Dock menu and this window")

            Row {
                spacing: 6

                Repeater {
                    model: root.accentChoices

                    delegate: Item {
                        id: sw

                        required property var modelData
                        readonly property bool sel: String(root.accent).toLowerCase() === modelData.c.toLowerCase()

                        width: 26
                        height: 26

                        Rectangle {
                            x: 4
                            y: 4
                            width: 18
                            height: 18
                            radius: 9
                            color: sw.modelData.c
                            border.width: 1
                            border.color: Qt.rgba(0, 0, 0, 0.18)
                        }
                        // selection ring: same centre as the dot, whole pixels only

                        Rectangle {
                            x: 0
                            y: 0
                            visible: sw.sel
                            width: 26
                            height: 26
                            radius: 13
                            color: "transparent"
                            border.width: 2
                            border.color: pal.text3
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: root.setLook("accent", sw.modelData.c)
                        }

                    }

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
            title: I18n.tr("Dock style")
            subtitle: root.dockStyle === "liquid" && root.glassState === "failed" ? I18n.tr("Liquid Glass couldn't start (install qt6-shadertools) – using Normal Blur") : (root.dockStyle === "liquid" && root.glassState === "building" ? I18n.tr("Preparing the Liquid Glass shader…") : I18n.tr("Blur of the desktop, or refracting Liquid Glass"))

            SSegmented {
                controller: prefsWindow.controller
                t: pal
                model: ["Normal Blur", "Apple Liquid Glass"]
                segWidth: 128
                current: root.dockStyle === "liquid" ? 1 : 0
                onPicked: (i) => {
                    return root.dockStyle = (i === 1 ? "liquid" : "blur");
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
            title: I18n.tr("Translucency")
            subtitle: root.dockStyle === "liquid" ? I18n.tr("How much tint the glass adds over the refraction") : I18n.tr("How frosted the Dock's glass looks")

            SSlider {
                controller: prefsWindow.controller
                t: pal
                from: 0
                to: 0.85
                stepSize: 0.01
                value: root.glassOpacity
                leftLabel: I18n.tr("Clear")
                rightLabel: I18n.tr("Frosted")
                onMoved: (v) => {
                    return root.setLook("glassOpacity", v);
                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            visible: root.dockStyle === "liquid"
            title: I18n.tr("Blur")
            subtitle: I18n.tr("How strongly the glass blurs what's behind it")

            SSlider {
                controller: prefsWindow.controller
                t: pal
                from: 0
                to: 80
                stepSize: 1
                value: root.glassBlur
                leftLabel: I18n.tr("Sharp")
                rightLabel: I18n.tr("Very blurry")
                onMoved: (v) => {
                    return root.setLook("glassBlur", Math.round(v));
                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            visible: root.dockStyle === "liquid"
            title: I18n.tr("Liquid strength")
            subtitle: I18n.tr("Refraction, magnification and colour fringing of the glass")

            SSlider {
                controller: prefsWindow.controller
                t: pal
                from: 0.5
                to: 2.5
                stepSize: 0.05
                value: root.glassLiquid
                leftLabel: I18n.tr("Subtle")
                rightLabel: I18n.tr("Very liquid")
                onMoved: (v) => {
                    return root.setLook("glassLiquid", v);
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
            title: I18n.tr("Font")
            subtitle: I18n.tr("Used for labels and menus")

            SSegmented {
                controller: prefsWindow.controller
                t: pal
                model: ["Open Runde", "Noto Sans", "System"]
                segWidth: 76
                current: root.fontFamily === "Open Runde" ? 0 : (root.fontFamily === "Noto Sans" ? 1 : 2)
                onPicked: (i) => {
                    return root.setLook("fontFamily", ["Open Runde", "Noto Sans", "sans-serif"][i]);
                }
            }

        }

    }

    SCard {
        controller: prefsWindow.controller
        t: pal
        visible: root.dockStyle === "liquid"

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Real-time glass")
            subtitle: I18n.tr("Windows behind the Dock stream live (every frame); workspace switches, new windows and wallpaper changes show through at once")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.glassLive
                onToggled: (v) => {
                    return root.glassLive = v;
                }
            }

        }

    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        text: root.dockStyle === "liquid" ? I18n.tr("Liquid Glass refracts the wallpaper and windows behind the Dock in real time. Corner radius also shapes the glass.") : I18n.tr("The blur behind the Dock comes from your Hyprland layer rule; translucency only controls the tint.")
    }

}

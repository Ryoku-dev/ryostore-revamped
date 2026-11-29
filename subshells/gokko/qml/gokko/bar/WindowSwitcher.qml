import gokko
import QtQuick
import shell.services as AuditTheme
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.UPower
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import Quickshell.Services.Notifications
import shell.barkit as BarKit
import "../lib/EmojiData.js" as EmojiData
import "../lib/I18n.js" as I18n
import "../lib/Fonts.js" as Fonts
import gokko as MacParts

PanelWindow {
    id: swWin

    required property var modelData
    required property var controller
    readonly property var root: controller
    readonly property var bpal: controller.refBpal
    readonly property var ccPal: controller.refCcPal
    readonly property var clock: controller.refClock
    readonly property var macWm: controller.refMacWm
    readonly property var notifHist: controller.refNotifHist
    readonly property var notifToasts: controller.refNotifToasts
    readonly property var pal: controller.refPal
    readonly property var panelPal: controller.refPanelPal
    readonly property var wifiAfter: controller.refWifiAfter
    readonly property var view: swWin
    property bool activeOutput: false
    required property Component backdropComponent

    screen: swWin.modelData
    visible: ((root.swOpen && swWin.activeOutput) || swPanel.opacity > 0)
    onVisibleChanged: root.popCount += (visible ? 1 : -1) // keeps the window-geometry poller running while it is open
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "macswitch"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: (root.swOpen && swWin.activeOutput) ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    anchors {
        left: true
        right: true
        top: true
        bottom: true
    }

    Item {
        id: swRoot

        anchors.fill: parent
        focus: true
        // releasing ALT switches to the selected app; TAB / SHIFT+TAB / arrows cycle; ESC cancels
        Keys.onPressed: (event) => {
            if (event.key === Qt.Key_Tab || event.key === Qt.Key_Right) {
                root.swNext(1);
                event.accepted = true;
            } else if (event.key === Qt.Key_Backtab || event.key === Qt.Key_Left) {
                root.swNext(-1);
                event.accepted = true;
            } else if (event.key === Qt.Key_Escape) {
                root.swCancel();
                event.accepted = true;
            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                root.swCommit();
                event.accepted = true;
            }
        }
        Keys.onReleased: (event) => {
            if (event.key === Qt.Key_Alt && !event.isAutoRepeat) {
                root.swCommit();
                event.accepted = true;
            }
        }

        Loader {
            id: swBackdrop

            active: root.liquidActive // stays loaded (warm) so the window opens on ready-made frames
            sourceComponent: swWin.backdropComponent
            onLoaded: {
                item.hostShown = Qt.binding(function() {
                    return swWin.visible;
                });
                item.region = Qt.binding(function() {
                    return Qt.rect(swPanel.x - 96, swPanel.y - 96, swPanel.width + 192, swPanel.height + 192);
                });
            }
        }
        // click outside cancels

        MouseArea {
            anchors.fill: parent
            onPressed: root.swCancel()
        }

        Item {
            id: swPanel

            readonly property int n: root.swApps.length
            readonly property real cw: Math.min(92, (swRoot.width - 160) / Math.max(n, 1))
            readonly property real ico: Math.round(cw * 0.7)
            readonly property real pad: 14
            readonly property real cellH: Math.round(cw * 0.8)
            readonly property real padY: 9
            // opens with motion + blur: grows from 92 % while coming into focus; closes quicker
            readonly property bool shown: root.swOpen && swWin.activeOutput
            property real soft: shown ? 0 : 1
            readonly property string style: root.switcherStyle

            z: 10
            width: n * cw + 2 * pad
            height: padY + cellH + 25
            x: Math.round((swRoot.width - width) / 2)
            y: Math.round(swRoot.height * 0.42 - height / 2)
            opacity: shown ? 1 : 0
            visible: opacity > 0
            scale: shown ? 1 : 0.92
            transformOrigin: Item.Center
            layer.enabled: soft > 0.01

            LGlass {
                controller: view.controller
                anchors.fill: parent
                visible: swPanel.style !== "opaque"
                backdrop: swBackdrop.item
                shaderUrl: root.glassShaderUrl
                liquid: root.liquidActive
                dark: root.effDark
                bx: swPanel.x
                by: swPanel.y
                cornerR: 26
                // frosted: the same glass with no refraction, a heavier blur and more tint
                tint: swPanel.style === "frosted" ? Math.max(0.5, root.glassOpacity) : root.glassOpacity
                thickness: swPanel.style === "frosted" ? 6 : 20
                strength: swPanel.style === "frosted" ? 0 : 0.75 * root.glassLiquid
                rim: swPanel.style === "frosted" ? 0.15 : root.glassRim
                grain: root.glassGrain
                blur: swPanel.style === "frosted" ? 30 : root.switcherBlur
                debug: root.glassDebug
                onShaderError: root.glassFailed()
                rimTint: 1
                ringW: 1.4
            }

            MacParts.MenuBorder {
                z: 2
                anchors.fill: parent
                visible: swPanel.style !== "opaque"
                cornerR: 26
                dark: root.effDark
                tint: root.menuBorderColor
            }

            BarKit.StyleRect {
                anchors.fill: parent
                visible: swPanel.style === "opaque"
                radius: AuditTheme.Theme.designRadius(26, AuditTheme.Theme.cuts.large)
                color: AuditTheme.Theme.surfaceContainer
                border.width: 1
                border.color: AuditTheme.Theme.outlineVariant
                layer.enabled: true

                layer.effect: MultiEffect {
                    shadowEnabled: true
                    shadowBlur: 1
                    shadowOpacity: 0.35
                    shadowVerticalOffset: 8
                }

            }

            // selection highlight (slides between apps)
            BarKit.StyleRect {
                visible: swPanel.n > 0
                x: swPanel.pad + root.swIndex * swPanel.cw
                y: swPanel.padY
                width: swPanel.cw
                height: swPanel.cellH
                radius: AuditTheme.Theme.designRadius(17, AuditTheme.Theme.cuts.mid)
                color: AuditTheme.Theme.surfaceContainerHigh
                border.width: 1
                border.color: AuditTheme.Theme.outlineVariant

                Behavior on x {
                    NumberAnimation {
                        duration: 320
                        easing.type: Easing.OutQuint
                    }

                }

            }

            Repeater {
                model: root.swApps

                delegate: Item {
                    id: swCell

                    required property int index
                    required property var modelData

                    x: swPanel.pad + index * swPanel.cw
                    y: swPanel.padY
                    width: swPanel.cw
                    height: swPanel.cellH

                    Image {
                        anchors.centerIn: parent
                        width: swPanel.ico
                        height: swPanel.ico
                        source: root.swIcon(swCell.modelData)
                        sourceSize.width: 128
                        sourceSize.height: 128
                        fillMode: Image.PreserveAspectFit
                        smooth: true
                        mipmap: true
                        asynchronous: true
                    }

                    MouseArea {
                        anchors.fill: parent
                        hoverEnabled: true
                        onPositionChanged: root.swIndex = swCell.index // only on real mouse movement, so TAB keeps control
                        onClicked: {
                            root.swIndex = swCell.index;
                            root.swCommit();
                        }
                    }

                }

            }
            // name of the selected app, under its icon

            // the name blur-morphs into the next app's while it glides under the new icon
            // (a fixed-width box centred on the new icon: it starts moving the instant the selection changes, so the
            //  name glides and morphs at the same time — its position never waits on the morphing text's width)
            TextMetrics {
                id: swNameM

                font.family: root.fontForWeight(Font.Medium, pal.fam)
                font.pixelSize: 13
                font.weight: Font.Medium
                text: swName.text
            }

            Item {
                id: swNameBox

                readonly property real cx: swPanel.pad + root.swIndex * swPanel.cw + swPanel.cw / 2
                readonly property real tw: Math.min(swNameM.advanceWidth, swPanel.width - 20)
                // keep the whole name inside the panel
                readonly property real cxc: Math.max(10 + tw / 2, Math.min(swPanel.width - 10 - tw / 2, cx))

                visible: swPanel.n > 0
                width: 260
                height: swName.implicitHeight
                x: cxc - width / 2
                y: swPanel.padY + swPanel.cellH + 3

                MacParts.MorphText {
                    id: swName

                    width: parent.width
                    text: root.swApps.length > root.swIndex ? root.swApps[root.swIndex].name : ""
                    color: swPanel.style === "opaque" ? AuditTheme.Theme.onSurface : pal.fg
                    font.family: root.fontForWeight(Font.Medium, pal.fam)
                    font.pixelSize: 13
                    font.weight: Font.Medium
                    horizontalAlignment: Text.AlignHCenter
                    animateWidth: false
                    duration: 320
                }

                Behavior on x {
                    NumberAnimation {
                        duration: 320
                        easing.type: Easing.OutQuint
                    }

                }

            }

            Behavior on opacity {
                NumberAnimation {
                    duration: swPanel.shown ? 220 : 160
                    easing.type: Easing.OutCubic
                }

            }

            Behavior on scale {
                NumberAnimation {
                    duration: swPanel.shown ? 420 : 200
                    easing.type: Easing.OutQuint
                }

            }

            Behavior on soft {
                NumberAnimation {
                    duration: swPanel.shown ? 300 : 160
                    easing.type: Easing.OutCubic
                }

            }

            layer.effect: MultiEffect {
                blurEnabled: true
                blurMax: 32
                blur: swPanel.soft * 0.8
                autoPaddingEnabled: true
            }

        }

    }

}

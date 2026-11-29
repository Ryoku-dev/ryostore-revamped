import gokko
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.UPower
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import Quickshell.Services.Notifications
import shell.services as Shell
import shell.barkit as BarKit
import "../lib/EmojiData.js" as EmojiData
import "../lib/I18n.js" as I18n
import "../lib/Fonts.js" as Fonts
import gokko as MacParts

Scope {
    id: view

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

    Variants {
        model: (!root.launcherOnly && root.shotOpen) ? Quickshell.screens : []

        PanelWindow {
            id: shw

            required property var modelData
            readonly property url snap: "file://" + root.shotTmp + "/macshot-" + root.shotId + "-" + modelData.name + ".ppm"
            readonly property real k: frozen.implicitWidth > 0 ? frozen.implicitWidth / width : 1 // snapshot pixels per logical pixel
            property real ax: 0
            property real ay: 0
            property real px: 0
            property real py: 0
            property real selX: 0
            property real selY: 0
            property real selW: 0
            property real selH: 0
            property bool dragging: false
            property bool grabbing: false
            readonly property bool hasSel: selW > 1 && selH > 1

            function capture(x, y, w, h) {
                if (grabbing)
                    return ;

                grabbing = true;
                selX = Math.round(x);
                selY = Math.round(y);
                selW = Math.round(w);
                selH = Math.round(h);
                grabTimer.restart();
            }

            screen: modelData
            color: "transparent"
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.namespace: "macshot"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive

            anchors {
                left: true
                right: true
                top: true
                bottom: true
            }

            Timer {
                id: grabTimer

                interval: 40 // let the cut-out settle at its final size before it is grabbed
                onTriggered: {
                    var out = root.shotTmp + "/macshot-out-" + Date.now() + ".png";
                    var kk = shw.k;
                    var ok = cut.grabToImage(function(res) {
                        var saved = res.saveToFile(out);
                        root.shotClose();
                        if (saved)
                            root.shotFinish("@", out);

                    }, Qt.size(Math.max(1, Math.round(shw.selW * kk)), Math.max(1, Math.round(shw.selH * kk))));
                    if (!ok)
                        root.shotClose();

                }
            }

            Item {
                id: sroot

                anchors.fill: parent
                focus: true
                Component.onCompleted: forceActiveFocus()
                Keys.onPressed: (event) => {
                    if (event.key === Qt.Key_Escape) {
                        root.shotClose();
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter || event.key === Qt.Key_Space) {
                        shw.capture(0, 0, shw.width, shw.height);
                        event.accepted = true;
                    }
                }

                Image {
                    id: frozen

                    anchors.fill: parent
                    source: shw.snap
                    fillMode: Image.Stretch
                    smooth: true
                }

                Rectangle {
                    anchors.fill: parent
                    color: "black"
                    opacity: 0.42
                }

                // the selected area, undimmed. This item is what gets cropped, so nothing else may be drawn inside it
                Item {
                    id: cut

                    visible: shw.hasSel
                    x: shw.selX
                    y: shw.selY
                    width: shw.selW
                    height: shw.selH
                    clip: true

                    Image {
                        x: -cut.x
                        y: -cut.y
                        width: shw.width
                        height: shw.height
                        source: shw.snap
                        fillMode: Image.Stretch
                        smooth: true
                    }

                }

                Rectangle {
                    visible: shw.hasSel && !shw.grabbing
                    x: cut.x - 1
                    y: cut.y - 1
                    width: cut.width + 2
                    height: cut.height + 2
                    color: "transparent"
                    border.width: 1.5
                    border.color: "white"
                }

                // size badge follows the pointer while selecting
                BarKit.StyleRect {
                    visible: shw.hasSel && !shw.grabbing
                    x: Math.max(8, Math.min(shw.width - width - 8, shw.px + 14))
                    y: Math.max(8, Math.min(shw.height - height - 8, shw.py + 18))
                    width: sizeTxt.implicitWidth + 18
                    height: 24
                    radius: Shell.Theme.designRadius(12, Shell.Theme.cuts.small)
                    color: Qt.rgba(0, 0, 0, 0.72)

                    Text {
                        id: sizeTxt

                        anchors.centerIn: parent
                        text: Math.round(shw.selW * shw.k) + " \u00D7 " + Math.round(shw.selH * shw.k)
                        color: "white"
                        font.family: root.fontForWeight(Font.Medium, root.fontFamily)
                        font.pixelSize: 12
                        font.weight: Font.Medium
                    }

                }

                BarKit.StyleRect {
                    visible: !shw.hasSel && !shw.grabbing
                    anchors.horizontalCenter: parent.horizontalCenter
                    y: 56
                    width: hintTxt.implicitWidth + 28
                    height: 32
                    radius: Shell.Theme.designRadius(16, Shell.Theme.cuts.mid)
                    color: Qt.rgba(0, 0, 0, 0.72)

                    Text {
                        id: hintTxt

                        anchors.centerIn: parent
                        text: I18n.tr("Drag to select an area   \u2022   Return: whole screen   \u2022   Esc: cancel")
                        color: "white"
                        font.family: root.fontForWeight(Font.Normal, root.fontFamily)
                        font.pixelSize: 13
                    }

                }

                MouseArea {
                    anchors.fill: parent
                    hoverEnabled: true
                    acceptedButtons: Qt.LeftButton | Qt.RightButton
                    cursorShape: Qt.CrossCursor
                    onPressed: (m) => {
                        if (m.button === Qt.RightButton) {
                            root.shotClose();
                            return ;
                        }
                        if (shw.grabbing)
                            return ;

                        shw.dragging = true;
                        shw.ax = m.x;
                        shw.ay = m.y;
                        shw.px = m.x;
                        shw.py = m.y;
                        shw.selX = m.x;
                        shw.selY = m.y;
                        shw.selW = 0;
                        shw.selH = 0;
                    }
                    onPositionChanged: (m) => {
                        shw.px = m.x;
                        shw.py = m.y;
                        if (!shw.dragging)
                            return ;

                        var x2 = Math.max(0, Math.min(shw.width, m.x)), y2 = Math.max(0, Math.min(shw.height, m.y));
                        shw.selX = Math.min(shw.ax, x2);
                        shw.selY = Math.min(shw.ay, y2);
                        shw.selW = Math.abs(x2 - shw.ax);
                        shw.selH = Math.abs(y2 - shw.ay);
                    }
                    onReleased: (m) => {
                        if (!shw.dragging)
                            return ;

                        shw.dragging = false;
                        if (shw.selW >= 4 && shw.selH >= 4) {
                            shw.capture(shw.selX, shw.selY, shw.selW, shw.selH);
                        } else {
                            shw.selW = 0;
                            shw.selH = 0;
                        }
                    }
                }

                NumberAnimation on opacity {
                    from: 0
                    to: 1
                    duration: 120
                }

            }

        }

    }

}

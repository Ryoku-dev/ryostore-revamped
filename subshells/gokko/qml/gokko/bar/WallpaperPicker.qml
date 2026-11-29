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

PanelWindow {
    id: wpWin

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
    readonly property var view: wpWin
    property bool activeOutput: false
    required property Component backdropComponent

    screen: wpWin.modelData
    visible: ((root.wpOpen && wpWin.activeOutput) || wpPanel.opacity > 0)
    onVisibleChanged: root.popCount += (visible ? 1 : -1) // keeps the window-geometry poller running while it is open
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "macwall"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: (root.wpOpen && wpWin.activeOutput) ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    anchors {
        left: true
        right: true
        top: true
        bottom: true
    }

    Item {
        id: wpRoot

        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: (event) => {
            if (root.wpQuery !== "")
                root.wpQuery = "";
            else
                root.wpOpen = false;
            event.accepted = true;
        }

        Connections {
            function onWpOpenChanged() {
                if (root.wpOpen) {
                    root.wpQuery = "";
                    wpGrid.currentIndex = 0;
                    wpGrid.forceActiveFocus();
                }
            }

            function onWpQueryChanged() {
                if (wpSearch.text !== root.wpQuery)
                    wpSearch.text = root.wpQuery;

                wpGrid.currentIndex = 0;
                wpGrid.positionViewAtBeginning();
            }

            target: root
        }

        Loader {
            id: wpBackdrop

            active: root.liquidActive // stays loaded (warm) so the window opens on ready-made frames
            sourceComponent: wpWin.backdropComponent
            onLoaded: {
                item.hostShown = Qt.binding(function() {
                    return wpWin.visible;
                });
                item.region = Qt.binding(function() {
                    return Qt.rect(wpPanel.x - 96, wpPanel.y - 96, wpPanel.width + 192, wpPanel.height + 192);
                });
            }
        }
        // click outside closes

        MouseArea {
            anchors.fill: parent
            onPressed: root.wpOpen = false
        }

        Item {
            id: wpPanel

            z: 10
            width: Math.min(980, wpRoot.width - 120)
            height: Math.min(640, wpRoot.height - 160)
            x: Math.round((wpRoot.width - width) / 2)
            y: Math.round((wpRoot.height - height) / 2)
            opacity: (root.wpOpen && wpWin.activeOutput) ? 1 : 0
            visible: opacity > 0
            scale: (root.wpOpen && wpWin.activeOutput) ? 1 : 0.96
            transformOrigin: Item.Center

            LGlass {
                controller: view.controller
                anchors.fill: parent
                backdrop: wpBackdrop.item
                shaderUrl: root.glassShaderUrl
                liquid: root.liquidActive
                dark: root.effDark
                bx: wpPanel.x
                by: wpPanel.y
                cornerR: 28
                tint: root.glassOpacity
                thickness: 22
                strength: 0.75 * root.glassLiquid
                rim: root.glassRim
                grain: root.glassGrain
                blur: root.wpBlur
                debug: root.glassDebug
                onShaderError: root.glassFailed()
                rimTint: 1
                ringW: 1.4
            }

            MacParts.MenuBorder {
                z: 2
                anchors.fill: parent
                cornerR: 28
                dark: root.effDark
                tint: root.menuBorderColor
            }

            // ── header: title, folder path, Choose… ──
            Item {
                id: wpHead

                x: 22
                y: 14
                width: parent.width - 44
                height: 34

                Text {
                    id: wpTitle

                    anchors.verticalCenter: parent.verticalCenter
                    text: I18n.tr("Wallpapers")
                    color: pal.fg
                    font.family: root.fontForWeight(Font.DemiBold, pal.fam)
                    font.pixelSize: 15
                    font.weight: Font.DemiBold
                }

                BarKit.StyleRect {
                    id: wpChoose

                    anchors.right: parent.right
                    anchors.verticalCenter: parent.verticalCenter
                    width: 84
                    height: 30
                    radius: Shell.Theme.designRadius(10, Shell.Theme.cuts.small)
                    color: wpChooseMa.containsMouse ? pal.btnHover : pal.btnOff

                    Text {
                        anchors.centerIn: parent
                        text: I18n.tr("Choose\u2026")
                        color: pal.fg
                        font.family: root.fontForWeight(Font.Medium, pal.fam)
                        font.pixelSize: 12
                        font.weight: Font.Medium
                    }

                    MouseArea {
                        id: wpChooseMa

                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: root.wpPickFolder()
                    }

                }

                BarKit.StyleRect {
                    anchors.left: wpTitle.right
                    anchors.leftMargin: 18
                    anchors.right: wpChoose.left
                    anchors.rightMargin: 10
                    anchors.verticalCenter: parent.verticalCenter
                    height: 30
                    radius: Shell.Theme.designRadius(10, Shell.Theme.cuts.small)
                    color: pal.tile
                    border.width: 1
                    border.color: dirInput.activeFocus ? pal.accent : pal.tileBorder

                    TextInput {
                        id: dirInput

                        anchors.fill: parent
                        anchors.leftMargin: 10
                        anchors.rightMargin: 10
                        verticalAlignment: TextInput.AlignVCenter
                        clip: true
                        selectByMouse: true
                        color: pal.fg
                        selectionColor: pal.accent
                        font.family: root.fontForWeight(Font.Normal, pal.fam)
                        font.pixelSize: 12
                        text: root.wpDirEff
                        onAccepted: {
                            root.wpSetDir(text);
                            wpGrid.forceActiveFocus();
                        }

                        Connections {
                            function onWpDirEffChanged() {
                                dirInput.text = root.wpDirEff;
                            }

                            target: root
                        }

                    }

                }

            }

            // ── search + status ──
            BarKit.StyleRect {
                id: wpSearchBox

                x: 22
                y: 54
                width: Math.min(260, parent.width * 0.4)
                height: 28
                radius: Shell.Theme.designRadius(10, Shell.Theme.cuts.small)
                color: pal.tile
                border.width: 1
                border.color: wpSearch.activeFocus ? pal.accent : pal.tileBorder

                Glyph {
                    controller: view.controller
                    x: 9
                    anchors.verticalCenter: parent.verticalCenter
                    width: 13
                    height: 13
                    kind: "search"
                    color: pal.fg2
                }

                TextInput {
                    id: wpSearch

                    anchors.fill: parent
                    anchors.leftMargin: 30
                    anchors.rightMargin: 26
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    selectByMouse: true
                    color: pal.fg
                    selectionColor: pal.accent
                    font.family: root.fontForWeight(Font.Normal, pal.fam)
                    font.pixelSize: 12
                    onTextChanged: {
                        if (root.wpQuery !== text) {
                            root.wpQuery = text;
                        }
                    }
                    Keys.onDownPressed: wpGrid.forceActiveFocus()
                    Keys.onReturnPressed: {
                        if (root.wpShown.length > 0) {
                            root.wpApply(root.wpShown[Math.max(0, wpGrid.currentIndex)].path);
                            root.wpOpen = false;
                        }
                    }

                    Text {
                        visible: wpSearch.text === "" && !wpSearch.activeFocus
                        anchors.verticalCenter: parent.verticalCenter
                        text: I18n.tr("Search")
                        color: pal.fg3
                        font.family: root.fontForWeight(Font.Normal, pal.fam)
                        font.pixelSize: 12
                    }

                }

                BarKit.StyleRect {
                    visible: root.wpQuery !== ""
                    anchors.right: parent.right
                    anchors.rightMargin: 6
                    anchors.verticalCenter: parent.verticalCenter
                    width: 16
                    height: 16
                    radius: Shell.Theme.designRadius(8, Shell.Theme.cuts.small)
                    color: pal.btnOff

                    Text {
                        anchors.centerIn: parent
                        text: "\u00d7"
                        color: pal.fg
                        font.family: Fonts.forWeight(Font.Normal, pal.fam)
                        font.pixelSize: 12
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            root.wpQuery = "";
                            wpGrid.forceActiveFocus();
                        }
                    }

                }

            }

            Text {
                id: wpSub

                anchors.left: wpSearchBox.right
                anchors.leftMargin: 14
                anchors.right: parent.right
                anchors.rightMargin: 22
                y: 54
                height: 28
                verticalAlignment: Text.AlignVCenter
                elide: Text.ElideRight
                text: root.wpStatus !== "" ? root.wpStatus : (root.wpShown.length + (root.wpShown.length === 1 ? " image" : " images") + ((root.wallpaperFavs || []).length > 0 ? "  \u00b7  \u2605 first" : "") + "  \u00b7  Type to search, Enter apply, Space favourite")
                color: pal.fg3
                font.family: root.fontForWeight(Font.Normal, pal.fam)
                font.pixelSize: 11
            }

            // ── grid ──
            GridView {
                id: wpGrid

                readonly property int cols: Math.max(2, Math.floor(width / 210))

                x: 16
                y: 94
                width: parent.width - 38
                height: parent.height - 94 - 14
                clip: true
                cellWidth: Math.floor(width / cols)
                cellHeight: Math.round(cellWidth * 0.64)
                model: root.wpShown
                currentIndex: 0
                keyNavigationEnabled: true
                highlightMoveDuration: 0
                Keys.onPressed: (event) => {
                    var ok = currentIndex >= 0 && currentIndex < root.wpShown.length;
                    if ((event.key === Qt.Key_Return || event.key === Qt.Key_Enter) && ok) {
                        root.wpApply(root.wpShown[currentIndex].path);
                        root.wpOpen = false;
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Space && ok) {
                        root.wpToggleFav(root.wpShown[currentIndex].path);
                        event.accepted = true;
                    } else if (event.key === Qt.Key_Slash || (event.text.length === 1 && event.text > " " && event.text !== "\u007f" && !(event.modifiers & (Qt.ControlModifier | Qt.AltModifier | Qt.MetaModifier)))) {
                        // typing anywhere starts a search
                        wpSearch.forceActiveFocus();
                        if (event.key !== Qt.Key_Slash)
                            root.wpQuery += event.text;

                        wpSearch.cursorPosition = wpSearch.length;
                        event.accepted = true;
                    }
                }

                delegate: Item {
                    id: wc

                    required property int index
                    required property var modelData
                    readonly property bool sel: wpGrid.currentIndex === index
                    readonly property bool cur: modelData.video ? root.wallpaperVideo === modelData.path : (root.wallpaperVideo === "" && root.wallpaperPath === modelData.path)

                    width: wpGrid.cellWidth
                    height: wpGrid.cellHeight

                    Item {
                        id: wcBox

                        anchors.fill: parent
                        anchors.margins: 5

                        Item {
                            id: wcMask

                            anchors.fill: parent
                            visible: false
                            layer.enabled: true
                            layer.smooth: true

                            BarKit.StyleRect {
                                anchors.fill: parent
                                radius: Shell.Theme.designRadius(12, Shell.Theme.cuts.small)
                                color: "black"
                            }

                        }

                        Item {
                            anchors.fill: parent
                            layer.enabled: true
                            layer.smooth: true

                            Rectangle {
                                anchors.fill: parent
                                color: pal.btnOff
                            }

                            Image {
                                anchors.fill: parent
                                source: root.fileUrl(wc.modelData.video ? wc.modelData.thumb : wc.modelData.path)
                                sourceSize.width: 420
                                fillMode: Image.PreserveAspectCrop
                                asynchronous: true
                                cache: true
                                smooth: true
                            }

                            Rectangle {
                                anchors.left: parent.left
                                anchors.right: parent.right
                                anchors.bottom: parent.bottom
                                height: 26
                                color: Qt.rgba(0, 0, 0, 0.5)
                                opacity: (wc.sel || wcMa.containsMouse) ? 1 : 0

                                Text {
                                    anchors.fill: parent
                                    anchors.leftMargin: 10
                                    anchors.rightMargin: 36
                                    verticalAlignment: Text.AlignVCenter
                                    elide: Text.ElideRight
                                    text: wc.modelData.name
                                    color: "white"
                                    font.family: root.fontForWeight(Font.Normal, pal.fam)
                                    font.pixelSize: 11
                                }

                                Behavior on opacity {
                                    NumberAnimation {
                                        duration: 120
                                    }

                                }

                            }
                            // animated wallpaper: its looping preview plays while hovered or selected

                            Loader {
                                anchors.fill: parent
                                active: wc.modelData.video && wc.modelData.preview !== "" && (wcMa.containsMouse || wc.sel) && root.wpOpen

                                sourceComponent: AnimatedImage {
                                    source: root.fileUrl(wc.modelData.preview)
                                    fillMode: Image.PreserveAspectCrop
                                    asynchronous: true
                                    cache: false
                                    playing: true
                                }

                            }

                            BarKit.StyleRect {
                                visible: wc.modelData.video
                                x: 8
                                y: 8
                                width: wcBadge.implicitWidth + 14
                                height: 20
                                radius: Shell.Theme.designRadius(10, Shell.Theme.cuts.small)
                                color: Qt.rgba(0, 0, 0, 0.5)

                                Text {
                                    id: wcBadge

                                    anchors.centerIn: parent
                                    text: I18n.tr("\u25B6  Animated")
                                    color: "white"
                                    font.family: root.fontForWeight(Font.DemiBold, pal.fam)
                                    font.pixelSize: 10
                                    font.weight: Font.DemiBold
                                }

                            }

                            layer.effect: MultiEffect {
                                maskEnabled: true
                                maskSource: wcMask
                                maskThresholdMin: 0.5
                                maskSpreadAtMin: 1
                            }

                        }
                        // selection / current-wallpaper ring

                        BarKit.StyleRect {
                            anchors.fill: parent
                            radius: Shell.Theme.designRadius(12, Shell.Theme.cuts.small)
                            color: "transparent"
                            border.width: wc.sel ? 3 : (wc.cur ? 2 : 0)
                            border.color: wc.sel ? pal.accent : "white"
                        }

                        MouseArea {
                            id: wcMa

                            anchors.fill: parent
                            hoverEnabled: true
                            onPositionChanged: wpGrid.currentIndex = wc.index // real mouse movement only, so the keyboard keeps control
                            onClicked: {
                                root.wpApply(wc.modelData.path);
                                root.wpOpen = false;
                            }
                        }
                        // favourite star

                        BarKit.StyleRect {
                            anchors.right: parent.right
                            anchors.top: parent.top
                            anchors.margins: 7
                            width: 26
                            height: 26
                            radius: Shell.Theme.designRadius(13, Shell.Theme.cuts.mid)
                            visible: wc.modelData.fav || wcMa.containsMouse || wcStarMa.containsMouse
                            color: Qt.rgba(0, 0, 0, wcStarMa.containsMouse ? 0.62 : 0.45)

                            Text {
                                anchors.centerIn: parent
                                text: wc.modelData.fav ? "\u2605" : "\u2606"
                                color: wc.modelData.fav ? "#ffd60a" : "white"
                                font.family: Fonts.forWeight(Font.Normal, pal.fam)
                                font.pixelSize: 15
                            }

                            MouseArea {
                                id: wcStarMa

                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: root.wpToggleFav(wc.modelData.path)
                            }

                        }

                    }

                }

            }

            // ── scrollbar ──
            Item {
                id: wpTrack

                readonly property real ratio: Math.min(1, wpGrid.visibleArea.heightRatio)
                readonly property real thumbH: Math.max(32, ratio * height)
                readonly property real maxY: Math.max(1, height - thumbH)

                function jumpTo(ty) {
                    var f = Math.max(0, Math.min(1, ty / wpTrack.maxY));
                    wpGrid.contentY = wpGrid.originY + f * Math.max(0, wpGrid.contentHeight - wpGrid.height);
                }

                visible: wpGrid.contentHeight > wpGrid.height + 1
                x: parent.width - 16
                y: wpGrid.y + 2
                width: 10
                height: wpGrid.height - 4

                BarKit.StyleRect {
                    anchors.horizontalCenter: parent.horizontalCenter
                    width: 4
                    height: parent.height
                    radius: Shell.Theme.designRadius(2, Shell.Theme.cuts.token)
                    color: pal.track
                    opacity: 0.6
                }
                // click the track to jump

                MouseArea {
                    anchors.fill: parent
                    onPressed: (mouse) => {
                        return wpTrack.jumpTo(mouse.y - wpTrack.thumbH / 2);
                    }
                }

                BarKit.StyleRect {
                    id: wpThumb

                    anchors.horizontalCenter: parent.horizontalCenter
                    width: wpThumbMa.containsMouse || wpThumbMa.drag.active ? 7 : 5
                    height: wpTrack.thumbH
                    radius: width / 2
                    color: wpThumbMa.drag.active ? pal.fg2 : pal.fg3

                    Binding {
                        target: wpThumb
                        property: "y"
                        when: !wpThumbMa.drag.active
                        value: (1 - wpTrack.ratio) > 0.0001 ? Math.max(0, Math.min(wpTrack.maxY, wpGrid.visibleArea.yPosition / (1 - wpTrack.ratio) * wpTrack.maxY)) : 0
                    }

                    MouseArea {
                        id: wpThumbMa

                        anchors.fill: parent
                        anchors.margins: -4
                        hoverEnabled: true
                        drag.target: wpThumb
                        drag.axis: Drag.YAxis
                        drag.minimumY: 0
                        drag.maximumY: wpTrack.maxY
                        onPositionChanged: {
                            if (drag.active) {
                                wpTrack.jumpTo(wpThumb.y);
                            }
                        }
                    }

                    Behavior on width {
                        NumberAnimation {
                            duration: 100
                        }

                    }

                }

            }

            Text {
                visible: root.wpShown.length === 0
                anchors.centerIn: parent
                width: parent.width - 80
                horizontalAlignment: Text.AlignHCenter
                wrapMode: Text.WordWrap
                text: root.wpQuery !== "" ? I18n.tr("No wallpapers match \u201c") + root.wpQuery + "\u201d" : I18n.tr("No images in ") + root.wpDirEff + I18n.tr("\nDrop some in, or pick another folder with Choose\u2026")
                color: pal.fg2
                font.family: root.fontForWeight(Font.Normal, pal.fam)
                font.pixelSize: 13
            }

            Behavior on opacity {
                NumberAnimation {
                    duration: 120
                }

            }

            Behavior on scale {
                NumberAnimation {
                    duration: 180
                    easing.type: Easing.OutCubic
                }

            }

        }

    }

}

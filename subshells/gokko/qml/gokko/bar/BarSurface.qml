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
    // Keep this transparent host mapped so the screen snapshot/Liquid Glass backdrop stays live.
    // In launcher-only mode its input mask and visible bar elements are disabled below.

    id: win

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
    readonly property var view: win
    readonly property bool activeOutput: ui.toastScreen
    readonly property Component backdropComponent: backdropComp
    required property var modelData

    screen: win.modelData
    implicitHeight: root.barHeight + root.popRoom
    color: "transparent"
    exclusionMode: ExclusionMode.Normal
    exclusiveZone: (root.barEnabled ? root.barHeight : 0)
    WlrLayershell.namespace: "macbar"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: ((ui.pop === "wifi" || (ui.pop === "cc" && ui.ccPage === "wifi")) && ui.wifiPrompt !== "") ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

    anchors {
        left: true
        right: true
        top: true
    }

    Item {
        id: ui

        property string pop: "" // "", apple, app, file, edit, view, window, help, cc, cal
        property int popRequest: 0
        property real menuX: 0
        property var menuModel: []
        property string armed: ""
        property int calYear: 2026
        property int calMonth: 0
        property string wifiPrompt: "" // ssid whose password field is open in the Wi-Fi popover
        property bool ccEdit: false // Control Center is in "Edit Controls" mode
        property string ccPage: "" // "" = the control grid, "wifi" = the Wi-Fi list shown inside the Control Center
        readonly property bool toastScreen: (Quickshell.screens.length === 1 || (macWm.focusedMonitor !== null && macWm.focusedMonitor.name === win.modelData.name))
        readonly property bool toastsShown: toastScreen && notifToasts.count > 0
        // gutter for check marks when any entry of the open menu has one
        readonly property bool menuLead: {
            for (var i = 0; i < menuModel.length; i++) if (menuModel[i].checked !== undefined || menuModel[i].glyph !== undefined) {
                return true;
            }
            return false;
        }
        readonly property rect glassRect: {
            var items = [menuPop, cc, cal, wifiPop, btPop, notifPop, toastArea, volPop, kbPop, levelOsd], x0 = 1e+09, y0 = 1e+09, x1 = -1e+09, y1 = -1e+09, any = false;
            for (var i = 0; i < items.length; i++) {
                var it = items[i];
                if (!it.visible)
                    continue;

                any = true;
                x0 = Math.min(x0, it.x);
                y0 = Math.min(y0, it.y);
                x1 = Math.max(x1, it.x + it.width);
                y1 = Math.max(y1, it.y + it.height);
            }
            return any ? Qt.rect(x0 - 64, y0 - 64, x1 - x0 + 128, y1 - y0 + 128) : Qt.rect(0, 0, 0, 0);
        }
        readonly property bool isMenu: ["apple", "app", "file", "edit", "view", "window", "help"].indexOf(pop) >= 0
        readonly property bool anyVisible: menuPop.visible || cc.visible || cal.visible || wifiPop.visible || btPop.visible || notifPop.visible || toastArea.visible || volPop.visible || kbPop.visible
        readonly property var calData: {
            clock.date;
            return calCells();
        }
        property bool snapFresh: false
        // The live backdrop (wallpaper + desktop widgets + live window captures) is always the source, so a window dragged
        // under an open menu keeps moving. The one-shot screen snapshot is only a fallback while the backdrop is not up.
        // A zero-opacity standalone Niri Item was not reliably providing a
        // composited shader source. Capture the same backdropComp that
        // the established Liquid Glass controls use on Hyprland.
        readonly property Item glassSrc: glassBackdrop.item ? glassBackdrop.item : ((snapFresh && screenSnap.hasContent) ? screenSnap : null)

        function wifiPick(n) {
            if (n.inUse) {
                root.disconnectWifi();
                return ;
            }
            if (root.wifiBusy !== "")
                return ;

            if (n.secure && !n.saved) {
                wifiPrompt = (wifiPrompt === n.ssid) ? "" : n.ssid;
                return ;
            }
            wifiPrompt = "";
            root.connectWifi(n.ssid, "");
        }

        function wifiSubmit(ssid, pw) {
            if (pw === "")
                return ;

            wifiPrompt = "";
            root.connectWifi(ssid, pw);
        }

        function openPop(name, x) {
            const request = ++popRequest;
            if (pop === name) {
                pop = "";
                return ;
            }
            menuX = x;
            if (["apple", "app", "file", "edit", "view", "window", "help"].indexOf(name) >= 0)
                root.refreshActive();

            if (["apple", "app", "file", "edit", "view", "window", "help"].indexOf(name) >= 0)
                menuModel = root.menuModelFor(name);

            if (name === "cal") {
                var d = new Date();
                calYear = d.getFullYear();
                calMonth = d.getMonth();
            }
            const reveal = function() {
                if (request === ui.popRequest)
                    ui.pop = name;
            };
            if (pop === "" && root.nativeBackdrop && root.liquidActive)
                screenSnap.captureFrame(reveal);
            else
                reveal();
        }

        function hoverPop(name, x) {
            if (!isMenu || name === pop)
                return ;

            menuX = x;
            menuModel = root.menuModelFor(name);
            pop = name;
        }

        function calCells() {
            var first = new Date(calYear, calMonth, 1);
            var off = (first.getDay() - (root.weekStartsMonday ? 1 : 0) + 7) % 7;
            var today = new Date(), out = [];
            for (var i = 0; i < 42; i++) {
                var d = new Date(calYear, calMonth, 1 - off + i);
                out.push({
                    "n": d.getDate(),
                    "cur": d.getMonth() === calMonth,
                    "today": d.getFullYear() === today.getFullYear() && d.getMonth() === today.getMonth() && d.getDate() === today.getDate()
                });
            }
            return out;
        }

        function shiftMonth(delta) {
            var d = new Date(calYear, calMonth + delta, 1);
            calYear = d.getFullYear();
            calMonth = d.getMonth();
        }

        anchors.fill: parent
        onCcPageChanged: wifiPrompt = ""
        // notifications arriving with no panel open: measure what's behind the banners
        onToastsShownChanged: {
            if (toastsShown && pop === "") {
            }
        }
        onAnyVisibleChanged: root.popCount += (anyVisible ? 1 : -1)
        onPopChanged: {
            if (pop !== "" && pop !== "spot")
                toneT.restart();

            armed = "";
            wifiPrompt = "";
            if (pop !== "cc")
                ccEdit = false;

            if (pop !== "cc")
                ccPage = "";

            root.notifOpen = (pop === "notif");
            if (root.notifOpen)
                root.notifUnread = 0;

            if (pop === "wifi") {
                root.wifiError = "";
                root.scanWifi();
                root.refreshConnections();
            }
            if (pop === "bt") {
                root.btError = "";
                root.scanBt();
                root.refreshBt();
            }
        }

        // Keep the native-blurred bar tint behind its own text, not on a separate layer.
        Rectangle {
            width: parent.width
            height: root.barHeight
            // The Niri top strip is genuinely transparent, with no fallback tint.
            visible: false
            color: Qt.alpha(AuditTheme.Theme.surface, root.barBgOpacity)
        }

        Timer {
            interval: 400
            repeat: true
            running: ui.pop === "vol"
            onTriggered: root.audioTick++
        }

        // the Control Center IPC: the focused screen opens it
        Connections {
            function onCcRequest(open) {
                if (!ui.toastScreen || !root.ccEnabled)
                    return ;

                if (open)
                    ui.openPop("cc", 0);
                else {
                    ui.popRequest++;
                    ui.pop = "";
                }
            }

            target: root
        }

        Timer {
            interval: 4000
            repeat: true
            running: (ui.pop === "wifi" || (ui.pop === "cc" && ui.ccPage === "wifi")) && ui.wifiPrompt === "" // paused while typing so the list doesn't rebuild under the cursor
            onTriggered: root.scanWifi()
        }

        Timer {
            interval: 4000
            repeat: true
            running: ui.pop === "bt" || (ui.pop === "cc" && ui.ccPage === "bt")
            onTriggered: root.scanBt()
        }

        Connections {
            function onActiveWinChanged() {
                if (ui.isMenu)
                    ui.menuModel = root.menuModelFor(ui.pop);

            }

            target: root
        }
        // bounding box of all glass that is on screen right now (popovers, notification popups) + a refraction margin

        Connections {
            function onNotifPopRequest(open) {
                if (!ui.toastScreen)
                    return ;

                if (open)
                    ui.openPop("notif", bellBtn.visible ? bellBtn.mapToItem(ui, 0, 0).x : ui.width - 60);
                else if (ui.pop === "notif")
                    ui.pop = "";
            }

            target: root
        }

        // ── Liquid Glass backdrop: wallpaper + live windows behind the popovers, in screen coordinates ──
        // The backdrop (wallpaper + one capture per window) used to be built from scratch every time a popover opened,
        // which is the "wallpaper first, windows a moment later" delay. It now stays alive, so a popover opens on
        // ready-made, current window pixels.
        Loader {
            id: glassBackdrop

            // Both backends use this full-screen offscreen backdrop. On Niri
            // it contains a whole-output capture rather than Hyprland toplevels.
            active: root.liquidActive
            sourceComponent: backdropComp
            onLoaded: item.region = Qt.binding(function() {
                return ui.glassRect;
            })
        }

        // ── Layered glass, cheaply: one snapshot of the WHOLE screen (wallpaper, widgets, every window and layer) ──
        // taken while the pointer is on the bar (before a menu opens, so the menu isn't in it). Menus and popovers
        // refract that real picture of what's behind them. Falls back to the live backdrop when there's no fresh one
        // (e.g. a popover opened from the keyboard).
        OutputSnapshot {
            id: screenSnap

            property real takenAt: 0

            function grab() {
                if (captureSource && typeof captureFrame === "function") {
                    captureFrame();
                    takenAt = Date.now();
                }
            }

            x: 0
            y: 0
            width: win.modelData.width
            height: win.modelData.height
            opacity: 0 // only ever captured by the glass, never drawn itself
            captureSource: root.liquidActive && !root.captureQuiet && ((root.nativeBackdrop) || !glassBackdrop.item) ? win.modelData : null
            onHasContentChanged: {
                if (hasContent)
                    ui.snapFresh = true;

                console.log("[gokko-niri] output snapshot content:", hasContent);
            }
        }

        // Seed one image. Hover and opening a panel request subsequent frames.
        Timer {
            interval: 250
            repeat: false
            running: !!(root.nativeBackdrop) && root.liquidActive && !root.captureQuiet && ui.pop === ""
            onTriggered: screenSnap.grab()
        }

        // One-shot probe of the actual pixel pipeline, not only qsb build.
        Timer {
            interval: 2600
            repeat: false
            running: !!(root.nativeBackdrop) && root.liquidActive && root.barEnabled
            onTriggered: console.log("[gokko-niri] bar backend:", "glassReady=" + root.liquidActive, "captureSource=" + !!screenSnap.captureSource, "hasContent=" + screenSnap.hasContent, "shaderInput=" + !!ui.glassSrc)
        }

        // a moment after a popover starts opening (its rect is known), measure what's behind it
        Timer {
            id: toneT

            interval: 20
            onTriggered: {
                var r = ui.glassRect;
                if (r.width <= 0)
                    return ;

            }
        }

        // the bar changed size: the old whole-screen snapshot shows the windows where they WERE, so drop it, take a new one if
        // the pointer is on the bar, and re-measure what is behind the open panel
        Connections {
            function onBarRelayout() {
                screenSnap.takenAt = 0;
                ui.snapFresh = false;
                if (ui.pop !== "" && ui.pop !== "spot")
                    toneT.restart();
                else if (barHover.hovered && ui.pop === "")
                    screenSnap.grab();
            }

            target: root
        }

        HoverHandler {
            id: barHover

            onHoveredChanged: {
                if (hovered && ui.pop === "") {
                    screenSnap.grab();
                }
            }
        }
        // refresh while the pointer rests on the bar with nothing open; a snapshot is "fresh" for 3 s

        Timer {
            interval: 600
            repeat: true
            running: barHover.hovered && ui.pop === ""
            onTriggered: screenSnap.grab()
        }

        Timer {
            interval: 250
            repeat: true
            running: win.visible
            onTriggered: ui.snapFresh = (Date.now() - screenSnap.takenAt) < 3000 || (ui.pop !== "" && ui.snapFresh)
        }

        // keeps the (otherwise unseen) backdrop rendering so its window captures stay valid; draws one 1%-opaque pixel
        ShaderEffectSource {
            sourceItem: glassBackdrop.item
            hideSource: true
            live: true
            width: 1
            height: 1
            opacity: 0.01
            sourceRect: Qt.rect(0, 0, 1, 1)
        }

        Component {
            id: backdropComp

            Backdrop {
                controller: view.controller
                modelData: win.modelData
                outputSnapshot: screenSnap
                panelsVisible: ui.anyVisible || levelOsd.visible || root.swOpen || root.wpOpen
            }

        }

        Item {
            id: maskItem

            x: 0
            y: 0
            width: ui.width
            height: ((ui.pop !== "" && ui.pop !== "spot") ? ui.height : root.barHeight)
        }

        // Liquid Glass menu bar strip: the bar itself refracts the live backdrop (wallpaper + windows), like the popovers.
        // Settings → Menu Bar → "Liquid Glass bar". Sits under every bar item.
        LGlass {
            id: barGlassStrip

            controller: view.controller
            visible: root.barGlass && root.liquidActive && !(root.nativeBackdrop)
            x: 0
            y: 0
            width: ui.width
            height: root.barHeight
            backdrop: ui.glassSrc
            shaderUrl: root.glassShaderUrl
            liquid: root.liquidActive
            dark: root.effDark
            bx: 0
            by: 0
            cornerR: 0
            tint: root.glassOpacity * 0.6
            thickness: 16
            strength: 0.9 * root.glassLiquid
            rim: root.glassRim
            grain: root.glassGrain
            blur: root.glassBlur
            debug: root.glassDebug
            onShaderError: root.glassFailed()
        }

        // click-away layer (under the popovers and the bar)
        MouseArea {
            anchors.fill: parent
            z: 5
            visible: ui.pop !== "" && ui.pop !== "spot"
            acceptedButtons: Qt.AllButtons
            onPressed: ui.pop = ""
        }

        // Hardware-key feedback (volume / brightness): a Liquid Glass capsule at the top right, a little below the
        // menu bar like macOS Tahoe. It refracts the live backdrop through the same shader as the popovers.
        Item {
            id: levelOsd

            z: 1000
            width: 256
            height: 67
            x: ui.width - width - 22
            y: root.barHeight + 14
            visible: ui.toastScreen && opacity > 0
            opacity: root.osdVisible ? 1 : 0
            scale: root.osdVisible ? 1 : 0.94
            transformOrigin: Item.TopRight

            LGlass {
                controller: view.controller
                anchors.fill: parent
                backdrop: ui.glassSrc
                shaderUrl: root.glassShaderUrl
                liquid: root.liquidActive
                dark: root.effDark
                bx: levelOsd.x
                by: levelOsd.y
                cornerR: height / 2
                tint: root.glassOpacity
                thickness: 22
                strength: 0.8 * root.glassLiquid
                rim: root.glassRim
                grain: root.glassGrain
                blur: root.glassBlur
                debug: root.glassDebug
                onShaderError: root.glassFailed()
                rimTint: 1
                ringW: 1.4
            }

            MacParts.MenuBorder {
                z: 2
                anchors.fill: parent
                cornerR: height / 2
                dark: root.effDark
                tint: root.menuBorderColor
            }

            Glyph {
                controller: view.controller
                x: 20
                anchors.verticalCenter: parent.verticalCenter
                width: 24
                height: 24
                kind: root.osdKind === "brightness" ? "sun" : "speaker"
                level: root.osdKind === "brightness" ? 3 : (root.osdValue < 0.34 ? 1 : (root.osdValue < 0.67 ? 2 : 3))
                color: AuditTheme.Theme.onSurface
            }
            // segmented level bar: bright segments are filled, the rest are dim

            Row {
                id: osdBar

                readonly property int n: 22
                readonly property real segW: (levelOsd.width - 62 - 24 - (n - 1) * 3) / n

                x: 62
                anchors.verticalCenter: parent.verticalCenter
                spacing: 3

                Repeater {
                    model: osdBar.n

                    BarKit.StyleRect {
                        required property int index

                        width: osdBar.segW
                        height: 4
                        radius: AuditTheme.Theme.designRadius(2, AuditTheme.Theme.cuts.token)
                        color: AuditTheme.Theme.onSurface
                        // partial last segment fades proportionally
                        opacity: Math.max(0.28, Math.min(1, root.osdValue * osdBar.n - index) * 0.95)

                        Behavior on opacity {
                            NumberAnimation {
                                duration: 90
                            }

                        }

                    }

                }

            }

            Behavior on opacity {
                NumberAnimation {
                    duration: 160
                }

            }

            Behavior on scale {
                NumberAnimation {
                    duration: 200
                    easing.type: Easing.OutCubic
                }

            }

        }

        // ═════════ the bar itself ═════════
        Rectangle {
            id: barBg

            visible: root.barEnabled
            z: 20
            x: 0
            y: 0
            width: ui.width
            height: root.barHeight
            color: "transparent" // Tahoe: the bar is fully clear, no fill and no border on any side

            MouseArea {
                anchors.fill: parent
                onClicked: ui.pop = ""
            }

            // ── left: Apple menu + app menus ──
            Row {
                id: leftRow

                x: 8
                height: 28
                anchors.verticalCenter: parent.verticalCenter
                transformOrigin: Item.Left
                scale: root.barWidgetScale

                Repeater {
                    model: root.menuTitles.filter(function(item) {
                        return item.id === "apple" ? root.barWidgetEnabled("appleMenu") : root.barWidgetEnabled("appMenus");
                    })

                    delegate: Item {
                        id: mt

                        required property var modelData
                        readonly property bool open: ui.pop === modelData.id
                        readonly property bool activeApp: modelData.id === "app"

                        width: modelData.id === "apple" ? 30 : tl.implicitWidth + 20
                        height: 28

                        BarKit.StyleRect {
                            anchors.centerIn: parent
                            width: parent.width - 2
                            height: parent.height - 6
                            radius: AuditTheme.Theme.designRadius(6, AuditTheme.Theme.cuts.small)
                            color: mt.open ? bpal.hover : "transparent"
                        }

                        Glyph {
                            controller: view.controller
                            visible: mt.modelData.id === "apple" && root.effectiveLogoMode === "arch"
                            anchors.centerIn: parent
                            width: 15
                            height: 15
                            kind: "arch"
                            color: bpal.fg
                        }

                        Item {
                            visible: mt.modelData.id === "apple" && root.effectiveLogoMode === "distro" && !root.useNixosLogo
                            anchors.centerIn: parent
                            width: 20
                            height: 20

                            // Keep the icon's alpha mask, not its coloured pixels.
                            Image {
                                id: distroLogoImage

                                anchors.fill: parent
                                visible: false
                                source: Quickshell.iconPath(root.distroIcon, true)
                                fillMode: Image.PreserveAspectFit
                                smooth: true
                                sourceSize: Qt.size(64, 64)
                            }

                            MultiEffect {
                                anchors.fill: parent
                                source: distroLogoImage
                                visible: distroLogoImage.status === Image.Ready
                                colorization: 1
                                colorizationColor: bpal.fg
                            }

                            Text {
                                anchors.centerIn: parent
                                visible: distroLogoImage.status !== Image.Ready
                                text: root.distroFallback
                                color: bpal.fg
                                font.pixelSize: 18
                                font.bold: true
                            }

                        }

                        Image {
                            visible: mt.modelData.id === "apple" && root.useNixosLogo
                            anchors.centerIn: parent
                            width: 18
                            height: 18
                            source: !root.barTextDark ? Qt.resolvedUrl("../assets/nixos-logo-white.svg") : Qt.resolvedUrl("../assets/nixos-logo-black.svg")
                            sourceSize: Qt.size(128, 128)
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            mipmap: true
                        }

                        Image {
                            visible: mt.modelData.id === "apple" && root.effectiveLogoMode === "apple"
                            anchors.centerIn: parent
                            width: 15
                            height: 15
                            source: !root.barTextDark ? Qt.resolvedUrl("../assets/apple-logo-white.svg") : Qt.resolvedUrl("../assets/apple-logo-black.svg")
                            sourceSize: Qt.size(128, 160)
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            mipmap: true
                        }

                        Image {
                            id: customBarLogo

                            visible: mt.modelData.id === "apple" && root.barLogoMode === "custom" && root.barCustomLogoUrl !== ""
                            anchors.centerIn: parent
                            width: 17
                            height: 17
                            source: root.barCustomLogoUrl
                            sourceSize: Qt.size(64, 64)
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            mipmap: true
                        }

                        Glyph {
                            controller: view.controller
                            visible: mt.modelData.id === "apple" && root.barLogoMode === "custom" && (root.barCustomLogoUrl === "" || customBarLogo.status === Image.Error)
                            anchors.centerIn: parent
                            width: 15
                            height: 15
                            kind: "arch"
                            color: bpal.fg
                        }

                        Text {
                            id: tl

                            readonly property int labelWeight: mt.activeApp ? Font.DemiBold : Font.Normal

                            visible: mt.modelData.id !== "apple"
                            anchors.centerIn: parent
                            text: I18n.tr(mt.modelData.label)
                            color: bpal.fg
                            font.family: Fonts.forWeight(tl.labelWeight, mt.activeApp ? root.boldFontFamily : "Open Runde")
                            font.pixelSize: 14
                            font.weight: tl.labelWeight
                        }

                        MouseArea {
                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: ui.openPop(mt.modelData.id, mt.mapToItem(ui, 0, 0).x)
                            onEntered: ui.hoverPop(mt.modelData.id, mt.mapToItem(ui, 0, 0).x)
                        }

                    }

                }

            }

            // ── centre: workspaces (minimal, text only) ──
            Row {
                id: wsRow

                readonly property var mon: macWm.monitorFor(win.modelData)
                readonly property int activeId: mon && mon.activeWorkspace ? mon.activeWorkspace.id : (macWm.focusedWorkspace ? macWm.focusedWorkspace.id : -1)

                visible: root.barWidgetEnabled("workspaces")
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.verticalCenter: parent.verticalCenter
                height: 28
                transformOrigin: Item.Center
                scale: root.barWidgetScale
                spacing: 0

                Repeater {
                    model: root.wsIds

                    delegate: Item {
                        id: wsi

                        required property var modelData
                        readonly property bool cur: wsRow.activeId === modelData
                        readonly property bool busy: root.wsOccupied(modelData)

                        width: 22
                        height: 28

                        BarKit.StyleRect {
                            anchors.centerIn: parent
                            width: parent.width - 2
                            height: parent.height - 6
                            radius: AuditTheme.Theme.designRadius(6, AuditTheme.Theme.cuts.small)
                            color: wsi.cur ? bpal.hover : "transparent"
                            opacity: wsi.cur || wsMa.containsMouse ? 1 : 0

                            Behavior on opacity {
                                NumberAnimation {
                                    duration: 140
                                }

                            }

                        }

                        Text {
                            anchors.centerIn: parent
                            text: "" + wsi.modelData
                            color: wsi.cur ? bpal.fg : (wsi.busy ? bpal.fg2 : bpal.fg3)
                            font.family: root.fontForWeight(wsi.cur ? Font.DemiBold : Font.Normal, bpal.fam)
                            font.pixelSize: 13
                            font.weight: wsi.cur ? Font.DemiBold : Font.Normal

                            Behavior on color {
                                ColorAnimation {
                                    duration: 140
                                }

                            }

                        }

                        MouseArea {
                            id: wsMa

                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                ui.pop = "";
                                root.hlWorkspace("" + wsi.modelData);
                            }
                        }

                    }

                }

                WheelHandler {
                    acceptedDevices: PointerDevice.Mouse | PointerDevice.TouchPad
                    onWheel: (event) => {
                        return root.hlWorkspace(event.angleDelta.y > 0 ? "e-1" : "e+1");
                    }
                }

            }

            // ── right: tray, status items, control center, clock ──
            Row {
                id: rightRow

                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                height: 28
                transformOrigin: Item.Right
                scale: root.barWidgetScale
                spacing: 0

                // tray: rendered from the daemon-owned frame (shell.services Tray) instead
                // of Quickshell's own SystemTray. Closed apps disappear from the frame, so
                // icons no longer pile up in the bar, and a restarted app can reappear.
                Repeater {
                    model: root.showTray ? AuditTheme.Tray.items : null

                    delegate: Item {
                        id: tray

                        required property var modelData

                        function iconSource(item) {
                            if (item.iconPath)
                                return item.iconPath.indexOf("/") === 0 ? "file://" + item.iconPath : item.iconPath;

                            return Quickshell.iconPath(item.iconName || "application-x-executable-symbolic", true);
                        }

                        width: 26
                        height: 28

                        BarKit.StyleRect {
                            anchors.centerIn: parent
                            width: parent.width - 2
                            height: parent.height - 6
                            radius: AuditTheme.Theme.designRadius(6, AuditTheme.Theme.cuts.small)
                            color: trayArea.containsMouse ? bpal.hover : "transparent"
                        }

                        Image {
                            anchors.centerIn: parent
                            width: 16
                            height: 16
                            source: tray.iconSource(tray.modelData)
                            sourceSize: Qt.size(32, 32)
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            asynchronous: true
                        }

                        MouseArea {
                            id: trayArea

                            anchors.fill: parent
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.RightButton
                            onClicked: (mouse) => {
                                var item = tray.modelData;
                                var pt = tray.mapToGlobal(0, tray.height);
                                if (mouse.button === Qt.RightButton || item.itemIsMenu) {
                                    if (item.menu)
                                        trayMenu.openFor(item, tray);
                                    else
                                        AuditTheme.Tray.contextMenu(item.service, Math.round(pt.x), Math.round(pt.y));
                                } else {
                                    AuditTheme.Tray.activate(item.service, Math.round(pt.x), Math.round(pt.y));
                                }
                            }
                            onWheel: (wheel) => {
                                return AuditTheme.Tray.scroll(tray.modelData.service, wheel.angleDelta.y, "vertical");
                            }
                        }

                    }

                }

                // Bluetooth has its own optional widget; it remains visible when the radio is off.
                Item {
                    id: btBtn

                    visible: root.barWidgetEnabled("bluetooth")
                    width: root.barWidgetEnabled("bluetooth") ? 26 : 0
                    height: 28

                    BarKit.StyleRect {
                        anchors.centerIn: parent
                        width: parent.width - 2
                        height: parent.height - 6
                        radius: AuditTheme.Theme.designRadius(6, AuditTheme.Theme.cuts.small)
                        color: ui.pop === "bt" ? bpal.hover : "transparent"
                    }

                    Glyph {
                        controller: view.controller
                        anchors.centerIn: parent
                        width: 15
                        height: 15
                        kind: "bluetooth"
                        color: root.btOn && root.btConnected > 0 ? bpal.fg : bpal.fg2
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: ui.openPop("bt", btBtn.mapToItem(ui, 0, 0).x)
                    }

                }

                // volume (opens a popover with just the volume slider)
                Item {
                    id: volBtn

                    visible: root.barWidgetEnabled("volume")
                    width: root.barWidgetEnabled("volume") ? 28 : 0
                    height: 28

                    BarKit.StyleRect {
                        anchors.centerIn: parent
                        width: parent.width - 2
                        height: parent.height - 6
                        radius: AuditTheme.Theme.designRadius(6, AuditTheme.Theme.cuts.small)
                        color: ui.pop === "vol" ? bpal.hover : "transparent"
                    }

                    Glyph {
                        controller: view.controller
                        anchors.centerIn: parent
                        width: 16
                        height: 16
                        kind: "speaker"
                        level: root.volLevel
                        color: bpal.fg
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: ui.openPop("vol", volBtn.mapToItem(ui, 0, 0).x + volBtn.width / 2)
                        onWheel: (wheel) => {
                            return root.setVolume(root.volume + (wheel.angleDelta.y > 0 ? 0.03 : -0.03));
                        }
                    }

                }

                // keyboard layout: click = next layout, right-click = pick from a list, scroll = cycle
                Item {
                    id: kbBtn

                    visible: root.barWidgetEnabled("keyboard") && root.kbLayouts.length !== 1
                    width: root.barWidgetEnabled("keyboard") && root.kbLayouts.length !== 1 ? 34 : 0
                    height: 28

                    BarKit.StyleRect {
                        anchors.centerIn: parent
                        width: parent.width - 2
                        height: parent.height - 6
                        radius: AuditTheme.Theme.designRadius(6, AuditTheme.Theme.cuts.small)
                        color: (ui.pop === "kb" || kbMouse.containsMouse) ? bpal.hover : "transparent"
                    }

                    Text {
                        anchors.centerIn: parent
                        text: root.keyboardLayout
                        color: bpal.fg
                        font.family: root.fontForWeight(Font.DemiBold, bpal.fam)
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }

                    MouseArea {
                        id: kbMouse

                        anchors.fill: parent
                        hoverEnabled: true
                        acceptedButtons: Qt.LeftButton | Qt.RightButton
                        onClicked: (mouse) => {
                            if (mouse.button === Qt.RightButton)
                                ui.openPop("kb", kbBtn.mapToItem(ui, 0, 0).x + kbBtn.width / 2);
                            else
                                root.cycleKeyboardLayout(1);
                        }
                        onWheel: (wheel) => {
                            return root.cycleKeyboardLayout(wheel.angleDelta.y > 0 ? -1 : 1);
                        }
                    }

                }

                // battery
                Item {
                    visible: root.hasBattery
                    width: root.hasBattery ? batRow.width + 14 : 0
                    height: 28

                    Row {
                        id: batRow

                        anchors.centerIn: parent
                        spacing: 5

                        Text {
                            visible: root.showBatteryPercent
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.batPct + "%"
                            color: bpal.fg
                            font.family: root.fontForWeight(Font.Normal, bpal.fam)
                            font.pixelSize: 12
                        }

                        Item {
                            anchors.verticalCenter: parent.verticalCenter
                            width: 25
                            height: 12

                            BarKit.StyleRect {
                                id: bbody

                                width: 22
                                height: 12
                                radius: AuditTheme.Theme.designRadius(3.5, AuditTheme.Theme.cuts.small)
                                color: "transparent"
                                border.width: 1
                                border.color: bpal.fg2

                                BarKit.StyleRect {
                                    x: 1.5
                                    y: 1.5
                                    width: Math.max(2, (parent.width - 3) * Math.min(1, root.batPct / 100))
                                    height: parent.height - 3
                                    radius: AuditTheme.Theme.designRadius(2, AuditTheme.Theme.cuts.token)
                                    color: root.charging ? AuditTheme.Theme.primary : (root.batPct <= 15 ? AuditTheme.Theme.error : bpal.fg)
                                }

                            }

                            BarKit.StyleRect {
                                x: 23
                                y: 4
                                width: 2
                                height: 4
                                radius: AuditTheme.Theme.designRadius(1, AuditTheme.Theme.cuts.token)
                                color: bpal.fg2
                            }

                            Glyph {
                                controller: view.controller
                                visible: root.charging
                                anchors.centerIn: bbody
                                width: 9
                                height: 9
                                kind: "bolt"
                                color: AuditTheme.Theme.surface
                            }

                        }

                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: ui.openPop("cc", 0)
                    }

                }

                // notification system (bell)
                Item {
                    id: bellBtn

                    visible: root.barWidgetEnabled("notifications")
                    width: root.barWidgetEnabled("notifications") ? 28 : 0
                    height: 28

                    BarKit.StyleRect {
                        anchors.centerIn: parent
                        width: parent.width - 2
                        height: parent.height - 6
                        radius: AuditTheme.Theme.designRadius(6, AuditTheme.Theme.cuts.small)
                        color: ui.pop === "notif" ? bpal.hover : "transparent"
                    }

                    Glyph {
                        controller: view.controller
                        anchors.centerIn: parent
                        width: 16
                        height: 16
                        kind: "bell"
                        color: root.notifDnd ? bpal.fg2 : bpal.fg
                    }

                    BarKit.StyleRect {
                        visible: root.notifUnread > 0 && !root.notifDnd
                        x: parent.width / 2 + 2
                        y: parent.height / 2 - 8
                        width: 7
                        height: 7
                        radius: AuditTheme.Theme.designRadius(3.5, AuditTheme.Theme.cuts.small)
                        color: AuditTheme.Theme.error
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: ui.openPop("notif", bellBtn.mapToItem(ui, 0, 0).x)
                    }

                }

                // wifi
                Item {
                    id: wifiBtn

                    visible: root.barWidgetEnabled("wifi")
                    width: root.barWidgetEnabled("wifi") ? 28 : 0
                    height: 28

                    BarKit.StyleRect {
                        anchors.centerIn: parent
                        width: parent.width - 2
                        height: parent.height - 6
                        radius: AuditTheme.Theme.designRadius(6, AuditTheme.Theme.cuts.small)
                        color: ui.pop === "wifi" ? bpal.hover : "transparent"
                    }

                    Glyph {
                        controller: view.controller
                        anchors.centerIn: parent
                        width: 16
                        height: 16
                        kind: root.showEthernet ? "ethernet" : "wifi"
                        level: root.wifiOn ? (root.wifiLevel || 1) : 3
                        flag: !root.wifiOn && !root.showEthernet
                        color: (root.wifiOn || root.showEthernet) ? bpal.fg : bpal.fg2
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: ui.openPop("wifi", wifiBtn.mapToItem(ui, 0, 0).x)
                    }

                }

                // search
                Item {
                    visible: root.showSearch
                    width: root.showSearch ? 28 : 0
                    height: 28

                    Glyph {
                        controller: view.controller
                        anchors.centerIn: parent
                        width: 15
                        height: 15
                        kind: "search"
                        color: bpal.fg
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: {
                            ui.pop = "";
                            root.search();
                        }
                    }

                }

                // control center
                Item {
                    id: ccBtn

                    // the widget grows to the right while a privacy dot is showing, so the dot sits beside the icon
                    readonly property bool dotsOn: root.privacyAny && root.barWidgetEnabled("privacy")

                    visible: root.ccEnabled && root.barWidgetEnabled("controlCenter")
                    width: (root.ccEnabled && root.barWidgetEnabled("controlCenter")) ? 30 + (dotsOn ? ccDots.width + 2 : 0) : 0
                    height: 28

                    BarKit.StyleRect {
                        anchors.centerIn: parent
                        width: parent.width - 2
                        height: parent.height - 6
                        radius: AuditTheme.Theme.designRadius(6, AuditTheme.Theme.cuts.small)
                        color: ui.pop === "cc" ? bpal.hover : "transparent"
                    }

                    Glyph {
                        controller: view.controller
                        x: 7
                        anchors.verticalCenter: parent.verticalCenter
                        width: 16
                        height: 16
                        kind: "cc"
                        color: bpal.fg
                    }
                    // privacy dots like macOS: orange = microphone, green = camera, purple = screen sharing / recording

                    Row {
                        id: ccDots

                        visible: ccBtn.dotsOn
                        x: 27
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 3

                        Repeater {
                            model: root.privacyDots

                            delegate: BarKit.StyleRect {
                                required property string modelData

                                width: 7
                                height: 7
                                radius: AuditTheme.Theme.designRadius(3.5, AuditTheme.Theme.cuts.small)
                                color: modelData
                                border.width: 0.5
                                border.color: Qt.rgba(0, 0, 0, 0.35)
                            }

                        }

                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: ui.openPop("cc", 0)
                    }

                    Behavior on width {
                        NumberAnimation {
                            duration: 140
                            easing.type: Easing.OutCubic
                        }

                    }

                }

                // clock
                Item {
                    id: clockBtn

                    visible: root.barWidgetEnabled("clock")
                    width: root.barWidgetEnabled("clock") ? clockText.implicitWidth + 16 : 0
                    height: 28

                    BarKit.StyleRect {
                        anchors.centerIn: parent
                        width: parent.width - 2
                        height: parent.height - 6
                        radius: AuditTheme.Theme.designRadius(6, AuditTheme.Theme.cuts.small)
                        color: ui.pop === "cal" ? bpal.hover : "transparent"
                    }

                    Text {
                        id: clockText

                        anchors.centerIn: parent
                        text: root.clockText
                        color: bpal.fg
                        font.family: Fonts.forWeight(Font.DemiBold, root.boldFontFamily)
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                        font.letterSpacing: 0.1
                        font.hintingPreference: Font.PreferNoHinting // hinting snapped the x-height down and made the text look flat
                        font.kerning: true
                        renderType: Text.QtRendering
                        verticalAlignment: Text.AlignVCenter
                        anchors.verticalCenterOffset: 0.5
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: ui.openPop("cal", 0)
                    }

                }

            }

        }

        Item {
            id: volPop

            // same morph as the Wi-Fi popover, growing out of the speaker icon (menuX is the icon's centre here)
            readonly property real ps: root.barPopupScale
            readonly property real fullW: 330
            readonly property real fullH: Math.min(volCol.height + 28, ui.height - root.barHeight - 40)
            // the rectangle it grows from (the bar icon, in screen px) and the one it grows into
            readonly property real srcW: 26
            readonly property real srcH: 22
            readonly property real srcX: ui.menuX - 13
            readonly property real srcY: Math.max(0, (root.barHeight - srcH) / 2)
            readonly property real dstX: Math.max(6, Math.min(ui.width - fullW * ps - 8, ui.menuX - fullW * ps / 2))
            readonly property real dstY: root.barHeight + 6
            readonly property bool opening: ui.pop === "vol"
            property real openT: opening ? 1 : 0
            readonly property real t: Math.max(0, Math.min(1, openT))
            readonly property real contentT: Math.max(0, Math.min(1, (openT - 0.28) / 0.55))
            // morph blur: only exists while the animation runs, so the open panel is drawn directly (crisp text)
            readonly property real blurAmt: Math.pow(1 - t, 1.3)
            readonly property bool morphing: openT > 0.002 && Math.abs(openT - 1) > 0.002

            z: 10
            width: (srcW + (fullW * ps - srcW) * openT) / ps
            height: (srcH + (fullH * ps - srcH) * openT) / ps
            x: srcX + (dstX - srcX) * openT
            y: srcY + (dstY - srcY) * openT
            opacity: Math.min(1, t * 4)
            visible: openT > 0.002
            scale: ps
            transformOrigin: Item.TopLeft
            layer.enabled: morphing
            layer.smooth: true

            PopGlassCtx {
                id: volPopGlass

                controller: view.controller
                pop: volPop
                frame: ui
                source: ui.glassSrc
                fullW: volPop.fullW
                fullH: volPop.fullH
            }

            GGlass {
                controller: view.controller
                anchors.fill: parent
                gx: volPopGlass.ctx
                cornerR: Math.min(26, 8 + 18 * volPop.t)
                thickness: 22
                shadowAmt: 0
                flatInner: 1
            }
            // same border as the top-bar menus

            MacParts.MenuBorder {
                z: 2
                anchors.fill: parent
                cornerR: Math.min(26, 8 + 18 * volPop.t)
                dark: volPopGlass.ctx.dark
                tint: volPopGlass.ctx.borderTint
                amount: 1
            }
            // clicks inside don't close the popover

            MouseArea {
                anchors.fill: parent
            }

            Item {
                anchors.fill: parent
                anchors.margins: 1
                clip: true

                Item {
                    id: volBody

                    x: -1
                    y: -1 + 10 * (1 - volPop.contentT)
                    width: volPop.fullW
                    height: volPop.fullH
                    opacity: volPop.contentT

                    Flickable {
                        id: volFlick

                        x: 0
                        y: 14
                        width: parent.width
                        height: parent.height - 28
                        contentWidth: width
                        contentHeight: volCol.height
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        interactive: contentHeight > height

                        Column {
                            id: volCol

                            x: 14
                            width: volFlick.width - 28
                            spacing: 3

                            Text {
                                x: 4
                                text: I18n.tr("Output")
                                color: pal.fg2
                                font.family: root.fontForWeight(Font.DemiBold, pal.fam)
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                bottomPadding: 3
                            }

                            Item {
                                width: parent.width
                                height: 32

                                CCSlider {
                                    controller: view.controller
                                    t: pal
                                    gx: volPopGlass.ctx
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width
                                    value: root.muted ? 0 : root.volume
                                    leftKind: "speaker"
                                    leftLevel: root.volLevel
                                    rightKind: "speaker"
                                    rightLevel: 3
                                    onMoved: (v) => {
                                        return root.setVolume(v);
                                    }
                                }
                                // the left speaker icon mutes

                                MouseArea {
                                    width: 28
                                    height: parent.height
                                    onClicked: root.toggleMute()
                                }

                            }

                            Repeater {
                                model: root.audioOutputs

                                delegate: AudioRow {
                                    required property var modelData
                                    readonly property var parts: root.audioSplit(modelData.description || modelData.name)

                                    controller: view.controller
                                    t: pal
                                    title: parts[0]
                                    sub: parts[1]
                                    kind: root.audioKind(modelData, true)
                                    selected: root.sink !== null && root.sink !== undefined && root.sink.id === modelData.id
                                    onClicked: root.chooseAudio(modelData)
                                }

                            }

                            Text {
                                visible: root.audioOutputs.length === 0
                                x: 4
                                text: I18n.tr("No output devices")
                                color: pal.fg2
                                font.family: root.fontForWeight(Font.Normal, pal.fam)
                                font.pixelSize: 12
                                topPadding: 4
                                bottomPadding: 4
                            }

                            Item {
                                width: 1
                                height: 5
                            }

                            Text {
                                x: 4
                                text: I18n.tr("Apps")
                                color: pal.fg2
                                font.family: root.fontForWeight(Font.DemiBold, pal.fam)
                                font.pixelSize: 12
                                font.weight: Font.DemiBold
                                bottomPadding: 2
                            }

                            Repeater {
                                model: root.appAudioKeys

                                delegate: Item {
                                    id: appRow

                                    required property string modelData
                                    readonly property var app: root.appByKey(modelData)
                                    // while dragging, the knob follows the pointer instead of waiting for the next volume update
                                    property bool dragging: false
                                    property real dragV: 0
                                    readonly property real vol: dragging ? dragV : (app ? app.volume : 0)

                                    visible: app !== null
                                    width: volCol.width - 28
                                    height: app ? 54 : 0

                                    Timer {
                                        id: dragEnd

                                        interval: 500
                                        onTriggered: appRow.dragging = false
                                    }

                                    Text {
                                        x: 4
                                        y: 0
                                        width: parent.width - 8
                                        text: (appRow.app ? appRow.app.name : "") + "  ·  " + Math.round(appRow.vol * 100) + "%"
                                        color: pal.fg
                                        elide: Text.ElideRight
                                        font.family: root.fontForWeight(Font.Normal, pal.fam)
                                        font.pixelSize: 12
                                    }

                                    CCSlider {
                                        controller: view.controller
                                        t: pal
                                        gx: volPopGlass.ctx
                                        x: 0
                                        y: 20
                                        width: parent.width
                                        value: appRow.vol
                                        leftKind: "speaker"
                                        leftLevel: appRow.vol < 0.34 ? 1 : (appRow.vol < 0.67 ? 2 : 3)
                                        rightKind: "speaker"
                                        rightLevel: 3
                                        onMoved: (v) => {
                                            appRow.dragV = v;
                                            appRow.dragging = true;
                                            dragEnd.restart();
                                            root.setAppVolume(appRow.app, v);
                                        }
                                    }

                                }

                            }

                            Text {
                                visible: root.appAudioKeys.length === 0
                                x: 4
                                text: I18n.tr("No apps are playing audio")
                                color: pal.fg2
                                font.family: root.fontForWeight(Font.Normal, pal.fam)
                                font.pixelSize: 11
                                topPadding: 2
                                bottomPadding: 4
                            }

                            Item {
                                width: 1
                                height: 5
                            }

                            Rectangle {
                                width: parent.width
                                height: 1
                                color: pal.sep
                            }

                            Item {
                                width: 1
                                height: 5
                            }

                            Item {
                                width: parent.width
                                height: 32

                                Text {
                                    x: 4
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: I18n.tr("Input")
                                    color: pal.fg2
                                    font.family: root.fontForWeight(Font.DemiBold, pal.fam)
                                    font.pixelSize: 12
                                    font.weight: Font.DemiBold
                                }

                                BarKit.StyleRect {
                                    anchors.right: parent.right
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 30
                                    height: 30
                                    radius: AuditTheme.Theme.designRadius(15, AuditTheme.Theme.cuts.mid)
                                    color: root.micMuted ? pal.btnOff : pal.accent

                                    Glyph {
                                        controller: view.controller
                                        anchors.centerIn: parent
                                        width: 16
                                        height: 16
                                        kind: "mic"
                                        flag: root.micMuted
                                        color: root.micMuted ? pal.fg : AuditTheme.Theme.onPrimary
                                    }

                                    MouseArea {
                                        anchors.fill: parent
                                        onClicked: root.toggleMicMute()
                                    }

                                    Behavior on color {
                                        ColorAnimation {
                                            duration: 120
                                        }

                                    }

                                }

                            }

                            Item {
                                width: parent.width
                                height: 32

                                CCSlider {
                                    controller: view.controller
                                    t: pal
                                    gx: volPopGlass.ctx
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width
                                    value: root.micMuted ? 0 : root.micVolume
                                    leftKind: "mic"
                                    rightKind: "mic"
                                    onMoved: (v) => {
                                        return root.setMicVolume(v);
                                    }
                                }

                            }

                            Repeater {
                                model: root.audioInputs

                                delegate: AudioRow {
                                    required property var modelData
                                    readonly property var parts: root.audioSplit(modelData.description || modelData.name)

                                    controller: view.controller
                                    t: pal
                                    title: parts[0]
                                    sub: parts[1]
                                    kind: "mic"
                                    selected: root.micSource !== null && root.micSource !== undefined && root.micSource.id === modelData.id
                                    onClicked: root.chooseAudio(modelData)
                                }

                            }

                            Text {
                                visible: root.audioInputs.length === 0
                                x: 4
                                text: I18n.tr("No input devices")
                                color: pal.fg2
                                font.family: root.fontForWeight(Font.Normal, pal.fam)
                                font.pixelSize: 12
                                topPadding: 4
                                bottomPadding: 4
                            }

                        }

                    }

                }

            }

            Behavior on openT {
                NumberAnimation {
                    duration: volPop.opening ? 520 : 220
                    easing.type: volPop.opening ? Easing.OutBack : Easing.InOutCubic
                    easing.overshoot: 0.7
                }

            }

            layer.effect: MultiEffect {
                blurEnabled: true
                blurMax: 48
                blur: volPop.blurAmt * 0.9
                autoPaddingEnabled: true
            }

        }

        // ═════════ keyboard layout popover (right-click the layout label) ═════════
        Item {
            id: kbPop

            z: 10
            width: 250
            height: kbCol.height + 16
            x: Math.max(6, Math.min(ui.width - width * root.barPopupScale - 8, ui.menuX - width / 2))
            y: root.barHeight + 6
            opacity: ui.pop === "kb" ? 1 : 0
            visible: opacity > 0
            scale: root.barPopupScale * (ui.pop === "kb" ? 1 : 0.96)
            transformOrigin: Item.Top

            LGlass {
                controller: view.controller
                anchors.fill: parent
                backdrop: ui.glassSrc
                shaderUrl: root.glassShaderUrl
                liquid: root.liquidActive
                dark: root.effDark
                bx: kbPop.x
                by: kbPop.y
                cornerR: 22
                tint: root.glassOpacity
                thickness: 22
                strength: 0.55 * root.glassLiquid
                rim: root.glassRim
                grain: root.glassGrain
                blur: 42
                debug: root.glassDebug
                onShaderError: root.glassFailed()
                rimTint: 1
                ringW: 1.4
            }

            MacParts.MenuBorder {
                z: 2
                anchors.fill: parent
                cornerR: 22
                dark: root.effDark
                tint: root.menuBorderColor
            }

            MouseArea {
                anchors.fill: parent
            }

            Column {
                id: kbCol

                x: 8
                y: 8
                width: parent.width - 16

                Repeater {
                    model: root.kbLayouts

                    delegate: Item {
                        id: kr

                        required property var modelData
                        required property int index

                        width: parent.width
                        height: 40

                        BarKit.StyleRect {
                            anchors.fill: parent
                            radius: AuditTheme.Theme.designRadius(12, AuditTheme.Theme.cuts.small)
                            color: pal.hover
                            opacity: krMa.containsMouse ? 1 : 0
                        }

                        Text {
                            x: 12
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 84
                            elide: Text.ElideRight
                            text: kr.modelData.name
                            color: pal.fg
                            font.family: root.fontForWeight(kr.index === root.kbIndex ? Font.DemiBold : Font.Normal, pal.fam)
                            font.pixelSize: 13
                            font.weight: kr.index === root.kbIndex ? Font.DemiBold : Font.Normal
                        }

                        Text {
                            anchors.right: parent.right
                            anchors.rightMargin: 40
                            anchors.verticalCenter: parent.verticalCenter
                            text: kr.modelData.code.toUpperCase()
                            color: pal.fg2
                            font.family: root.fontForWeight(Font.Normal, pal.fam)
                            font.pixelSize: 11
                        }

                        Glyph {
                            controller: view.controller
                            visible: kr.index === root.kbIndex
                            anchors.right: parent.right
                            anchors.rightMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                            width: 16
                            height: 16
                            kind: "check"
                            color: pal.fg
                        }

                        MouseArea {
                            id: krMa

                            anchors.fill: parent
                            hoverEnabled: true
                            onClicked: {
                                root.switchKeyboardLayout(kr.index);
                                ui.pop = "";
                            }
                        }

                    }

                }

            }

            Behavior on opacity {
                NumberAnimation {
                    duration: 110
                }

            }

            Behavior on scale {
                NumberAnimation {
                    duration: 140
                    easing.type: Easing.OutCubic
                }

            }

        }

        // ═════════ notification popups (top right, under the bar) ═════════
        Item {
            id: toastMask

            x: toastArea.x
            y: toastArea.y
            width: (ui.toastsShown) ? toastArea.width : 0
            height: (ui.toastsShown) ? toastArea.height : 0
        }

        Item {
            id: toastArea

            // a menu / popover open where the notifications are: they slide down below it, and back up after
            readonly property real popBottom: {
                if (ui.pop === "" || ui.pop === "spot")
                    return 0;

                var items = [menuPop, cc, cal, wifiPop, volPop, kbPop], b = 0;
                for (var i = 0; i < items.length; i++) {
                    var it = items[i];
                    if (!it || !it.visible)
                        continue;

                    if (it.x < x + width && it.x + it.width > x)
                        b = Math.max(b, it.y + it.height);

                }
                return b;
            }

            z: 12
            width: 364
            x: ui.width - width - 10
            y: popBottom > 0 ? popBottom + 12 : root.barHeight + 8
            height: toastCol.height
            visible: ui.toastsShown && root.notificationsEnabled

            Column {
                id: toastCol

                width: parent.width
                spacing: 10

                Repeater {
                    model: notifToasts

                    delegate: Item {
                        id: toast

                        required property int nid
                        required property string app
                        required property string summary
                        required property string body
                        required property string icon
                        required property int urgency
                        required property real time
                        required property int timeout
                        property bool shown: false
                        property bool leaving: false
                        readonly property int life: timeout > 0 ? timeout : (urgency === 2 ? 10000 : 6000)
                        // t: 0 = a small pill at the right edge (off to the side), 1 = the full card in place
                        property real t: (shown && !leaving) ? 1 : 0
                        readonly property real tc: Math.max(0, Math.min(1, t))
                        // Notification Center opened: record this popup's spot and hand over instantly — the card in the
                        // panel starts exactly here and flies into its slot (one object, no duplicate)
                        property real mergeDy: 0

                        function dismiss() {
                            if (leaving)
                                return ;

                            leaving = true;
                            goneTimer.restart();
                        }

                        width: toastCol.width
                        // the slot grows with the card, so the stack below makes room smoothly
                        height: tbody.height * (0.35 + 0.65 * tc) + (toastCol.spacing * (tc - 1))
                        opacity: Math.min(1, tc * 2.2)
                        Component.onCompleted: shown = true

                        Timer {
                            id: handOff

                            interval: 30
                            onTriggered: root.notifToastRemove(toast.nid)
                        }

                        Connections {
                            function onNotifOpenChanged() {
                                if (!root.notifOpen || toast.leaving || toast.tc < 0.5)
                                    return ;

                                var g = tslab.mapToItem(ui, 0, 0);
                                // a NEW object, or nothing is notified and the cards never start their flight
                                var m = {
                                }, old = root.notifMergeFrom;
                                for (var k in old) m[k] = old[k]
                                m[toast.nid] = {
                                    "x": g.x,
                                    "y": g.y,
                                    "w": tslab.width
                                };
                                root.notifMergeFrom = m;
                                toast.leaving = true;
                                toast.visible = false;
                                handOff.restart();
                            }

                            target: root
                        }

                        Timer {
                            id: goneTimer

                            interval: 790
                            onTriggered: root.notifToastRemove(toast.nid)
                        }

                        Timer {
                            interval: toast.life
                            running: toast.shown && !toast.leaving && !thov.hovered
                            onTriggered: toast.dismiss()
                        }

                        HoverHandler {
                            id: thov
                        }

                        LGlass {
                            id: tslab

                            // pill → card: narrow and short at first, anchored to the right, sliding in from the right
                            readonly property real slide: (1 - toast.tc) * 46

                            controller: view.controller
                            width: toast.width * (0.42 + 0.58 * toast.tc)
                            height: Math.max(36, toast.height)
                            x: toast.width - width + slide
                            backdrop: ui.glassSrc
                            shaderUrl: root.glassShaderUrl
                            liquid: root.liquidActive
                            dark: root.effDark
                            bx: toastArea.x + toast.x + tslab.x
                            by: toastArea.y + toast.y
                            cornerR: Math.min(24 + (1 - toast.tc) * 40, height / 2)
                            tint: root.glassOpacity
                            thickness: 22
                            strength: 0.7 * root.glassLiquid
                            rim: root.glassRim
                            grain: root.glassGrain
                            blur: root.notifBlur
                            debug: root.glassDebug
                            onShaderError: root.glassFailed()
                            rimTint: 1
                            ringW: 0.9
                            shadowAmt: 0.35
                        }

                        MacParts.MenuBorder {
                            z: 2
                            anchors.fill: tslab
                            cornerR: Math.min(24 + (1 - toast.tc) * 40, height / 2)
                            dark: root.effDark
                            tint: root.menuBorderColor
                            amount: 0.5
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: {
                                root.notifActivate(toast.nid);
                                toast.dismiss();
                            }
                        }
                        // the slab reveals the content (clip), and inside it the content comes into focus. The blur sits on an

                        // inner layer with room to spread (auto padding), so it is soft all round instead of a cut-off smear,
                        // and it eases out gradually as the card settles.
                        Item {
                            id: tcontent

                            x: tslab.x
                            width: tslab.width
                            height: toast.height
                            clip: toast.tc < 0.999
                            opacity: Math.pow(toast.tc, 1.3)

                            Item {
                                width: toast.width
                                height: toast.height
                                x: tslab.width - width
                                layer.enabled: toast.tc < 0.999
                                layer.smooth: true

                                NotifBody {
                                    id: tbody

                                    controller: view.controller
                                    t: pal
                                    width: toast.width
                                    app: toast.app
                                    summary: toast.summary
                                    body: toast.body
                                    icon: toast.icon
                                    urgency: toast.urgency
                                    stamp: toast.time
                                    nowMs: clock.date.getTime()
                                    showClose: thov.hovered
                                    onCloseClicked: toast.dismiss()
                                }

                                layer.effect: MultiEffect {
                                    blurEnabled: true
                                    blurMax: 56
                                    blur: Math.pow(1 - toast.tc, 0.8)
                                    autoPaddingEnabled: true
                                }

                            }

                        }

                        Behavior on t {
                            NumberAnimation {
                                duration: 770
                                easing.type: toast.leaving ? Easing.OutCubic : Easing.OutQuint
                            }

                        }

                    }

                }

                // the rest of the stack glides to its new place instead of jumping
                move: Transition {
                    NumberAnimation {
                        properties: "y"
                        duration: 770
                        easing.type: Easing.OutQuint
                    }

                }

            }

            Behavior on y {
                NumberAnimation {
                    duration: 770
                    easing.type: Easing.OutQuint
                }

            }

        }

        // ═════════ notification centre (bell) r ═════════
        Item {
            id: notifPop

            // same morph as the Wi-Fi popover: one glass shape grows out of the bell. When popups merge in it appears
            // at once instead (its cards are the popups) and only the chrome builds in around them.
            // while clearing the height tracks the collapsing list frame by frame (never shorter than the empty state),
            // so the dust and the shrink are one motion; otherwise it eases to its new size
            property real fullH: 92 + (notifHist.count === 0 ? 70 : (root.notifClearing ? Math.max(70, nfl.height) : nfl.height)) + 14
            readonly property real ps: root.barPopupScale
            readonly property real fullW: 380
            readonly property real srcW: 26
            readonly property real srcH: 22
            readonly property real srcX: Math.max(0, Math.min(ui.width - srcW, ui.menuX + 1))
            readonly property real srcY: Math.max(0, (root.barHeight - srcH) / 2)
            readonly property real dstX: Math.max(6, ui.width - fullW * ps - 8)
            readonly property real dstY: root.barHeight + 6
            readonly property bool merging: ui.toastsShown
            readonly property bool opening: ui.pop === "notif"
            property real openT: opening ? 1 : 0
            readonly property real t: Math.max(0, Math.min(1, openT))
            readonly property real contentT: Math.max(0, Math.min(1, (openT - 0.28) / 0.55))
            // chrome (glass fill, header, Do Not Disturb): follows the morph, or builds in on its own while popups merge
            property real chromeM: ui.pop === "notif" ? 1 : 0
            readonly property real chrome: merging ? chromeM : contentT
            readonly property real blurAmt: Math.pow(1 - t, 1.3)
            readonly property bool morphing: openT > 0.002 && Math.abs(openT - 1) > 0.002

            z: 10
            width: (srcW + (fullW * ps - srcW) * openT) / ps
            height: (srcH + (fullH * ps - srcH) * openT) / ps
            x: srcX + (dstX - srcX) * openT
            y: srcY + (dstY - srcY) * openT
            opacity: Math.min(1, t * 4)
            visible: openT > 0.002
            scale: ps
            transformOrigin: Item.TopLeft
            layer.enabled: morphing
            layer.smooth: true

            LGlass {
                controller: view.controller
                anchors.fill: parent
                opacity: notifPop.merging ? notifPop.chromeM : 1
                backdrop: ui.glassSrc
                shaderUrl: root.glassShaderUrl
                liquid: root.liquidActive
                dark: root.effDark
                bx: notifPop.x
                by: notifPop.y
                cornerR: Math.min(26, 8 + 18 * notifPop.t)
                tint: root.glassOpacity
                thickness: 26
                strength: 0.8 * root.glassLiquid
                rim: root.glassRim
                grain: root.glassGrain
                blur: 42 // same blur as the Wi-Fi / Bluetooth / audio popovers
                debug: root.glassDebug
                onShaderError: root.glassFailed()
                rimTint: 1
                ringW: 0
                shadowAmt: 0.35
            }
            // same border as the top-bar menus (File, Edit, ...)

            MacParts.MenuBorder {
                z: 2
                anchors.fill: parent
                cornerR: Math.min(26, 8 + 18 * notifPop.t)
                dark: root.effDark
                tint: root.menuBorderColor
                amount: 1
            }
            // clicks inside the panel don't close it

            MouseArea {
                anchors.fill: parent
            }

            // the content keeps its full size and is revealed by the growing glass (clipped), so nothing reflows mid-morph
            Item {
                anchors.fill: parent
                clip: true

                Item {
                    id: notifBody

                    x: 0
                    y: notifPop.merging ? 0 : 10 * (1 - notifPop.contentT)
                    width: notifPop.fullW
                    height: notifPop.fullH

                    Item {
                        x: 18
                        y: 14
                        width: parent.width - 36
                        height: 26
                        opacity: notifPop.chrome

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: I18n.tr("Notification system")
                            color: pal.fg
                            font.family: root.fontForWeight(Font.DemiBold, pal.fam)
                            font.pixelSize: 17
                            font.weight: Font.DemiBold
                        }

                        BarKit.StyleRect {
                            visible: notifHist.count > 0
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            width: clrText.implicitWidth + 20
                            height: 24
                            radius: AuditTheme.Theme.designRadius(12, AuditTheme.Theme.cuts.small)
                            color: clrMa.containsMouse ? pal.btnHover : pal.btnOff

                            Text {
                                id: clrText

                                anchors.centerIn: parent
                                text: I18n.tr("Clear All")
                                color: pal.fg
                                font.family: root.fontForWeight(Font.Medium, pal.fam)
                                font.pixelSize: 12
                                font.weight: Font.Medium
                            }

                            MouseArea {
                                id: clrMa

                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: root.notifClearAnimated()
                            }

                        }

                    }

                    Item {
                        x: 12
                        y: 46
                        width: parent.width - 24
                        height: 36
                        opacity: notifPop.chrome

                        BarKit.StyleRect {
                            anchors.fill: parent
                            radius: AuditTheme.Theme.designRadius(12, AuditTheme.Theme.cuts.small)
                            color: pal.tile
                            border.width: 1
                            border.color: Qt.rgba(pal.tileBorder.r, pal.tileBorder.g, pal.tileBorder.b, pal.tileBorder.a * 0.4)
                        }

                        Glyph {
                            controller: view.controller
                            x: 12
                            anchors.verticalCenter: parent.verticalCenter
                            width: 15
                            height: 15
                            kind: "moon"
                            color: pal.fg
                        }

                        Text {
                            x: 36
                            anchors.verticalCenter: parent.verticalCenter
                            text: I18n.tr("Do Not Disturb")
                            color: pal.fg
                            font.family: root.fontForWeight(Font.Normal, pal.fam)
                            font.pixelSize: 13
                        }
                        // the same Liquid Glass switch as everywhere else (see GlassSwitch.qml)

                        PSwitch {
                            controller: view.controller
                            t: pal
                            anchors.right: parent.right
                            anchors.rightMargin: 8
                            anchors.verticalCenter: parent.verticalCenter
                            checked: root.notifDnd
                            onToggled: (v) => {
                                return root.notifDnd = v;
                            }
                        }

                    }

                    Text {
                        // fades in as the list finishes collapsing (no pop at the end of Clear All)
                        opacity: notifHist.count === 0 ? 1 : 0
                        visible: opacity > 0.01
                        x: 0
                        y: 96
                        width: parent.width
                        height: 60
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: I18n.tr("No Notifications")
                        color: pal.fg2
                        font.family: root.fontForWeight(Font.Normal, pal.fam)
                        font.pixelSize: 14

                        Behavior on opacity {
                            NumberAnimation {
                                duration: 360
                                easing.type: Easing.OutCubic
                            }

                        }

                    }

                    Flickable {
                        id: nfl

                        opacity: notifPop.merging ? 1 : notifPop.contentT
                        x: 12
                        y: 92
                        width: parent.width - 24
                        height: Math.min(ncol.height, 440)
                        contentHeight: ncol.height
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        Column {
                            id: ncol

                            width: nfl.width
                            spacing: 8

                            Repeater {
                                model: notifHist

                                delegate: MacParts.Dissolve {
                                    id: hcd

                                    required property int nid
                                    required property int index
                                    required property string app
                                    required property string summary
                                    required property string body
                                    required property string icon
                                    required property int urgency
                                    required property real time
                                    // entrance: grows into the list (cards below glide down), slides in from above, comes into focus
                                    property real inT: 0
                                    property bool snapIn: false
                                    property real flipX: 0
                                    property real flipY: 0
                                    property real flipS: 1

                                    function flyFromPopup() {
                                        var f = root.notifMergeFrom[hcd.nid];
                                        if (!f || flipAnim.running)
                                            return ;

                                        // the card's final width is the panel's list width (the list may not be laid out yet)
                                        var cw = notifPop.fullW - 24;
                                        if (!(cw > 0))
                                            return ;

                                        var here = hcd.mapToItem(ui, 0, 0);
                                        hcd.flipX = f.x + f.w - (here.x + cw); // right edges line up (scale origin is the right edge)
                                        // starts where its popup was, but never above the list's top edge (it would be clipped there)
                                        var listTop = nfl.mapToItem(ui, 0, 0).y;
                                        hcd.flipY = Math.max(f.y, listTop) - here.y;
                                        hcd.flipS = Math.max(0.5, Math.min(1.5, f.w / cw));
                                        flyDelay.interval = 1 + Math.max(0, hcd.index) * 40;
                                        flyDelay.restart();
                                    }

                                    width: ncol.width
                                    Component.onCompleted: inT = 1
                                    height: hc.height * inT
                                    cardH: hc.height
                                    opacity: inT
                                    z: (flipAnim.running || flyDelay.running) ? 10 : 0
                                    // after the dust: the gap closes smoothly, then the entry is removed
                                    onDone: {
                                        if (root.notifClearing)
                                            return ;

                                        hcd.inT = 0;
                                        delT.restart();
                                    }
                                    transform: [
                                        Scale {
                                            origin.x: hcd.width
                                            origin.y: 0
                                            xScale: hcd.flipS
                                            yScale: hcd.flipS
                                        },
                                        Translate {
                                            x: hcd.flipX
                                            y: (hcd.inT - 1) * 18 + hcd.flipY
                                        }
                                    ]

                                    Timer {
                                        id: flyDelay

                                        onTriggered: flipAnim.restart()
                                    }

                                    ParallelAnimation {
                                        id: flipAnim

                                        NumberAnimation {
                                            target: hcd
                                            property: "flipX"
                                            to: 0
                                            duration: 620
                                            easing.type: Easing.OutQuint
                                        }

                                        NumberAnimation {
                                            target: hcd
                                            property: "flipY"
                                            to: 0
                                            duration: 620
                                            easing.type: Easing.OutQuint
                                        }

                                        NumberAnimation {
                                            target: hcd
                                            property: "flipS"
                                            to: 1
                                            duration: 620
                                            easing.type: Easing.OutQuint
                                        }

                                    }

                                    Connections {
                                        function onNotifMergeFromChanged() {
                                            Qt.callLater(hcd.flyFromPopup);
                                        }

                                        target: root
                                    }

                                    Timer {
                                        id: delT

                                        interval: 560
                                        onTriggered: root.notifDelete(hcd.nid)
                                    }
                                    // during Clear All the slot shrinks while the card turns to dust (one fluid motion)

                                    Timer {
                                        id: collapseT

                                        onTriggered: collapseAnim.restart()
                                    }

                                    NumberAnimation {
                                        id: collapseAnim

                                        target: hcd
                                        property: "inT"
                                        to: 0
                                        duration: 820
                                        easing.type: Easing.InOutCubic
                                    }

                                    Connections {
                                        function onNotifDustAll() {
                                            hcd.dissolve(hcd.index * 55);
                                            collapseT.interval = 120 + hcd.index * 55;
                                            collapseT.restart();
                                        }

                                        target: root
                                    }

                                    BarKit.StyleRect {
                                        id: hc

                                        readonly property int nid: hcd.nid
                                        readonly property string app: hcd.app
                                        readonly property string summary: hcd.summary
                                        readonly property string body: hcd.body
                                        readonly property string icon: hcd.icon
                                        readonly property int urgency: hcd.urgency
                                        readonly property real time: hcd.time

                                        width: hcd.width
                                        height: hbody.height
                                        radius: AuditTheme.Theme.designRadius(18, AuditTheme.Theme.cuts.mid)
                                        color: pal.tile
                                        border.width: 1
                                        border.color: Qt.rgba(pal.tileBorder.r, pal.tileBorder.g, pal.tileBorder.b, pal.tileBorder.a * 0.4)

                                        HoverHandler {
                                            id: hhov
                                        }

                                        MouseArea {
                                            anchors.fill: parent
                                            onClicked: {
                                                root.notifActivate(hc.nid);
                                                ui.pop = "";
                                            }
                                        }

                                        NotifBody {
                                            id: hbody

                                            controller: view.controller
                                            t: pal
                                            width: parent.width
                                            app: hc.app
                                            summary: hc.summary
                                            body: hc.body
                                            icon: hc.icon
                                            urgency: hc.urgency
                                            stamp: hc.time
                                            nowMs: clock.date.getTime()
                                            showTime: true
                                            showClose: hhov.hovered
                                            onCloseClicked: hcd.dissolve(1) // dust away, then removed
                                        }

                                    }

                                    Behavior on inT {
                                        enabled: !hcd.snapIn && !root.notifClearing

                                        NumberAnimation {
                                            duration: 560
                                            easing.type: Easing.OutQuint
                                        }

                                    }
                                    // morph from the popup: the card starts at the popup's spot / width and flies into its slot

                                }

                            }

                        }

                    }

                }

            }

            Behavior on fullH {
                enabled: !root.notifClearing

                NumberAnimation {
                    duration: 560
                    easing.type: Easing.OutQuint
                }

            }

            Behavior on openT {
                enabled: !notifPop.merging

                NumberAnimation {
                    duration: notifPop.opening ? 520 : 220
                    easing.type: notifPop.opening ? Easing.OutBack : Easing.InOutCubic
                    easing.overshoot: 0.7
                }

            }

            Behavior on chromeM {
                NumberAnimation {
                    duration: 320
                    easing.type: Easing.OutCubic
                }

            }

            layer.effect: MultiEffect {
                blurEnabled: true
                blurMax: 48
                blur: notifPop.blurAmt * 0.9
                autoPaddingEnabled: true
            }

        }

        // ═════════ dropdown menu (Apple / app / File / Edit / …) ═════════
        Item {
            id: menuPop

            z: 10
            width: 260
            height: menuCol.height + 14
            x: Math.max(6, Math.min(ui.width - width * root.barPopupScale - 6, ui.menuX - 4))
            y: root.barHeight + 3
            opacity: ui.isMenu ? 1 : 0
            visible: opacity > 0
            scale: root.barPopupScale * (ui.isMenu ? 1 : 0.97)
            transformOrigin: Item.TopLeft

            LGlass {
                controller: view.controller
                anchors.fill: parent
                backdrop: ui.glassSrc
                shaderUrl: root.glassShaderUrl
                liquid: root.liquidActive
                dark: root.panelDarkMode
                bx: menuPop.x
                by: menuPop.y
                shadowAmt: 0
                flatInner: 1
                rimTint: 1
                ringW: 1.4
                cornerR: 14
                tint: root.glassOpacity
                thickness: 22
                strength: 0.55 * root.glassLiquid
                rim: root.glassRim
                grain: root.glassGrain
                blur: 42
                debug: root.glassDebug
                onShaderError: root.glassFailed()
            }

            MacParts.MenuBorder {
                id: menuBorder

                z: 2
                anchors.fill: parent
                cornerR: 14
                dark: root.panelDarkMode
                tint: root.menuBorderColor
            }

            Column {
                id: menuCol

                x: 6
                y: 7
                width: parent.width - 12

                Repeater {
                    model: ui.menuModel

                    delegate: Item {
                        id: it

                        required property var modelData
                        readonly property bool isSep: modelData.kind === "sep"
                        readonly property bool armedNow: !isSep && modelData.confirm === true && ui.armed === modelData.label
                        readonly property bool off: !isSep && modelData.disabled === true
                        readonly property bool hot: !isSep && !off && ima.containsMouse

                        width: menuCol.width
                        height: isSep ? 11 : 26

                        Rectangle {
                            visible: it.isSep
                            anchors.verticalCenter: parent.verticalCenter
                            x: 8
                            width: parent.width - 16
                            height: 1
                            color: panelPal.sep
                        }

                        BarKit.StyleRect {
                            visible: it.hot
                            anchors.fill: parent
                            radius: AuditTheme.Theme.designRadius(6, AuditTheme.Theme.cuts.small)
                            color: it.armedNow ? AuditTheme.Theme.error : root.accent
                        }

                        Glyph {
                            controller: view.controller
                            visible: !it.isSep && it.modelData.glyph !== undefined
                            x: 10
                            anchors.verticalCenter: parent.verticalCenter
                            width: 15
                            height: 15
                            kind: it.modelData.glyph !== undefined ? it.modelData.glyph : ""
                            color: it.hot ? AuditTheme.Theme.onPrimary : (it.off ? panelPal.fg2 : panelPal.fg)
                        }

                        Text {
                            visible: !it.isSep && it.modelData.checked === true
                            x: 11
                            anchors.verticalCenter: parent.verticalCenter
                            text: "\u2713"
                            color: it.hot ? AuditTheme.Theme.onPrimary : panelPal.fg
                            font.family: Fonts.forWeight(Font.Normal, "Open Runde")
                            font.pixelSize: 13
                            font.weight: Font.Normal
                        }

                        Text {
                            visible: !it.isSep
                            x: ui.menuLead ? 28 : 12
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - x - 12 - (sc.visible ? sc.implicitWidth + 12 : 0)
                            elide: Text.ElideRight
                            text: it.isSep ? "" : (it.armedNow ? I18n.tr("Click again to confirm") : I18n.tr(it.modelData.label))
                            color: it.hot ? AuditTheme.Theme.onPrimary : (it.off ? panelPal.fg2 : panelPal.fg)
                            font.family: Fonts.forWeight(Font.Normal, "Open Runde")
                            font.pixelSize: 13
                            font.weight: Font.Normal
                        }

                        Text {
                            id: sc

                            visible: !it.isSep && it.modelData.shortcut !== undefined && it.modelData.shortcut !== ""
                            anchors.right: parent.right
                            anchors.rightMargin: 12
                            anchors.verticalCenter: parent.verticalCenter
                            text: it.isSep ? "" : (it.modelData.shortcut || "")
                            color: it.hot ? AuditTheme.Theme.onPrimary : panelPal.fg2
                            font.family: Fonts.forWeight(Font.Normal, "Open Runde")
                            font.pixelSize: 12
                            font.weight: Font.Normal
                        }

                        MouseArea {
                            id: ima

                            anchors.fill: parent
                            enabled: !it.isSep && !it.off
                            hoverEnabled: true
                            onClicked: {
                                if (it.modelData.confirm === true && ui.armed !== it.modelData.label) {
                                    ui.armed = it.modelData.label;
                                    return ;
                                }
                                var run = it.modelData.run;
                                ui.pop = "";
                                if (run)
                                    run();

                            }
                        }

                    }

                }

            }

            Behavior on opacity {
                NumberAnimation {
                    duration: 90
                }

            }

            Behavior on scale {
                NumberAnimation {
                    duration: 110
                    easing.type: Easing.OutCubic
                }

            }

        }

        // ═════════ system tray menu (right-click a tray icon) ═════════
        // Native BarKit menu, same as Ricelin/Obi/Nacre: the daemon owns the SNI
        // items and their dbusmenu, so the menu always matches the live tray frame.
        BarKit.TrayMenu {
            id: trayMenu

            edge: "top"
        }

        // ═════════ Wi-Fi list (shared by the top-bar popover and the Control Center page) ═════════
        Component {
            id: wifiContent

            Column {
                id: wifiCol

                property var pp: pal // palette: the panel palette in the popover, ccPal in the Control Center
                property bool showBack: false // Control Center page: show the back arrow

                signal back()

                width: parent ? parent.width : 296
                spacing: 6

                // header: title + on/off switch
                Item {
                    width: parent.width
                    height: 32

                    Item {
                        visible: wifiCol.showBack
                        x: 0
                        width: 30
                        height: parent.height

                        Glyph {
                            controller: view.controller
                            anchors.centerIn: parent
                            width: 12
                            height: 12
                            kind: "chevL"
                            color: pp.fg
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: wifiCol.back()
                        }

                    }

                    Text {
                        x: wifiCol.showBack ? 30 : 6
                        anchors.verticalCenter: parent.verticalCenter
                        text: I18n.tr("Wi-Fi")
                        color: pp.fg
                        font.family: root.fontForWeight(Font.DemiBold, pp.fam)
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                    }

                    PSwitch {
                        controller: view.controller
                        t: pp
                        anchors.right: parent.right
                        anchors.rightMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        checked: root.wifiOn
                        onToggled: {
                            root.toggleWifi();
                            wifiAfter.restart();
                        }
                    }

                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: pp.sep
                }

                Text {
                    visible: root.otherConnections.length > 0
                    width: parent.width
                    leftPadding: 6
                    text: I18n.tr("Ethernet & VPN")
                    color: pp.fg2
                    font.family: root.fontForWeight(Font.DemiBold, pp.fam)
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }

                Column {
                    width: parent.width

                    Repeater {
                        model: root.otherConnections.slice(0, 5)

                        delegate: Item {
                            required property var modelData

                            width: parent.width
                            height: 30

                            BarKit.StyleRect {
                                anchors.fill: parent
                                radius: AuditTheme.Theme.designRadius(8, AuditTheme.Theme.cuts.small)
                                color: connMa.containsMouse ? pp.hover : "transparent"
                            }

                            Glyph {
                                controller: view.controller
                                x: 8
                                anchors.verticalCenter: parent.verticalCenter
                                width: 14
                                height: 14
                                kind: modelData.type === "vpn" ? "lock" : "wifi"
                                color: pp.fg
                            }

                            Text {
                                x: 30
                                anchors.verticalCenter: parent.verticalCenter
                                width: parent.width - 42
                                elide: Text.ElideRight
                                text: modelData.name + (modelData.active ? I18n.tr(" · Connected") : "")
                                color: pp.fg
                                font.family: root.fontForWeight(Font.Normal, pp.fam)
                                font.pixelSize: 12
                            }

                            MouseArea {
                                id: connMa

                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: root.toggleConnection(modelData)
                            }

                        }

                    }

                }

                Text {
                    visible: !root.wifiOn
                    width: parent.width
                    height: 56
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: I18n.tr("Wi-Fi is turned off")
                    color: pp.fg2
                    font.family: root.fontForWeight(Font.Normal, pp.fam)
                    font.pixelSize: 13
                }

                Text {
                    visible: root.wifiOn && root.wifiNets.length === 0
                    width: parent.width
                    height: 56
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: root.wifiScanning ? I18n.tr("Searching\u2026") : I18n.tr("No networks found")
                    color: pp.fg2
                    font.family: root.fontForWeight(Font.Normal, pp.fam)
                    font.pixelSize: 13
                }

                Text {
                    visible: root.wifiOn && root.wifiNets.length > 0
                    leftPadding: 6
                    text: I18n.tr("Networks")
                    color: pp.fg2
                    font.family: root.fontForWeight(Font.DemiBold, pp.fam)
                    font.pixelSize: 11
                    font.weight: Font.DemiBold
                }

                // the list
                Flickable {
                    id: wifiFlick

                    visible: root.wifiOn && root.wifiNets.length > 0
                    width: parent.width
                    height: Math.min(wifiList.height, 300)
                    contentWidth: width
                    contentHeight: wifiList.height
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: wifiList

                        width: wifiFlick.width

                        Repeater {
                            model: root.wifiNets

                            delegate: Column {
                                id: nr

                                required property var modelData
                                readonly property bool busy: root.wifiBusy === modelData.ssid
                                readonly property bool prompting: ui.wifiPrompt === modelData.ssid

                                width: wifiList.width

                                Item {
                                    width: parent.width
                                    height: 38

                                    BarKit.StyleRect {
                                        anchors.fill: parent
                                        radius: AuditTheme.Theme.designRadius(8, AuditTheme.Theme.cuts.small)
                                        color: root.accent
                                        visible: wma.containsMouse
                                    }

                                    Glyph {
                                        controller: view.controller
                                        visible: nr.modelData.inUse
                                        x: 9
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: 14
                                        height: 14
                                        kind: "check"
                                        color: wma.containsMouse ? AuditTheme.Theme.onPrimary : pp.fg
                                    }

                                    Text {
                                        x: 30
                                        anchors.verticalCenter: parent.verticalCenter
                                        width: parent.width - 30 - 96
                                        elide: Text.ElideRight
                                        text: nr.modelData.ssid
                                        color: wma.containsMouse ? AuditTheme.Theme.onPrimary : pp.fg
                                        font.family: root.fontForWeight(nr.modelData.inUse ? Font.DemiBold : Font.Normal, pp.fam)
                                        font.pixelSize: 13
                                        font.weight: nr.modelData.inUse ? Font.DemiBold : Font.Normal
                                    }

                                    Text {
                                        visible: nr.busy
                                        anchors.right: parent.right
                                        anchors.rightMargin: 12
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: I18n.tr("Connecting\u2026")
                                        color: pp.fg2
                                        font.family: root.fontForWeight(Font.Normal, pp.fam)
                                        font.pixelSize: 12
                                    }

                                    Text {
                                        visible: !nr.busy && nr.modelData.inUse && wma.containsMouse
                                        anchors.right: parent.right
                                        anchors.rightMargin: 12
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: I18n.tr("Disconnect")
                                        color: AuditTheme.Theme.onSurface
                                        font.family: root.fontForWeight(Font.Normal, pp.fam)
                                        font.pixelSize: 12
                                    }

                                    Row {
                                        visible: !nr.busy && !(nr.modelData.inUse && wma.containsMouse)
                                        anchors.right: parent.right
                                        anchors.rightMargin: 10
                                        anchors.verticalCenter: parent.verticalCenter
                                        spacing: 7

                                        Glyph {
                                            controller: view.controller
                                            visible: nr.modelData.secure
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 13
                                            height: 13
                                            kind: "lock"
                                            color: wma.containsMouse ? AuditTheme.Theme.onPrimary : pp.fg2
                                        }

                                        Glyph {
                                            controller: view.controller
                                            anchors.verticalCenter: parent.verticalCenter
                                            width: 16
                                            height: 16
                                            kind: "wifi"
                                            level: root.sigLevel(nr.modelData.signal)
                                            color: wma.containsMouse ? AuditTheme.Theme.onPrimary : pp.fg
                                        }

                                    }

                                    MouseArea {
                                        id: wma

                                        anchors.fill: parent
                                        hoverEnabled: true
                                        enabled: !nr.busy
                                        onClicked: ui.wifiPick(nr.modelData)
                                    }

                                }

                                // password field (secured network that has no saved profile)
                                Item {
                                    visible: nr.prompting
                                    width: parent.width
                                    height: 42

                                    BarKit.StyleRect {
                                        x: 30
                                        y: 3
                                        width: parent.width - 30 - 4
                                        height: 32
                                        radius: AuditTheme.Theme.designRadius(10, AuditTheme.Theme.cuts.small)
                                        color: pp.btnOff
                                    }

                                    Text {
                                        x: 42
                                        y: 3
                                        height: 32
                                        verticalAlignment: Text.AlignVCenter
                                        visible: pw.text === ""
                                        text: I18n.tr("Password")
                                        color: pp.fg3
                                        font.family: root.fontForWeight(Font.Normal, pp.fam)
                                        font.pixelSize: 13
                                    }

                                    TextInput {
                                        id: pw

                                        x: 42
                                        y: 3
                                        width: parent.width - 42 - 62
                                        height: 32
                                        verticalAlignment: TextInput.AlignVCenter
                                        clip: true
                                        echoMode: TextInput.Password
                                        color: pp.fg
                                        selectionColor: root.accent
                                        selectedTextColor: AuditTheme.Theme.onPrimary
                                        font.family: root.fontForWeight(Font.Normal, pp.fam)
                                        font.pixelSize: 13
                                        onVisibleChanged: {
                                            if (visible) {
                                                text = "";
                                                forceActiveFocus();
                                            }
                                        }
                                        Keys.onPressed: (event) => {
                                            if (event.key === Qt.Key_Escape) {
                                                ui.wifiPrompt = "";
                                                event.accepted = true;
                                            } else if (event.key === Qt.Key_Return || event.key === Qt.Key_Enter) {
                                                ui.wifiSubmit(nr.modelData.ssid, text);
                                                event.accepted = true;
                                            }
                                        }
                                    }

                                    Text {
                                        anchors.right: parent.right
                                        anchors.rightMargin: 16
                                        y: 3
                                        height: 32
                                        verticalAlignment: Text.AlignVCenter
                                        text: I18n.tr("Join")
                                        color: pw.text.length > 0 ? root.accent : pp.fg3
                                        font.family: root.fontForWeight(Font.DemiBold, pp.fam)
                                        font.pixelSize: 13
                                        font.weight: Font.DemiBold

                                        MouseArea {
                                            anchors.fill: parent
                                            anchors.margins: -6
                                            onClicked: ui.wifiSubmit(nr.modelData.ssid, pw.text)
                                        }

                                    }

                                }

                            }

                        }

                    }

                }

                Text {
                    visible: root.wifiError !== ""
                    width: parent.width
                    leftPadding: 6
                    rightPadding: 6
                    wrapMode: Text.WordWrap
                    text: root.wifiError
                    color: AuditTheme.Theme.error
                    font.family: root.fontForWeight(Font.Normal, pp.fam)
                    font.pixelSize: 12
                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: pp.sep
                }

                Item {
                    width: parent.width
                    height: 30

                    BarKit.StyleRect {
                        anchors.fill: parent
                        radius: AuditTheme.Theme.designRadius(8, AuditTheme.Theme.cuts.small)
                        color: root.accent
                        visible: wsa.containsMouse
                    }

                    Text {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: I18n.tr("Wi-Fi Settings\u2026")
                        color: wsa.containsMouse ? AuditTheme.Theme.onPrimary : pp.fg
                        font.family: root.fontForWeight(Font.Normal, pp.fam)
                        font.pixelSize: 13
                    }

                    MouseArea {
                        id: wsa

                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            ui.pop = "";
                            root.openSettings("wifi");
                        }
                    }

                }

            }

        }

        // ═════════ Wi-Fi networks ═════════
        Item {
            id: wifiPop

            // ── morph: the popover is ONE glass shape that grows out of the Wi-Fi icon (or the Control Center tile)
            // into the full menu, while the whole thing starts out of focus and sharpens as it opens. Closing folds it
            // back into the icon and blurs it out again.
            readonly property real ps: root.barPopupScale
            readonly property real fullW: 320
            readonly property real fullH: (wifiLoad.item ? wifiLoad.item.height : 120) + 24
            readonly property bool fromCC: ui.menuX >= ui.width - 1
            // the rectangle it grows from (in screen px)
            readonly property real srcW: fromCC ? 44 : 26
            readonly property real srcH: fromCC ? 30 : 22
            readonly property real srcX: fromCC ? ui.width - 64 : ui.menuX + 1
            readonly property real srcY: fromCC ? root.barHeight + 36 : Math.max(0, (root.barHeight - 22) / 2)
            // the rectangle it grows into
            readonly property real dstX: Math.max(6, Math.min(ui.width - fullW * ps - 8, ui.menuX + 14 - fullW * ps / 2))
            readonly property real dstY: root.barHeight + 6
            readonly property bool opening: ui.pop === "wifi"
            property real openT: opening ? 1 : 0
            readonly property real t: Math.max(0, Math.min(1, openT))
            // the size follows openT (so the spring overshoots a touch), the content fades in a little later
            readonly property real contentT: Math.max(0, Math.min(1, (openT - 0.28) / 0.55))
            // morph blur: only exists while the animation runs, so the open popover is drawn directly (crisp text)
            readonly property real blurAmt: Math.pow(1 - t, 1.3)
            readonly property bool morphing: openT > 0.002 && Math.abs(openT - 1) > 0.002

            z: 10
            width: (srcW + (fullW * ps - srcW) * openT) / ps
            height: (srcH + (fullH * ps - srcH) * openT) / ps
            x: srcX + (dstX - srcX) * openT
            y: srcY + (dstY - srcY) * openT
            opacity: Math.min(1, t * 4)
            visible: openT > 0.002
            scale: ps
            transformOrigin: Item.TopLeft
            layer.enabled: morphing
            layer.smooth: true

            PopGlassCtx {
                id: wifiPopGlass

                controller: view.controller
                pop: wifiPop
                fromCC: wifiPop.fromCC
                frame: ui
                source: ui.glassSrc
                fullW: wifiPop.fullW
                fullH: wifiPop.fullH
            }

            GGlass {
                controller: view.controller
                anchors.fill: parent
                gx: wifiPopGlass.ctx
                cornerR: Math.min(26, 8 + 18 * wifiPop.t)
                thickness: 22
                shadowAmt: 0
                flatInner: 1
            }
            // same border as the top-bar menus

            MacParts.MenuBorder {
                z: 2
                anchors.fill: parent
                cornerR: Math.min(26, 8 + 18 * wifiPop.t)
                dark: wifiPopGlass.ctx.dark
                tint: wifiPopGlass.ctx.borderTint
                amount: 1
            }
            // swallow clicks on empty glass so the popover doesn't close

            MouseArea {
                anchors.fill: parent
            }

            // the content keeps its full size and is revealed by the growing glass (clipped), fading in and settling
            // up from a few px below, so nothing reflows while the shape morphs
            Item {
                id: wifiClip

                anchors.fill: parent
                anchors.margins: 1
                clip: true

                Loader {
                    id: wifiLoad

                    sourceComponent: wifiContent
                    x: 11
                    y: 11 + 10 * (1 - wifiPop.contentT)
                    width: wifiPop.fullW - 24
                    opacity: wifiPop.contentT
                }

            }

            Behavior on openT {
                NumberAnimation {
                    duration: wifiPop.opening ? 520 : 220
                    easing.type: wifiPop.opening ? Easing.OutBack : Easing.InOutCubic
                    easing.overshoot: 0.7
                }

            }
            // clamped copy for things that must not overshoot

            layer.effect: MultiEffect {
                blurEnabled: true
                blurMax: 48
                blur: wifiPop.blurAmt * 0.9
                autoPaddingEnabled: true
            }

        }

        // ═════════ Bluetooth list (shared by the top-bar popover and the Control Center page) ═════════
        Component {
            id: btContent

            Column {
                id: btCol

                property var pp: pal // palette: the panel palette in the popover, ccPal in the Control Center
                property bool showBack: false // Control Center page: show the back arrow

                signal back()

                width: parent ? parent.width : 296
                spacing: 6

                // header: title + on/off switch
                Item {
                    width: parent.width
                    height: 32

                    Item {
                        visible: btCol.showBack
                        x: 0
                        width: 30
                        height: parent.height

                        Glyph {
                            controller: view.controller
                            anchors.centerIn: parent
                            width: 12
                            height: 12
                            kind: "chevL"
                            color: pp.fg
                        }

                        MouseArea {
                            anchors.fill: parent
                            onClicked: btCol.back()
                        }

                    }

                    Text {
                        x: btCol.showBack ? 30 : 6
                        anchors.verticalCenter: parent.verticalCenter
                        text: I18n.tr("Bluetooth")
                        color: pp.fg
                        font.family: root.fontForWeight(Font.DemiBold, pp.fam)
                        font.pixelSize: 15
                        font.weight: Font.DemiBold
                    }

                    PSwitch {
                        controller: view.controller
                        t: pp
                        anchors.right: parent.right
                        anchors.rightMargin: 4
                        anchors.verticalCenter: parent.verticalCenter
                        checked: root.btOn
                        onToggled: root.toggleBt()
                    }

                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: pp.sep
                }

                Text {
                    visible: !root.btOn
                    width: parent.width
                    height: 56
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: I18n.tr("Bluetooth is turned off")
                    color: pp.fg2
                    font.family: root.fontForWeight(Font.Normal, pp.fam)
                    font.pixelSize: 13
                }

                Text {
                    visible: root.btOn && root.btDevices.length === 0
                    width: parent.width
                    height: 56
                    horizontalAlignment: Text.AlignHCenter
                    verticalAlignment: Text.AlignVCenter
                    text: root.btScanning ? I18n.tr("Searching for devices\u2026") : I18n.tr("No devices found")
                    color: pp.fg2
                    font.family: root.fontForWeight(Font.Normal, pp.fam)
                    font.pixelSize: 13
                }

                Item {
                    visible: root.btOn && root.btDevices.length > 0
                    width: parent.width
                    height: 22

                    Text {
                        x: 6
                        anchors.verticalCenter: parent.verticalCenter
                        text: I18n.tr("Devices")
                        color: pp.fg2
                        font.family: root.fontForWeight(Font.DemiBold, pp.fam)
                        font.pixelSize: 11
                        font.weight: Font.DemiBold
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.rightMargin: 6
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 4

                        Text {
                            visible: root.btScanning
                            text: I18n.tr("Scanning\u2026")
                            color: pp.fg2
                            font.family: root.fontForWeight(Font.Normal, pp.fam)
                            font.pixelSize: 11
                        }

                        Text {
                            visible: !root.btScanning
                            text: I18n.tr("Scan")
                            color: root.accent
                            font.family: root.fontForWeight(Font.DemiBold, pp.fam)
                            font.pixelSize: 11
                            font.weight: Font.DemiBold

                            MouseArea {
                                anchors.fill: parent
                                anchors.margins: -4
                                onClicked: root.scanBt()
                            }

                        }

                    }

                }

                // the list
                Flickable {
                    id: btFlick

                    visible: root.btOn && root.btDevices.length > 0
                    width: parent.width
                    height: Math.min(btList.height, 300)
                    contentWidth: width
                    contentHeight: btList.height
                    clip: true
                    boundsBehavior: Flickable.StopAtBounds

                    Column {
                        id: btList

                        width: btFlick.width

                        Repeater {
                            model: root.btDevices

                            delegate: Item {
                                id: devRow

                                required property var modelData
                                readonly property bool busy: root.btBusy === modelData.mac

                                width: btList.width
                                height: 38

                                BarKit.StyleRect {
                                    anchors.fill: parent
                                    radius: AuditTheme.Theme.designRadius(8, AuditTheme.Theme.cuts.small)
                                    color: root.accent
                                    visible: bma.containsMouse
                                }

                                Glyph {
                                    controller: view.controller
                                    visible: devRow.modelData.connected
                                    x: 9
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 14
                                    height: 14
                                    kind: "check"
                                    color: bma.containsMouse ? AuditTheme.Theme.onPrimary : pp.fg
                                }

                                Glyph {
                                    controller: view.controller
                                    visible: !devRow.modelData.connected
                                    x: 9
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 14
                                    height: 14
                                    kind: devRow.modelData.icon || "bluetooth"
                                    color: bma.containsMouse ? AuditTheme.Theme.onPrimary : pp.fg2
                                }

                                Text {
                                    x: 30
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - 30 - 100
                                    elide: Text.ElideRight
                                    text: devRow.modelData.name || devRow.modelData.mac
                                    color: bma.containsMouse ? AuditTheme.Theme.onPrimary : pp.fg
                                    font.family: root.fontForWeight(devRow.modelData.connected ? Font.DemiBold : Font.Normal, pp.fam)
                                    font.pixelSize: 13
                                    font.weight: devRow.modelData.connected ? Font.DemiBold : Font.Normal
                                }

                                Text {
                                    visible: devRow.busy
                                    anchors.right: parent.right
                                    anchors.rightMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: devRow.modelData.connected ? I18n.tr("Disconnecting\u2026") : I18n.tr("Connecting\u2026")
                                    color: bma.containsMouse ? AuditTheme.Theme.onPrimary : pp.fg2
                                    font.family: root.fontForWeight(Font.Normal, pp.fam)
                                    font.pixelSize: 12
                                }

                                Text {
                                    visible: !devRow.busy && devRow.modelData.connected && bma.containsMouse
                                    anchors.right: parent.right
                                    anchors.rightMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: I18n.tr("Disconnect")
                                    color: AuditTheme.Theme.onSurface
                                    font.family: root.fontForWeight(Font.Normal, pp.fam)
                                    font.pixelSize: 12
                                }

                                Text {
                                    visible: !devRow.busy && devRow.modelData.connected && !bma.containsMouse
                                    anchors.right: parent.right
                                    anchors.rightMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: I18n.tr("Connected")
                                    color: pp.fg2
                                    font.family: root.fontForWeight(Font.Normal, pp.fam)
                                    font.pixelSize: 12
                                }

                                Text {
                                    visible: !devRow.busy && !devRow.modelData.connected && bma.containsMouse
                                    anchors.right: parent.right
                                    anchors.rightMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: I18n.tr("Connect")
                                    color: AuditTheme.Theme.onSurface
                                    font.family: root.fontForWeight(Font.Normal, pp.fam)
                                    font.pixelSize: 12
                                }

                                Text {
                                    visible: !devRow.busy && !devRow.modelData.connected && !bma.containsMouse && devRow.modelData.paired
                                    anchors.right: parent.right
                                    anchors.rightMargin: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: I18n.tr("Paired")
                                    color: pp.fg2
                                    font.family: root.fontForWeight(Font.Normal, pp.fam)
                                    font.pixelSize: 12
                                }

                                MouseArea {
                                    id: bma

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    enabled: !devRow.busy
                                    onClicked: root.connectBt(devRow.modelData.mac, devRow.modelData.connected)
                                }

                            }

                        }

                    }

                }

                Text {
                    visible: root.btError !== ""
                    width: parent.width
                    leftPadding: 6
                    rightPadding: 6
                    wrapMode: Text.WordWrap
                    text: root.btError
                    color: AuditTheme.Theme.error
                    font.family: root.fontForWeight(Font.Normal, pp.fam)
                    font.pixelSize: 12
                }

                Rectangle {
                    width: parent.width
                    height: 1
                    color: pp.sep
                }

                Item {
                    width: parent.width
                    height: 30

                    BarKit.StyleRect {
                        anchors.fill: parent
                        radius: AuditTheme.Theme.designRadius(8, AuditTheme.Theme.cuts.small)
                        color: root.accent
                        visible: bsa.containsMouse
                    }

                    Text {
                        x: 10
                        anchors.verticalCenter: parent.verticalCenter
                        text: I18n.tr("Bluetooth Settings\u2026")
                        color: bsa.containsMouse ? AuditTheme.Theme.onPrimary : pp.fg
                        font.family: root.fontForWeight(Font.Normal, pp.fam)
                        font.pixelSize: 13
                    }

                    MouseArea {
                        id: bsa

                        anchors.fill: parent
                        hoverEnabled: true
                        onClicked: {
                            ui.pop = "";
                            root.openSettings("bluetooth");
                        }
                    }

                }

            }

        }

        // ═════════ bluetooth popover ═════════
        Item {
            id: btPop

            // same morph as the Wi-Fi popover: one glass shape grows out of the bluetooth icon, blurred, and sharpens
            // as it opens; closing folds it back into the icon.
            readonly property real ps: root.barPopupScale
            readonly property real fullW: 320
            readonly property real fullH: (btLoad.item ? btLoad.item.height : 120) + 24
            // the rectangle it grows from (the bar icon, in screen px) and the one it grows into
            readonly property real srcW: 26
            readonly property real srcH: 22
            readonly property real srcX: ui.menuX + 1
            readonly property real srcY: Math.max(0, (root.barHeight - srcH) / 2)
            readonly property real dstX: Math.max(6, Math.min(ui.width - fullW * ps - 8, ui.menuX + 14 - fullW * ps / 2))
            readonly property real dstY: root.barHeight + 6
            readonly property bool opening: ui.pop === "bt"
            property real openT: opening ? 1 : 0
            readonly property real t: Math.max(0, Math.min(1, openT))
            readonly property real contentT: Math.max(0, Math.min(1, (openT - 0.28) / 0.55))
            // morph blur: only exists while the animation runs, so the open panel is drawn directly (crisp text)
            readonly property real blurAmt: Math.pow(1 - t, 1.3)
            readonly property bool morphing: openT > 0.002 && Math.abs(openT - 1) > 0.002

            z: 10
            width: (srcW + (fullW * ps - srcW) * openT) / ps
            height: (srcH + (fullH * ps - srcH) * openT) / ps
            x: srcX + (dstX - srcX) * openT
            y: srcY + (dstY - srcY) * openT
            opacity: Math.min(1, t * 4)
            visible: openT > 0.002
            scale: ps
            transformOrigin: Item.TopLeft
            layer.enabled: morphing
            layer.smooth: true

            PopGlassCtx {
                id: btPopGlass

                controller: view.controller
                pop: btPop
                frame: ui
                source: ui.glassSrc
                fullW: btPop.fullW
                fullH: btPop.fullH
            }

            GGlass {
                controller: view.controller
                anchors.fill: parent
                gx: btPopGlass.ctx
                cornerR: Math.min(26, 8 + 18 * btPop.t)
                thickness: 22
                shadowAmt: 0
                flatInner: 1
            }
            // same border as the top-bar menus

            MacParts.MenuBorder {
                z: 2
                anchors.fill: parent
                cornerR: Math.min(26, 8 + 18 * btPop.t)
                dark: btPopGlass.ctx.dark
                tint: btPopGlass.ctx.borderTint
                amount: 1
            }

            MouseArea {
                anchors.fill: parent
            }

            // the content keeps its full size and is revealed by the growing glass (clipped)
            Item {
                anchors.fill: parent
                anchors.margins: 1
                clip: true

                Loader {
                    id: btLoad

                    sourceComponent: btContent
                    x: 11
                    y: 11 + 10 * (1 - btPop.contentT)
                    width: btPop.fullW - 24
                    opacity: btPop.contentT
                }

            }

            Behavior on openT {
                NumberAnimation {
                    duration: btPop.opening ? 520 : 220
                    easing.type: btPop.opening ? Easing.OutBack : Easing.InOutCubic
                    easing.overshoot: 0.7
                }

            }

            layer.effect: MultiEffect {
                blurEnabled: true
                blurMax: 48
                blur: btPop.blurAmt * 0.9
                autoPaddingEnabled: true
            }

        }

        // ═════════ calendar ═════════
        Item {
            id: cal

            z: 10
            width: 310
            height: calCol.height + 28
            x: Math.max(6, ui.width - width - 8)
            y: root.barHeight + 6
            opacity: ui.pop === "cal" ? 1 : 0
            visible: opacity > 0
            scale: root.barPopupScale * (ui.pop === "cal" ? 1 : 0.96)
            transformOrigin: Item.TopRight

            LGlass {
                controller: view.controller
                anchors.fill: parent
                backdrop: ui.glassSrc
                shaderUrl: root.glassShaderUrl
                liquid: root.liquidActive
                dark: root.effDark
                bx: cal.x
                by: cal.y
                cornerR: 24
                tint: root.glassOpacity
                thickness: 22
                strength: 0.55 * root.glassLiquid
                rim: root.glassRim
                grain: root.glassGrain
                blur: 42
                debug: root.glassDebug
                onShaderError: root.glassFailed()
                shadowAmt: 0
                flatInner: 1
                rimTint: 1
                ringW: 1.4
            }

            MacParts.MenuBorder {
                z: 2
                anchors.fill: parent
                cornerR: 24
                dark: root.effDark
                tint: root.menuBorderColor
            }

            Column {
                id: calCol

                x: 16
                y: 14
                width: parent.width - 32
                spacing: 8

                Text {
                    text: I18n.locale().toString(clock.date, "dddd")
                    color: pal.fg2
                    font.family: root.fontForWeight(Font.DemiBold, pal.fam)
                    font.pixelSize: 12
                    font.weight: Font.DemiBold
                }

                Text {
                    text: I18n.locale().toString(clock.date, I18n.tr("d MMMM yyyy"))
                    color: pal.fg
                    font.family: root.fontForWeight(Font.DemiBold, pal.fam)
                    font.pixelSize: 22
                    font.weight: Font.DemiBold
                }

                Item {
                    width: 1
                    height: 2
                }

                Item {
                    width: parent.width
                    height: 26

                    Text {
                        anchors.verticalCenter: parent.verticalCenter
                        text: I18n.locale().monthName(ui.calMonth, Locale.LongFormat) + " " + ui.calYear
                        color: pal.fg
                        font.family: root.fontForWeight(Font.DemiBold, pal.fam)
                        font.pixelSize: 14
                        font.weight: Font.DemiBold
                    }

                    Row {
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        spacing: 2

                        Repeater {
                            model: [{
                                "k": "chevL",
                                "d": -1
                            }, {
                                "k": "chevR",
                                "d": 1
                            }]

                            delegate: BarKit.StyleRect {
                                required property var modelData

                                width: 26
                                height: 26
                                radius: AuditTheme.Theme.designRadius(13, AuditTheme.Theme.cuts.mid)
                                color: cna.containsMouse ? pal.hover : "transparent"

                                Glyph {
                                    controller: view.controller
                                    anchors.centerIn: parent
                                    width: 13
                                    height: 13
                                    kind: parent.modelData.k
                                    color: pal.fg
                                }

                                MouseArea {
                                    id: cna

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: ui.shiftMonth(parent.modelData.d)
                                }

                            }

                        }

                    }

                }

                Row {
                    Repeater {
                        model: 7

                        delegate: Text {
                            required property int index

                            width: calCol.width / 7
                            horizontalAlignment: Text.AlignHCenter
                            text: I18n.locale().dayName((index + (root.weekStartsMonday ? 1 : 0)) % 7, Locale.ShortFormat).substring(0, 2)
                            color: pal.fg2
                            font.family: root.fontForWeight(Font.DemiBold, pal.fam)
                            font.pixelSize: 11
                            font.weight: Font.DemiBold
                        }

                    }

                }

                Grid {
                    columns: 7

                    Repeater {
                        model: ui.calData

                        delegate: Item {
                            required property var modelData

                            width: calCol.width / 7
                            height: 32

                            BarKit.StyleRect {
                                anchors.centerIn: parent
                                width: 28
                                height: 28
                                radius: AuditTheme.Theme.designRadius(14, AuditTheme.Theme.cuts.mid)
                                color: parent.modelData.today ? root.accent : "transparent"
                            }

                            Text {
                                anchors.centerIn: parent
                                text: parent.modelData.n
                                color: parent.modelData.today ? AuditTheme.Theme.onPrimary : (parent.modelData.cur ? pal.fg : pal.fg3)
                                font.family: root.fontForWeight(parent.modelData.today ? Font.DemiBold : Font.Normal, pal.fam)
                                font.pixelSize: 13
                                font.weight: parent.modelData.today ? Font.DemiBold : Font.Normal
                            }

                        }

                    }

                }

            }

            Behavior on opacity {
                NumberAnimation {
                    duration: 110
                }

            }

            Behavior on scale {
                NumberAnimation {
                    duration: 140
                    easing.type: Easing.OutCubic
                }

            }

        }

        // ═════════ Control Center ═════════
        // No panel behind it: every tile and every button is its own piece of Liquid Glass.
        Item {
            id: cc

            // opening (ColorOS 17): the panel springs out from the Control Center button, overshoots a little and
            // settles, while the controls stretch up into place one row after another. Closing is quick and flat.
            readonly property bool opening: ui.pop === "cc"
            property int openSeq: 0
            property real openT: opening ? 1 : 0
            // morph blur: the whole panel starts out of focus and sharpens as it opens; on close it blurs out again.
            // The layer only exists while the animation runs, so the open panel is drawn directly (crisp text, no extra pass).
            readonly property real blurAmt: Math.pow(Math.max(0, 1 - Math.min(1, openT)), 1.4)
            readonly property bool morphing: openT > 0.002 && Math.abs(openT - 1) > 0.002

            // ── the controls themselves (instantiated by the grid below) ──
            function ccComp(id) {
                switch (id) {
                case "wifi":
                    return cWifi;
                case "bluetooth":
                    return cBt;
                case "airplane":
                    return cAirplane;
                case "focus":
                    return cFocus;
                case "nightshift":
                    return cNight;
                case "keepawake":
                    return cAwake;
                case "darkmode":
                    return cDark;
                case "nowplaying":
                    return cNowPlaying;
                case "display":
                    return cDisplay;
                case "sound":
                    return cSound;
                case "record":
                    return cRecord;
                case "gaming":
                    return cGaming;
                }
                return null;
            }

            z: 10
            width: 300
            height: ui.ccPage === "" ? ccCol.height : (ui.ccPage === "wifi" ? ccWifiPage.height : ccBtPage.height)
            x: Math.max(8, ui.width - width - 10)
            y: root.barHeight + 6
            opacity: Math.max(0, Math.min(1, openT * 2.2))
            visible: opacity > 0
            // morph: the panel grows out of the button a little while it springs open
            scale: root.barPopupScale * (0.94 + 0.06 * Math.min(1, openT))
            transformOrigin: Item.TopRight
            layer.enabled: morphing
            layer.smooth: true
            // show straight through it). The motion lives in the controls: they slide up into place inside it.
            onOpeningChanged: {
                if (opening) {
                    openSeq++;
                }
            }
            onVisibleChanged: {
                if (visible) {
                    root.refreshWifi();
                    root.refreshBt();
                    root.refreshBrightness();
                }
            }

            ShaderEffectSource {
                id: ccSrc

                sourceItem: ui.glassSrc
                hideSource: true
                live: true
                visible: false
                sourceRect: Qt.rect(cc.x - 64 * root.barPopupScale, cc.y - 64 * root.barPopupScale, cc.width + 128 * root.barPopupScale, cc.height + 128 * root.barPopupScale)
            }

            MultiEffect {
                id: ccBlurFx

                source: ccSrc
                width: ccSrc.sourceRect.width
                height: ccSrc.sourceRect.height
                blurEnabled: true
                blurMax: 64
                blur: Math.min(1, (ccg.blur * ccg.blurMul) * 1.4 / 64)
                autoPaddingEnabled: false
                visible: false
            }
            // real Gaussian pre-blur of the backdrop (Qt MultiEffect): the glass shader refracts THIS texture,

            // so there are no sampled copies of the background any more
            ShaderEffectSource {
                id: ccBlur

                sourceItem: ccBlurFx
                live: true
                visible: false
            }

            MultiEffect {
                id: ccBlur2Fx

                source: ccBlur
                width: ccSrc.sourceRect.width
                height: ccSrc.sourceRect.height
                blurEnabled: (ccg.blur * ccg.blurMul) * 1.4 / 64 > 1
                blurMax: 64
                blur: Math.max(0, Math.min(1, (ccg.blur * ccg.blurMul) * 1.4 / 64 - 1))
                autoPaddingEnabled: false
                visible: false
            }
            // second Gaussian pass: only active when the slider goes past a single pass's 64 px limit

            ShaderEffectSource {
                id: ccBlur2

                sourceItem: (ccg.blur * ccg.blurMul) * 1.4 / 64 > 1 ? ccBlur2Fx : null
                live: true
                visible: false
            }

            GlassCtx {
                id: ccg

                // macOS style: the panel is the glass, so each control only keeps a faint shape on top of it
                property bool niriTiles: root.nativeBackdrop

                controller: view.controller
                src: (blur * blurMul) * 1.4 / 64 > 1 ? ccBlur2 : ccBlur
                srcRect: ccSrc.sourceRect
                frame: ui
                liquid: root.liquidActive
                shaderUrl: root.glassShaderUrl
                dark: root.ccDark
                tint: root.ccStyle === "macos" ? root.glassOpacity * 0.3 : (root.nativeBackdrop ? root.glassOpacity * 0.76 : root.glassOpacity)
                strength: root.ccStyle === "macos" ? root.glassLiquid * 0.3 : (root.nativeBackdrop ? root.glassLiquid * 1.08 : root.glassLiquid)
                rim: root.ccStyle === "macos" ? root.glassRim * 0.1 : (root.nativeBackdrop ? root.glassRim * 0.62 : root.glassRim * 0.25)
                // A single blur pass on Niri preserves visible image detail
                // and costs less than the former 80px two-pass treatment.
                blurMul: root.nativeBackdrop && root.ccStyle !== "macos" ? 0.5 : 1
                rimTint: 1
                ringW: 0 // the border is the QML CornerBorder now (see component CornerBorder)
                borderTint: root.menuBorderColor
                borderAmount: 1 // strength of the CornerBorder on every tile / button / the panel
                whiteEdge: false // no light inner ring on the non-liquid fallback pane
                grain: root.glassGrain
                blur: root.glassBlur
                debug: root.glassDebug
                onFailed: root.glassFailed()
            }

            Component {
                id: cWifi

                CCTile {
                    id: tl

                    controller: view.controller
                    clickable: true
                    on: root.wifiOn
                    onClicked: root.toggleWifi()
                    t: ccPal
                    gx: ccg

                    CCBtn {
                        controller: view.controller
                        plain: true
                        t: ccPal
                        gx: ccg
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        kind: "wifi"
                        level: root.wifiOn ? (root.wifiLevel || 3) : 3
                        on: root.wifiOn
                    }

                    MouseArea {
                        // only the arrow end opens the Wi-Fi page inside the Control Center; the rest of the tile switches Wi-Fi on / off
                        x: parent.width - 48
                        width: 48
                        height: parent.height
                        onClicked: {
                            root.wifiError = "";
                            root.scanWifi();
                            root.refreshConnections();
                            ui.ccPage = "wifi";
                        }
                    }

                    Column {
                        x: 62
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 62 - 24
                        spacing: 1

                        Text {
                            text: I18n.tr("Wi-Fi")
                            color: tl.fg
                            font.family: root.fontForWeight(Font.DemiBold, ccPal.fam)
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                        }

                        MacParts.MorphText {
                            animateWidth: false
                            duration: 420
                            width: parent.width
                            elide: Text.ElideRight
                            text: !root.wifiOn ? I18n.tr("Off") : (root.wifiSsid !== "" ? root.wifiSsid : I18n.tr("Not Connected"))
                            color: tl.fg2
                            font.family: root.fontForWeight(Font.Normal, ccPal.fam)
                            font.pixelSize: 12
                        }

                    }

                }

            }

            Component {
                id: cBt

                CCTile {
                    id: btTile

                    // one grid cell is ~70 px wide, two are ~150 px: wide = shows the label and opens the device list
                    // (the cell's `slot` is not visible from inside this Component, which left the icon unplaced)
                    readonly property bool wide: width > 110

                    controller: view.controller
                    clickable: true
                    on: root.btOn
                    onClicked: root.toggleBt()
                    t: ccPal
                    gx: ccg

                    CCBtn {
                        controller: view.controller
                        plain: true
                        t: ccPal
                        gx: ccg
                        x: btTile.wide ? 12 : (parent.width - width) / 2
                        anchors.verticalCenter: parent.verticalCenter
                        kind: "bluetooth"
                        on: root.btOn
                    }

                    MouseArea {
                        visible: btTile.wide
                        // only the arrow end opens the Bluetooth page inside the Control Center; the rest of the tile switches Bluetooth on / off
                        x: parent.width - 48
                        width: 48
                        height: parent.height
                        onClicked: {
                            root.btError = "";
                            root.scanBt();
                            root.refreshBt();
                            ui.ccPage = "bt";
                        }
                    }

                    Column {
                        visible: btTile.wide
                        x: 62
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 62 - 24
                        spacing: 1

                        Text {
                            text: I18n.tr("Bluetooth")
                            color: btTile.fg
                            font.family: root.fontForWeight(Font.DemiBold, ccPal.fam)
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                        }

                        MacParts.MorphText {
                            animateWidth: false
                            duration: 420
                            width: parent.width
                            elide: Text.ElideRight
                            text: !root.btOn ? I18n.tr("Off") : (root.btConnected > 0 ? (root.btConnectedName || (root.btConnected + I18n.tr(" Connected"))) : I18n.tr("Not Connected"))
                            color: btTile.fg2
                            font.family: root.fontForWeight(Font.Normal, ccPal.fam)
                            font.pixelSize: 12
                        }

                    }

                }

            }

            Component {
                id: cAirplane

                CCTile {
                    id: tl

                    controller: view.controller
                    clickable: true
                    on: root.airplane
                    onClicked: root.toggleAirplane()
                    t: ccPal
                    gx: ccg

                    CCBtn {
                        controller: view.controller
                        plain: true
                        t: ccPal
                        gx: ccg
                        anchors.centerIn: parent
                        kind: "airplane"
                        on: root.airplane
                    }

                }

            }

            Component {
                id: cFocus

                CCTile {
                    id: tl

                    controller: view.controller
                    clickable: true
                    on: root.dnd
                    onClicked: root.toggleDnd()
                    t: ccPal
                    gx: ccg

                    CCBtn {
                        controller: view.controller
                        plain: true
                        t: ccPal
                        gx: ccg
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        kind: "moon"
                        on: root.dnd
                    }

                    Column {
                        x: 62
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 62 - 10
                        spacing: 1

                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: I18n.tr("Focus")
                            color: tl.fg
                            font.family: root.fontForWeight(Font.DemiBold, ccPal.fam)
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                        }

                        MacParts.MorphText {
                            animateWidth: false
                            duration: 420
                            width: parent.width
                            elide: Text.ElideRight
                            text: root.dnd ? I18n.tr("On") : I18n.tr("Off")
                            color: tl.fg2
                            font.family: root.fontForWeight(Font.Normal, ccPal.fam)
                            font.pixelSize: 12
                        }

                    }

                }

            }

            Component {
                id: cGaming

                CCTile {
                    id: tl

                    controller: view.controller
                    clickable: true
                    on: root.gaming
                    onTint: AuditTheme.Theme.primary
                    onClicked: root.gamingMode = !root.gaming
                    t: ccPal
                    gx: ccg

                    CCBtn {
                        controller: view.controller
                        plain: true
                        t: ccPal
                        gx: ccg
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        kind: "gamepad"
                        on: root.gaming
                        onTint: AuditTheme.Theme.primary
                    }

                    Column {
                        x: 62
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 62 - 10
                        spacing: 1

                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: I18n.tr("Game Mode")
                            color: tl.fg
                            font.family: root.fontForWeight(Font.DemiBold, ccPal.fam)
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                        }

                        MacParts.MorphText {
                            animateWidth: false
                            duration: 420
                            width: parent.width
                            elide: Text.ElideRight
                            text: root.gamingAutoActive && !root.gamingMode ? I18n.tr("On (game detected)") : (root.gaming ? I18n.tr("On") : (root.gamingAuto ? I18n.tr("Auto") : I18n.tr("Off")))
                            color: tl.fg2
                            font.family: root.fontForWeight(Font.Normal, ccPal.fam)
                            font.pixelSize: 12
                        }

                    }

                }

            }

            Component {
                id: cRecord

                CCTile {
                    id: tl

                    controller: view.controller
                    clickable: true
                    on: root.recording
                    onTint: AuditTheme.Theme.error
                    onClicked: root.toggleRecording()
                    t: ccPal
                    gx: ccg

                    CCBtn {
                        controller: view.controller
                        plain: true
                        t: ccPal
                        gx: ccg
                        x: 12
                        anchors.verticalCenter: parent.verticalCenter
                        kind: root.recording ? "stoprec" : "record"
                        on: root.recording
                        onTint: AuditTheme.Theme.error
                    }

                    Column {
                        x: 62
                        anchors.verticalCenter: parent.verticalCenter
                        width: parent.width - 62 - 10
                        spacing: 1

                        MacParts.MorphText {
                            animateWidth: false
                            duration: 420
                            width: parent.width
                            elide: Text.ElideRight
                            text: root.recording ? "Stop" : I18n.tr("Record")
                            color: tl.fg
                            font.family: root.fontForWeight(Font.DemiBold, ccPal.fam)
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                        }

                        MacParts.MorphText {
                            animateWidth: false
                            duration: 420
                            width: parent.width
                            elide: Text.ElideRight
                            text: root.recording ? root.recTime() : I18n.tr("Screen")
                            color: tl.fg2
                            font.family: root.fontForWeight(Font.Normal, ccPal.fam)
                            font.pixelSize: 12
                        }

                    }

                }

            }

            Component {
                id: cNight

                CCTile {
                    id: tl

                    controller: view.controller
                    clickable: true
                    on: root.nightOn
                    onClicked: root.setNightLight(!root.nightOn)
                    t: ccPal
                    gx: ccg

                    CCBtn {
                        controller: view.controller
                        plain: true
                        t: ccPal
                        gx: ccg
                        anchors.centerIn: parent
                        kind: "nightshift"
                        on: root.nightOn
                    }

                }

            }

            Component {
                id: cAwake

                CCTile {
                    id: tl

                    controller: view.controller
                    clickable: true
                    on: root.keepAwake
                    onClicked: root.keepAwake = !root.keepAwake
                    t: ccPal
                    gx: ccg

                    CCBtn {
                        controller: view.controller
                        plain: true
                        t: ccPal
                        gx: ccg
                        anchors.centerIn: parent
                        kind: "coffee"
                        on: root.keepAwake
                    }

                }

            }

            Component {
                id: cDark

                CCTile {
                    id: tl

                    controller: view.controller
                    clickable: true
                    on: root.darkMode
                    onClicked: root.setAppearance(root.darkMode ? "light" : "dark")
                    t: ccPal
                    gx: ccg

                    CCBtn {
                        controller: view.controller
                        plain: true
                        t: ccPal
                        gx: ccg
                        anchors.centerIn: parent
                        kind: "contrast"
                        on: root.darkMode
                    }

                }

            }

            Component {
                id: cNowPlaying

                CCTile {
                    id: np

                    readonly property var pl: root.player

                    controller: view.controller
                    t: ccPal
                    gx: ccg

                    BarKit.StyleRect {
                        id: art

                        x: 12
                        y: 12
                        width: 52
                        height: 52
                        radius: AuditTheme.Theme.designRadius(10, AuditTheme.Theme.cuts.small)
                        color: ccPal.btnOff

                        Glyph {
                            controller: view.controller
                            visible: artImg.status !== Image.Ready
                            anchors.centerIn: parent
                            width: 22
                            height: 22
                            kind: "note"
                            color: ccPal.fg2
                        }
                        // `clipContent: true` only clips to a plain rectangle, so the cover is masked with a rounded shape instead

                        Item {
                            id: artMask

                            anchors.fill: parent
                            visible: false
                            layer.enabled: true
                            layer.smooth: true

                            BarKit.StyleRect {
                                anchors.fill: parent
                                radius: art.radius
                                color: "black"
                            }

                        }

                        Image {
                            id: artImg

                            anchors.fill: parent
                            source: np.pl && np.pl.trackArtUrl ? np.pl.trackArtUrl : ""
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            smooth: true
                            layer.enabled: true
                            layer.smooth: true

                            layer.effect: MultiEffect {
                                maskEnabled: true
                                maskSource: artMask
                                maskThresholdMin: 0.5
                                maskSpreadAtMin: 1
                            }

                        }
                        // hairline edge like the macOS cover art

                        BarKit.StyleRect {
                            anchors.fill: parent
                            radius: art.radius
                            color: "transparent"
                            border.width: 1
                            border.color: ccPal.dark ? Qt.rgba(1, 1, 1, 0.12) : Qt.rgba(0, 0, 0, 0.1)
                        }

                    }

                    Column {
                        x: 12
                        y: 66
                        width: parent.width - 24
                        spacing: 1

                        Text {
                            width: parent.width
                            elide: Text.ElideRight
                            text: np.pl && np.pl.trackTitle ? np.pl.trackTitle : I18n.tr("Now Playing")
                            color: np.pl ? ccPal.fg : ccPal.fg2
                            font.family: root.fontForWeight(Font.DemiBold, ccPal.fam)
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                        }

                        Text {
                            visible: np.pl !== null && np.pl !== undefined
                            width: parent.width
                            elide: Text.ElideRight
                            text: np.pl && np.pl.trackArtist ? np.pl.trackArtist : ""
                            color: ccPal.fg2
                            font.family: root.fontForWeight(Font.Normal, ccPal.fam)
                            font.pixelSize: 12
                        }

                    }

                    Row {
                        anchors.horizontalCenter: parent.horizontalCenter
                        y: parent.height - 38
                        spacing: 2
                        opacity: np.pl ? 1 : 0.4

                        Repeater {
                            model: ["prev", "play", "next"]

                            delegate: Item {
                                id: pbtn

                                required property string modelData

                                width: 32
                                height: 30

                                Glyph {
                                    controller: view.controller
                                    anchors.centerIn: parent
                                    width: 26
                                    height: 26
                                    kind: pbtn.modelData === "play" ? (np.pl && np.pl.isPlaying ? "pause" : "play") : pbtn.modelData
                                    color: ccPal.fg
                                    scale: pma.pressed ? 0.88 : 1

                                    Behavior on scale {
                                        NumberAnimation {
                                            duration: 230
                                            easing.type: Easing.OutBack
                                            easing.overshoot: 3.2
                                        }

                                    }

                                }

                                MouseArea {
                                    id: pma

                                    anchors.fill: parent
                                    enabled: np.pl !== null && np.pl !== undefined
                                    onClicked: {
                                        if (pbtn.modelData === "prev")
                                            np.pl.previous();
                                        else if (pbtn.modelData === "next")
                                            np.pl.next();
                                        else
                                            np.pl.togglePlaying();
                                    }
                                }

                            }

                        }

                    }

                }

            }

            Component {
                id: cDisplay

                CCTile {
                    controller: view.controller
                    t: ccPal
                    gx: ccg
                    radius: 26

                    Text {
                        x: 14
                        y: 8
                        text: I18n.tr("Display")
                        color: ccPal.fg
                        font.family: root.fontForWeight(Font.DemiBold, ccPal.fam)
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }

                    HoverHandler {
                        id: tileHovDisplay
                    }

                    CCSlider {
                        controller: view.controller
                        tileHover: tileHovDisplay.hovered
                        t: ccPal
                        gx: ccg
                        glassMul: root.ccStyle === "macos" ? 3 : 1
                        x: 12
                        y: 28
                        width: parent.width - 24
                        value: root.brightness
                        leftKind: "sun"
                        leftLevel: 1
                        rightKind: "sun"
                        rightLevel: 3
                        onMoved: (v) => {
                            return root.setBrightness(v);
                        }
                    }

                }

            }

            Component {
                id: cSound

                CCTile {
                    controller: view.controller
                    t: ccPal
                    gx: ccg
                    radius: 26

                    Text {
                        x: 14
                        y: 8
                        text: I18n.tr("Sound")
                        color: ccPal.fg
                        font.family: root.fontForWeight(Font.DemiBold, ccPal.fam)
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }

                    HoverHandler {
                        id: tileHovSound
                    }

                    CCSlider {
                        controller: view.controller
                        tileHover: tileHovSound.hovered
                        t: ccPal
                        gx: ccg
                        glassMul: root.ccStyle === "macos" ? 3 : 1
                        x: 12
                        y: 28
                        width: parent.width - 24 - 36
                        value: root.muted ? 0 : root.volume
                        leftKind: "speaker"
                        leftLevel: 1
                        rightKind: "speaker"
                        rightLevel: 3
                        onMoved: (v) => {
                            return root.setVolume(v);
                        }
                    }

                    CCBtn {
                        controller: view.controller
                        t: ccPal
                        gx: ccg
                        d: 28
                        glass: false
                        x: parent.width - 12 - 28
                        y: 28
                        kind: "speaker"
                        level: root.muted ? 0 : 3
                        on: root.muted
                        onClicked: root.toggleMute()
                    }

                }

            }

            // macOS Control Center: one frosted slab behind everything (the tiles sit on it, instead of each
            // control being its own piece of glass)
            Loader {
                active: root.ccStyle === "macos"
                x: -12
                y: -12
                width: cc.width + 24
                height: cc.height + 24

                sourceComponent: Item {
                    GGlass {
                        controller: view.controller
                        anchors.fill: parent
                        gx: ccg
                        cornerR: 24
                        thickness: 26
                        strengthMul: 1
                        shadowAmt: 0.6
                    }

                    MacParts.CornerBorder {
                        z: 2
                        anchors.fill: parent
                        cornerR: 24
                        dark: ccg.dark
                        tint: root.menuBorderColor
                        amount: ccg.borderAmount
                        lineW: 0.8
                    }

                }

            }

            // Wi-Fi page: the network list opens inside the Control Center (back arrow in the header) instead of
            // switching to the top-bar Wi-Fi popover
            Item {
                id: ccWifiPage

                readonly property bool shown: ui.ccPage === "wifi"

                width: parent.width
                height: wifiPageLoad.height + 24
                opacity: shown ? 1 : 0
                visible: opacity > 0.01

                GGlass {
                    controller: view.controller
                    visible: root.ccStyle !== "macos"
                    anchors.fill: parent
                    gx: ccg
                    cornerR: 26
                    thickness: 22
                    shadowAmt: 0.45
                }

                MacParts.CornerBorder {
                    visible: root.ccStyle !== "macos"
                    z: 2
                    anchors.fill: parent
                    cornerR: 26
                    dark: ccg.dark
                    tint: ccg.borderTint
                    amount: ccg.borderAmount
                    lineW: 0.8
                }

                MouseArea {
                    anchors.fill: parent
                }

                Loader {
                    id: wifiPageLoad

                    active: ccWifiPage.shown || ccWifiPage.visible
                    x: 12
                    y: 12
                    width: parent.width - 24
                    sourceComponent: wifiContent
                    onLoaded: {
                        item.pp = ccPal;
                        item.showBack = true;
                        item.back.connect(function() {
                            ui.ccPage = "";
                        });
                    }
                }

                Behavior on opacity {
                    NumberAnimation {
                        duration: 180
                        easing.type: Easing.OutCubic
                    }

                }

            }

            // Bluetooth page: the device list opens inside the Control Center, like the Wi-Fi page
            Item {
                id: ccBtPage

                readonly property bool shown: ui.ccPage === "bt"

                width: parent.width
                height: btPageLoad.height + 24
                opacity: shown ? 1 : 0
                visible: opacity > 0.01

                GGlass {
                    controller: view.controller
                    visible: root.ccStyle !== "macos"
                    anchors.fill: parent
                    gx: ccg
                    cornerR: 26
                    thickness: 22
                    shadowAmt: 0.45
                }

                MacParts.CornerBorder {
                    visible: root.ccStyle !== "macos"
                    z: 2
                    anchors.fill: parent
                    cornerR: 26
                    dark: ccg.dark
                    tint: ccg.borderTint
                    amount: ccg.borderAmount
                    lineW: 0.8
                }

                MouseArea {
                    anchors.fill: parent
                }

                Loader {
                    id: btPageLoad

                    active: ccBtPage.shown || ccBtPage.visible
                    x: 12
                    y: 12
                    width: parent.width - 24
                    sourceComponent: btContent
                    onLoaded: {
                        item.pp = ccPal;
                        item.showBack = true;
                        item.back.connect(function() {
                            ui.ccPage = "";
                        });
                    }
                }

                Behavior on opacity {
                    NumberAnimation {
                        duration: 180
                        easing.type: Easing.OutCubic
                    }

                }

            }

            Column {
                id: ccCol

                x: 0
                y: 0
                width: parent.width
                spacing: 10
                opacity: ui.ccPage === "" ? 1 : 0
                visible: opacity > 0.01

                // ── privacy: a small glass pill (icons + the apps using them), only while something is active ──
                Item {
                    id: ccPriv

                    // one icon per kind of use (screen sharing and recording share the purple one)
                    readonly property var icons: {
                        var a = [], seen = {
                        };
                        for (var i = 0; i < root.privacyRows.length; i++) {
                            var r = root.privacyRows[i];
                            if (seen[r.c + r.glyph])
                                continue;

                            seen[r.c + r.glyph] = true;
                            a.push({
                                "glyph": r.glyph,
                                "c": r.c
                            });
                        }
                        return a;
                    }
                    // every app using the mic / camera / screen, once each
                    readonly property string names: {
                        var all = root.privacy.mic.concat(root.privacy.cam).concat(root.privacy.share), out = [];
                        for (var i = 0; i < all.length; i++) if (out.indexOf(all[i]) < 0) {
                            out.push(all[i]);
                        }
                        if (out.length === 0 && root.recording)
                            return "Screen Recording " + root.recTime();

                        return out.join(", ");
                    }

                    visible: root.privacyAny && root.barWidgetEnabled("privacy")
                    width: parent.width
                    height: visible ? 32 : 0

                    Item {
                        id: privPill

                        anchors.horizontalCenter: parent.horizontalCenter
                        height: 32
                        width: Math.min(parent.width, 14 + privIcons.width + 8 + privText.implicitWidth + (root.recording ? 8 + 44 : 0) + 14)

                        CCTile {
                            controller: view.controller
                            anchors.fill: parent
                            t: ccPal
                            gx: ccg
                            radius: 16
                        }

                        Row {
                            id: privIcons

                            x: 14
                            anchors.verticalCenter: parent.verticalCenter
                            spacing: 4

                            Repeater {
                                model: ccPriv.icons

                                delegate: BarKit.StyleRect {
                                    required property var modelData

                                    width: 18
                                    height: 18
                                    radius: AuditTheme.Theme.designRadius(9, AuditTheme.Theme.cuts.small)
                                    color: modelData.c

                                    Glyph {
                                        controller: view.controller
                                        anchors.centerIn: parent
                                        width: 10
                                        height: 10
                                        kind: modelData.glyph
                                        color: AuditTheme.Theme.onSurface
                                    }

                                }

                            }

                        }

                        Text {
                            id: privText

                            x: 14 + privIcons.width + 8
                            anchors.verticalCenter: parent.verticalCenter
                            width: Math.min(implicitWidth, privPill.width - x - 14 - (root.recording ? 52 : 0))
                            elide: Text.ElideRight
                            text: ccPriv.names
                            color: ccPal.fg
                            font.family: root.fontForWeight(Font.Medium, ccPal.fam)
                            font.pixelSize: 13
                            font.weight: Font.Medium
                        }
                        // while recording, the pill also carries the Stop button

                        BarKit.StyleRect {
                            visible: root.recording
                            anchors.right: parent.right
                            anchors.rightMargin: 7
                            anchors.verticalCenter: parent.verticalCenter
                            width: 44
                            height: 20
                            radius: AuditTheme.Theme.designRadius(10, AuditTheme.Theme.cuts.small)
                            color: AuditTheme.Theme.error

                            Text {
                                anchors.centerIn: parent
                                text: "Stop"
                                color: AuditTheme.Theme.onError
                                font.family: root.fontForWeight(Font.DemiBold, ccPal.fam)
                                font.pixelSize: 11
                                font.weight: Font.DemiBold
                            }

                            MouseArea {
                                anchors.fill: parent
                                onClicked: root.toggleRecording()
                            }

                        }

                    }

                }

                // ── the control grid ──
                Item {
                    id: ccGrid

                    readonly property real cw: (width - 3 * root.ccGap) / 4
                    readonly property real chh: root.ccCellH

                    width: parent.width
                    height: Math.max(66, root.ccPlan.total)

                    Text {
                        visible: root.ccPlan.items.length === 0
                        anchors.centerIn: parent
                        text: I18n.tr("No controls. Use Edit Controls to add some.")
                        color: ccPal.fg2
                        font.family: root.fontForWeight(Font.Normal, ccPal.fam)
                        font.pixelSize: 12
                    }

                    Repeater {
                        model: root.ccCatalog

                        delegate: Item {
                            id: ct

                            required property var modelData
                            readonly property var slot: {
                                var it = root.ccPlan.items;
                                for (var i = 0; i < it.length; i++) if (it[i].id === modelData.id) {
                                    return it[i];
                                }
                                return null;
                            }
                            property real dx: 0
                            property real dy: 0
                            property bool dragging: false
                            // stretch-and-settle, a touch later for each row / column (ColorOS 17)
                            property real ap: 1
                            // one-cell controls (the circle buttons) are drawn as a smaller circle centred in their grid cell
                            readonly property bool small: slot !== null && slot.w === 1 && slot.h === 1

                            visible: slot !== null
                            x: (slot ? slot.col * (ccGrid.cw + root.ccGap) : 0) + dx
                            y: (slot ? slot.y : 0) + dy
                            width: slot ? slot.w * ccGrid.cw + (slot.w - 1) * root.ccGap : 0
                            height: slot ? slot.hpx : 0
                            z: dragging ? 100 : 0
                            opacity: Math.max(0, Math.min(1, ct.ap * 1.6))
                            scale: dragging ? 1.04 : 1

                            Connections {
                                function onOpenSeqChanged() {
                                    ct.ap = 0;
                                    tileIn.restart();
                                }

                                target: cc
                            }

                            SequentialAnimation {
                                id: tileIn

                                PauseAnimation {
                                    duration: ct.slot ? Math.min(220, ct.slot.row * 55 + ct.slot.col * 18) : 0
                                }

                                NumberAnimation {
                                    target: ct
                                    property: "ap"
                                    from: 0
                                    to: 1
                                    duration: 460
                                    easing.type: Easing.OutBack
                                    easing.overshoot: 1.8
                                }

                            }

                            Loader {
                                anchors.centerIn: parent
                                width: ct.small ? 63 : ct.width
                                height: ct.small ? 63 : ct.height
                                active: ct.slot !== null
                                sourceComponent: cc.ccComp(ct.modelData.id)
                            }

                            // edit mode: this layer sits above the control, so clicks drag it instead of using it
                            MouseArea {
                                id: dragArea

                                property point startP: Qt.point(0, 0)

                                anchors.fill: parent
                                z: 50
                                enabled: ui.ccEdit
                                visible: ui.ccEdit // a hidden area can't leave the grab cursor behind
                                preventStealing: true
                                cursorShape: !ui.ccEdit ? Qt.ArrowCursor : (ct.dragging ? Qt.ClosedHandCursor : Qt.OpenHandCursor)
                                onPressed: (mouse) => {
                                    var q = mapToItem(ccGrid, mouse.x, mouse.y);
                                    startP = Qt.point(q.x, q.y);
                                    ct.dragging = true;
                                }
                                onPositionChanged: (mouse) => {
                                    if (!pressed)
                                        return ;

                                    var q = mapToItem(ccGrid, mouse.x, mouse.y);
                                    ct.dx = q.x - startP.x;
                                    ct.dy = q.y - startP.y;
                                }
                                onReleased: (mouse) => {
                                    var q = mapToItem(ccGrid, mouse.x, mouse.y);
                                    ct.dragging = false;
                                    ct.dx = 0;
                                    ct.dy = 0;
                                    root.ccDrop(ct.modelData.id, q.x, q.y, ccGrid.cw, ccGrid.chh, ccGrid.height);
                                }
                                onCanceled: {
                                    ct.dragging = false;
                                    ct.dx = 0;
                                    ct.dy = 0;
                                }
                            }

                            // remove badge
                            BarKit.StyleRect {
                                visible: ui.ccEdit
                                z: 60
                                x: -5
                                y: -5
                                width: 22
                                height: 22
                                radius: AuditTheme.Theme.designRadius(11, AuditTheme.Theme.cuts.small)
                                color: AuditTheme.Theme.surfaceContainerHighest
                                border.width: 1.5
                                border.color: ccPal.dark ? Qt.rgba(1, 1, 1, 0.35) : "white"

                                BarKit.StyleRect {
                                    anchors.centerIn: parent
                                    width: 10
                                    height: 2
                                    radius: AuditTheme.Theme.designRadius(1, AuditTheme.Theme.cuts.token)
                                    color: AuditTheme.Theme.onSurface
                                }

                                MouseArea {
                                    anchors.fill: parent
                                    anchors.margins: -3
                                    onClicked: root.ccRemove(ct.modelData.id)
                                }

                            }

                            transform: Translate {
                                y: (1 - ct.ap) * 16
                            }

                            Behavior on x {
                                enabled: !ct.dragging

                                NumberAnimation {
                                    duration: 180
                                    easing.type: Easing.OutCubic
                                }

                            }

                            Behavior on y {
                                enabled: !ct.dragging

                                NumberAnimation {
                                    duration: 180
                                    easing.type: Easing.OutCubic
                                }

                            }

                            Behavior on scale {
                                NumberAnimation {
                                    duration: 110
                                    easing.type: Easing.OutCubic
                                }

                            }

                        }

                    }

                }

                // ── edit mode: controls that are not on the grid yet ──
                Column {
                    visible: ui.ccEdit && ccAddRep.count > 0
                    width: parent.width
                    spacing: 8

                    Text {
                        leftPadding: 4
                        text: I18n.tr("Add Controls")
                        color: ccPal.fg2
                        font.family: root.fontForWeight(Font.DemiBold, ccPal.fam)
                        font.pixelSize: 12
                        font.weight: Font.DemiBold
                    }

                    Flow {
                        width: parent.width
                        spacing: 8

                        Repeater {
                            id: ccAddRep

                            model: root.ccCatalog.filter(function(d) {
                                return root.ccControls.indexOf(d.id) < 0;
                            })

                            delegate: CCTile {
                                id: chip

                                required property var modelData

                                controller: view.controller
                                t: ccPal
                                gx: ccg
                                radius: 17
                                width: chipRow.implicitWidth + 24
                                height: 34

                                Row {
                                    id: chipRow

                                    anchors.centerIn: parent
                                    spacing: 7

                                    BarKit.StyleRect {
                                        width: 18
                                        height: 18
                                        radius: AuditTheme.Theme.designRadius(9, AuditTheme.Theme.cuts.small)
                                        color: AuditTheme.Theme.primary
                                        anchors.verticalCenter: parent.verticalCenter

                                        Text {
                                            anchors.centerIn: parent
                                            text: "+"
                                            color: AuditTheme.Theme.onPrimary
                                            font.family: Fonts.forWeight(Font.Bold, pal.fam)
                                            font.pixelSize: 14
                                            font.weight: Font.Bold
                                        }

                                    }

                                    Glyph {
                                        controller: view.controller
                                        width: 16
                                        height: 16
                                        anchors.verticalCenter: parent.verticalCenter
                                        kind: chip.modelData.glyph
                                        color: ccPal.fg
                                    }

                                    Text {
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: I18n.tr(chip.modelData.label)
                                        color: ccPal.fg
                                        font.family: root.fontForWeight(Font.Normal, ccPal.fam)
                                        font.pixelSize: 12
                                    }

                                }

                                MouseArea {
                                    anchors.fill: parent
                                    onClicked: root.ccAdd(chip.modelData.id)
                                }

                            }

                        }

                    }

                }

                // ── edit controls / done ──
                Item {
                    id: ccEditRow

                    // same stretch-and-settle as the control tiles, arriving after the last row
                    property real ap: 1

                    width: parent.width
                    height: 28
                    opacity: Math.max(0, Math.min(1, ccEditRow.ap * 1.6))

                    Connections {
                        function onOpenSeqChanged() {
                            ccEditRow.ap = 0;
                            editIn.restart();
                        }

                        target: cc
                    }

                    SequentialAnimation {
                        id: editIn

                        PauseAnimation {
                            duration: Math.min(220, root.ccPlan.rows * 55 + 40)
                        }

                        NumberAnimation {
                            target: ccEditRow
                            property: "ap"
                            from: 0
                            to: 1
                            duration: 460
                            easing.type: Easing.OutBack
                            easing.overshoot: 1.8
                        }

                    }

                    Row {
                        anchors.centerIn: parent
                        spacing: 8

                        CCPill {
                            controller: view.controller
                            visible: ui.ccEdit
                            t: ccPal
                            gx: ccg
                            text: I18n.tr("Reset")
                            onClicked: root.ccControls = root.ccDefault.slice()
                        }

                        CCPill {
                            controller: view.controller
                            t: ccPal
                            gx: ccg
                            text: ui.ccEdit ? I18n.tr("Done") : I18n.tr("Edit Controls")
                            strong: ui.ccEdit
                            onClicked: ui.ccEdit = !ui.ccEdit
                        }

                    }

                    transform: Translate {
                        y: (1 - ccEditRow.ap) * 16
                    }

                }

                Behavior on opacity {
                    NumberAnimation {
                        duration: 180
                        easing.type: Easing.OutCubic
                    }

                }

            }

            Behavior on openT {
                NumberAnimation {
                    duration: cc.opening ? 520 : 150
                    easing.type: cc.opening ? Easing.OutBack : Easing.OutCubic
                    easing.overshoot: 1.5
                }

            }

            layer.effect: MultiEffect {
                blurEnabled: true
                blurMax: 40
                blur: cc.blurAmt * 0.85
                autoPaddingEnabled: true
            }
            // the panel itself never moves above the bar (the menu bar is transparent, so anything that did would

        }

    }

    // Blur only painted chrome, not the transparent 900px popup host.
    BackgroundEffect.blurRegion: Region {
        width: 0 // transparent menu-bar strip, popup regions below still blur independently
        height: root.barHeight

        Region {
            x: menuPop.x
            y: menuPop.y
            width: root.nativeBackdrop && menuPop.visible ? menuPop.width : 0
            height: menuPop.height
            radius: 14
        }

        Region {
            x: cal.x
            y: cal.y
            width: root.nativeBackdrop && cal.visible ? cal.width : 0
            height: cal.height
            radius: 18
        }

    }

    mask: Region {
        item: maskItem

        Region {
            item: toastMask
        }

    }

}

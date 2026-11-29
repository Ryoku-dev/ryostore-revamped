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
import "../lib/I18n.js" as I18n
import "../lib/Fonts.js" as Fonts
import gokko as MacParts

PanelWindow {
    readonly property var dockModel: controller.refDockModel
    readonly property var macWm: controller.refMacWm

    id: win
    required property var controller
    readonly property var root: controller
    property bool surfaceVisible: true
    property bool stageEditing: false
    required property var modelData
    screen: modelData
    visible: surfaceVisible && root.dockEnabled && (root.monitor === "" || dockGeo.sname === root.monitor)

    // hotplug-safe geometry: never re-binds sizes to a dying ShellScreen (see ScreenGeom.qml)
    MacParts.ScreenGeom { id: dockGeo; screen: win.modelData }

    anchors { left: true; right: true; bottom: true }
    implicitHeight: root.windowHeight
    color: "transparent"

    exclusionMode: ExclusionMode.Normal
    exclusiveZone: root.hideMode === "never" ? root.bgHeight + root.margin : 0

    WlrLayershell.namespace: "macdock"
    BackgroundEffect.blurRegion: Region {
        x: dock.x; y: dock.y
        width: root.hub && root.hub.nativeBackdrop && !root.liquidActive ? dock.width : 0
        height: dock.height
        radius: root.cornerRadius
    }
    WlrLayershell.layer: stageEditing ? WlrLayer.Overlay : WlrLayer.Top

    mask: Region { item: maskItem }

    // the lifted item lives in its own full-screen, click-through overlay so it can go anywhere on the screen
    // (the Dock's own surface only covers the bottom of the screen — it used to be cut off half way up)
    PanelWindow {
        id: tearWin
        screen: win.modelData
        visible: ui.tearing || tearLaunch.running || tearHome.running || ghostFade.running || oldOut.running
        anchors { left: true; right: true; top: true; bottom: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        mask: Region {}
        WlrLayershell.namespace: "macdock-drag"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        // the window where it WAS: a still copy that takes its place the instant the real window jumps to the
        // pointer, then fades and sinks away — so the old spot never just blinks empty
        Item {
            id: oldSnap
            property bool shown: false
            visible: shown && opacity > 0.01
            opacity: 0
            transformOrigin: Item.Center
            RectangularShadow { anchors.fill: parent; radius: 10; blur: 30; offset.y: 8; color: Qt.rgba(0, 0, 0, 0.30) }
            HyperionShape.StyleRect { anchors.fill: parent; radius: AuditTheme.Theme.designRadius(10, AuditTheme.Theme.cuts.small); color: AuditTheme.Theme.surfaceContainer }
            ScreencopyView {
                id: oldSv
                anchors.fill: parent
                live: false
                layer.enabled: true
                layer.effect: MultiEffect { maskEnabled: true; maskSource: oldMask; maskThresholdMin: 0.5; maskSpreadAtMin: 1.0 }
            }
            Item { id: oldMask; anchors.fill: parent; visible: false; layer.enabled: true; HyperionShape.StyleRect { anchors.fill: parent; radius: AuditTheme.Theme.designRadius(10, AuditTheme.Theme.cuts.small); color: "black" } }
            ParallelAnimation {
                id: oldOut
                NumberAnimation { target: oldSnap; property: "opacity"; from: 1; to: 0; duration: 340; easing.type: Easing.OutCubic }
                NumberAnimation { target: oldSnap; property: "scale"; from: 1; to: 0.94; duration: 420; easing.type: Easing.OutQuint }
                onFinished: { oldSnap.shown = false; oldSv.captureSource = null; }
            }
        }
        Item {
            id: tearGhost
            property real zoom: 1
            property real wob: 0
            readonly property bool isWin: ui.tearItem !== null && ui.tearItem.kind === "win"
            // a window preview is picked up like the window itself: the higher it's pulled out of the Dock the
            // closer it gets to the window's real size, held near its title bar (no wiggle — it's a window)
            readonly property real liftRaw: isWin ? Math.max(0, Math.min(1, (ui.activeTop - ui.tearY) / 240)) : 0
            property real lift: 1 - Math.pow(1 - liftRaw, 3)
            Behavior on lift { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
            readonly property real thumbW: 170
            readonly property real liftW: thumbW + (ui.tearW - thumbW) * lift
            readonly property real grabFy: 0.5 + (0.035 - 0.5) * lift
            readonly property real offY: tearWin.height - win.height   // Dock surface → screen coordinates
            visible: opacity > 0.01
            width: isWin ? liftW : root.iconSize * 1.12
            height: isWin ? liftW * ui.tearH / ui.tearW : width
            x: ui.tearX - width / 2
            y: offY + ui.tearY - height * (isWin ? grabFy : 0.5)
            scale: zoom
            rotation: isWin ? 0 : wob
            Image {
                visible: !tearGhost.isWin
                anchors.fill: parent
                source: ui.tearSrc
                sourceSize: Qt.size(256, 256)
                smooth: true; mipmap: true
            }
            RectangularShadow {
                visible: tearGhost.isWin
                anchors.fill: parent; radius: 10
                offset.y: 6 + 14 * tearGhost.lift; blur: 18 + 32 * tearGhost.lift; spread: 0
                color: Qt.rgba(0, 0, 0, 0.30 + 0.15 * tearGhost.lift)
            }
            // translucent windows (terminals) get Hyprland's blur behind them; the lifted copy can't, so it gets a
            // dark backing instead — otherwise it reads as a faint see-through ghost, not the window
            HyperionShape.StyleRect {
                visible: tearGhost.isWin
                anchors.fill: parent; radius: AuditTheme.Theme.designRadius(10, AuditTheme.Theme.cuts.small)
                color: AuditTheme.Theme.surfaceContainer
            }
            ScreencopyView {
                id: gsv
                visible: tearGhost.isWin
                anchors.fill: parent
                captureSource: tearGhost.isWin && tearWin.visible ? ui.tearItem.tl : null
                live: tearGhost.isWin && tearWin.visible && tearGhost.visible
                layer.enabled: true
                layer.effect: MultiEffect { maskEnabled: true; maskSource: gsvMask; maskThresholdMin: 0.5; maskSpreadAtMin: 1.0 }
            }
            Item { id: gsvMask; anchors.fill: parent; visible: false; layer.enabled: true; HyperionShape.StyleRect { anchors.fill: parent; radius: AuditTheme.Theme.designRadius(10, AuditTheme.Theme.cuts.small); color: "black" } }
            HyperionShape.StyleRect {
                visible: tearGhost.isWin
                anchors.fill: parent; radius: AuditTheme.Theme.designRadius(10, AuditTheme.Theme.cuts.small); color: "transparent"
                border.width: 1; border.color: AuditTheme.Theme.outlineVariant
            }
            // light wiggle while held
            SequentialAnimation on wob {
                running: ui.tearing
                loops: Animation.Infinite
                NumberAnimation { to: 2.5; duration: 90; easing.type: Easing.InOutSine }
                NumberAnimation { to: -2.5; duration: 180; easing.type: Easing.InOutSine }
                NumberAnimation { to: 0; duration: 90; easing.type: Easing.InOutSine }
            }
        }
    }

    Item {
        id: ui
        anchors.fill: parent

        property real mx: 0
        Behavior on mx { NumberAnimation { duration: 55; easing.type: Easing.OutQuad } }
        property bool revealed: false
        property var menuItem: null
        property var menuModel: []
        property string armed: ""            // label of a confirm-type entry that was clicked once (e.g. Empty Trash)
        onMenuItemChanged: armed = ""
        property real menuCx: 0
        readonly property bool menuOpen: menuItem !== null
        readonly property bool wantsHide: !win.stageEditing && (root.hideMode === "always"
            || (root.hideMode === "smart" && root.busyMonitors[dockGeo.sname] === true))
        property bool dragging: false
        property int dragIndex: -1
        property int dragTarget: -1
        property string dragKey: ""
        property real dragPressX: 0
        property real dragDelta: 0
        property real dragShiftW: 0
        property bool justDragged: false
        // tear-off: an icon dragged up out of the Dock follows the pointer (wiggling); dropped over the desktop it
        // zooms up and fades while the app opens / comes to the front, dropped back on the Dock it flies home
        property bool tearing: false
        property var tearItem: null
        property string tearSrc: ""
        property real tearX: 0
        property real tearY: 0
        property real tearHomeX: 0
        property real tearHomeY: 0
        // window being dragged: its real size (capped) and Hyprland address
        property real tearW: 900
        property real tearH: 600
        property string tearAddr: ""
        // the real window: once its preview (pulled out of the Dock) has grown to the window's size, the real window
        // takes over under the pointer and follows it (like Super + drag) until the button is let go; a still copy
        // fades away where it used to be
        property bool following: false
        property bool oldVisible: false
        NumberAnimation { id: ghostFade; target: tearGhost; property: "opacity"; to: 0; duration: 180; easing.type: Easing.OutCubic }
        onTearXChanged: if (following) Qt.callLater(moveReal)
        onTearYChanged: {
            if (following) Qt.callLater(moveReal);
            else if (tearing && tearAddr && tearGhost.liftRaw >= 1) handoff();
        }
        function wsel() { return 'window = "address:' + tearAddr + '"'; }
        function realPos() {
            return { x: Math.round(dockGeo.sx + tearX - tearW / 2),
                     y: Math.round(dockGeo.sy + tearGhost.offY + tearY - tearH * 0.035) };
        }
        function moveReal() {
            if (!following || !tearAddr) return;
            var p = realPos();
            macWm.dispatch('hl.dsp.window.move({ x = ' + p.x + ', y = ' + p.y + ', "exact", ' + wsel() + ' })');
        }
        function handoff() {
            if (following || !tearAddr) return;
            following = true;
            var mon = macWm.monitorFor(win.modelData);
            var ws = (mon && mon.activeWorkspace) ? String(mon.activeWorkspace.name) : "";
            var p = realPos(), sel = wsel();
            if (ws) macWm.dispatch('hl.dsp.window.move({ workspace = "' + ws + '", follow = false, ' + sel + ' })');
            macWm.dispatch('hl.dsp.window.fullscreen_state({ internal = 0, client = 0, ' + sel + ' })');
            macWm.dispatch('hl.dsp.window.float({ action = "enable", ' + sel + ' })');
            macWm.dispatch('hl.dsp.window.set_prop({ prop = "no_anim", value = "1", ' + sel + ' })');
            macWm.dispatch('hl.dsp.window.resize({ x = ' + Math.round(tearW) + ', y = ' + Math.round(tearH) + ', "exact", ' + sel + ' })');
            macWm.dispatch('hl.dsp.window.move({ x = ' + p.x + ', y = ' + p.y + ', "exact", ' + sel + ' })');
            if (tearItem && tearItem.tl) tearItem.tl.activate();
            if (oldVisible) { oldSnap.scale = 1; oldSnap.opacity = 1; oldSnap.shown = true; oldOut.restart(); }
            // the real window appears exactly where its preview is, the preview fades off it
            ghostFade.restart();
        }
        function finishFollow() {
            following = false;
            tearing = false;
            if (tearAddr) macWm.dispatch('hl.dsp.window.set_prop({ prop = "no_anim", value = "0", ' + wsel() + ' })');
            tearAddr = "";
            if (!ghostFade.running) tearItem = null;
            else ghostFade.finished.connect(function () { if (!ui.tearing) ui.tearItem = null; });
        }
        function hyprOf(tl) {
            var v = macWm.toplevels.values;
            for (var i = 0; i < v.length; i++) if (v[i].wayland === tl) return v[i];
            return null;
        }
        function beginTear(item, src, homeX, homeY) {
            if (dragging) { dragTarget = dragIndex; endDrag(); }
            menuItem = null;
            tearItem = item; tearSrc = src; tearHomeX = homeX; tearHomeY = homeY;
            tearGhost.opacity = 1; tearGhost.zoom = 1;
            following = false; ghostFade.stop();
            tearAddr = "";
            if (item.kind === "win") {
                var h = hyprOf(item.tl), o = h ? h.lastIpcObject : null;
                tearAddr = h ? ("0x" + h.address.replace(/^0x/, "")) : "";
                var sw = dockGeo.sw, sh = dockGeo.sh;
                var w = (o && o.size) ? o.size[0] : (gsv.implicitWidth || 900);
                var hh = (o && o.size) ? o.size[1] : (gsv.implicitHeight || 600);
                // a fullscreen / huge window comes off as a comfortable floating size, like macOS restoring it
                var k = Math.min(1, (sw * 0.78) / w, (sh * 0.78) / hh);
                tearW = Math.round(w * k); tearH = Math.round(hh * k);
                // where it is now: if that's on screen here, a still copy will stand in for it at the hand-off
                var mon0 = macWm.monitorFor(win.modelData);
                oldSnap.shown = false; oldOut.stop();
                oldVisible = !!(o && o.at && o.workspace && mon0 && mon0.activeWorkspace && o.workspace.id === mon0.activeWorkspace.id);
                if (oldVisible) {
                    oldSnap.x = o.at[0] - dockGeo.sx; oldSnap.y = o.at[1] - dockGeo.sy;
                    oldSnap.width = o.size[0]; oldSnap.height = o.size[1];
                    oldSv.captureSource = item.tl;          // one still frame (live: false)
                }
            }
            tearing = true;
        }
        function endTear() {
            if (!tearing) return;
            // a window: let go wherever the pointer is — it simply stays there
            if (tearAddr && (following || tearY < activeTop - 30)) {
                if (!following) handoff();
                finishFollow();
                justDragged = true;
                Qt.callLater(function () { ui.justDragged = false; });
                return;
            }
            tearing = false;
            justDragged = true;
            Qt.callLater(function () { ui.justDragged = false; });
            if (tearY < activeTop - 30) {
                tearLaunch.item = tearItem;
                tearLaunch.restart();               // enlarge + fade, then open / focus
            } else {
                // back on the Dock: the preview flies home and the window fades back in where it was
                tearHome.restart();                 // back to its place
            }
        }

        function pinnedCount() {
            var n = 0;
            for (var i = 0; i < root.items.length; i++) {
                var it = root.items[i];
                if (it.kind === "app" && it.pinned && !it.special) n++;
                else break;
            }
            return n;
        }
        function naturalCenter(i) {
            var c = rep.itemAt(i);
            return c ? row.mapToItem(ui, c.x + c.width / 2, 0).x : 0;
        }
        function beginDrag(index, key, pressX, shiftW) {
            menuItem = null;
            dragIndex = index;
            dragTarget = index;
            dragKey = key;
            dragPressX = pressX;
            dragDelta = 0;
            dragShiftW = shiftW;
            dragging = true;
        }
        function dragUpdate(absX) {
            dragDelta = absX - dragPressX;
            var center = naturalCenter(dragIndex) + dragDelta;
            var P = pinnedCount(), t = 0;
            for (var j = 0; j < P; j++) {
                if (j === dragIndex) continue;
                if (naturalCenter(j) < center) t++;
            }
            dragTarget = t;
        }
        function shiftFor(i) {
            if (dragIndex < i && i <= dragTarget) return -dragShiftW;
            if (dragTarget <= i && i < dragIndex) return dragShiftW;
            return 0;
        }
        function endDrag() {
            var from = dragIndex, to = dragTarget;
            dragging = false;
            dragKey = "";
            dragIndex = -1;
            dragTarget = -1;
            dragDelta = 0;
            justDragged = true;
            Qt.callLater(function () { ui.justDragged = false; });
            if (to !== from) root.reorderPinned(from, to);
        }

        SequentialAnimation {
            id: tearLaunch
            property var item: null
            ParallelAnimation {
                NumberAnimation { target: tearGhost; property: "zoom"; to: tearGhost.isWin ? 2.0 : 2.6; duration: 460; easing.type: Easing.OutQuint }
                NumberAnimation { target: tearGhost; property: "opacity"; to: 0; duration: 460; easing.type: Easing.OutCubic }
                NumberAnimation { target: tearGhost; property: "wob"; to: 0; duration: 200 }
            }
            ScriptAction { script: { if (tearLaunch.item) root.activate(tearLaunch.item, false); ui.tearItem = null; } }
        }
        ParallelAnimation {
            id: tearHome
            NumberAnimation { target: ui; property: "tearX"; to: ui.tearHomeX; duration: 420; easing.type: Easing.OutQuint }
            NumberAnimation { target: ui; property: "tearY"; to: ui.tearHomeY; duration: 420; easing.type: Easing.OutQuint }
            NumberAnimation { target: tearGhost; property: "wob"; to: 0; duration: 200 }
            onFinished: { ui.tearItem = null; ui.tearAddr = ""; }
        }

        readonly property bool tucked: wantsHide && !revealed && !menuOpen && !dragging && !tearing
        readonly property real refLeft: (width - root.totalW0) / 2
        readonly property real activeTop: height - root.margin - root.bgHeight
                                          - root.iconSize * (root.effMag - 1) - 12
        readonly property bool active: dragging || (hh.hovered && hh.point.position.y > activeTop && !tucked)
        property real strength: active ? 1 : 0
        Behavior on strength { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }

        HoverHandler {
            id: hh
            onPointChanged: if (hovered && !ui.dragging) ui.mx = point.position.x
            onHoveredChanged: {
                if (hovered) { hideTimer.stop(); ui.revealed = true; }
                else hideTimer.restart();
            }
        }
        Timer { id: hideTimer; interval: root.hideDelay; onTriggered: if (!ui.dragging) ui.revealed = false }

        // ── Liquid Glass backdrop: wallpaper + the live windows behind the Dock, in screen coordinates ──
        // Built from per-window captures (not a screen capture) so the Dock never ends up refracting itself.
        Loader {
            id: glassBackdrop
            active: root.liquidActive
            sourceComponent: Item {
                id: bd
                x: 0
                y: -(dockGeo.sh - ui.height)
                width: dockGeo.sw
                height: dockGeo.sh

                // placeholder until a wallpaper loads: deliberately colourful so a missing wallpaper is obvious
                Rectangle {
                    anchors.fill: parent
                    color: AuditTheme.Theme.surface
                }
                // Bind the image directly to Ryogami's current poster.
                // The old hidden wpNext -> wpShown hand-off could remain
                // on the previous image when the hidden loader didn't fire.
                Image {
                    id: wpShown
                    anchors.fill: parent
                    source: root.fileUrl(root.wallpaperFor(dockGeo.sname))
                    visible: status === Image.Ready
                    fillMode: Image.PreserveAspectCrop
                    asynchronous: true
                    sourceSize.width: bd.width
                    smooth: true
                    onStatusChanged: {
                        if (status === Image.Error)
                            console.warn("[gokko-niri] Dock poster failed:", source);
                    }
                }
                // animated wallpaper: plays behind the Dock glass only while Real-time glass is on
                MacParts.LiveWall {
                    anchors.fill: parent
                    video: root.bar ? root.bar.glassVideo : ""
                    live: root.glassLive
                    paused: !!root.bar && (root.bar.gaming || root.bar.screenCovered[dockGeo.sname] === true)
                }

                ListModel { id: wm }
                Repeater {
                    model: wm
                    delegate: Item {
                        id: gw
                        required property string addr
                        required property real wx
                        required property real wy
                        required property real ww
                        required property real wh
                        required property real wz
                        required property bool gone      // window closed / left this workspace: hidden at once, its capture is released shortly after
                        x: wx; y: wy; width: ww; height: wh; z: wz
                        visible: !gone                    // a window of the workspace we just left must not linger behind the Dock
                        // the capture itself is kept 300 ms after the window is gone, so a frame that is in flight can finish
                        // (destroying a capture mid-frame is what made the compositor drop the Wayland connection)
                        property bool released: false
                        onGoneChanged: { if (gone) relTimer.restart(); else { relTimer.stop(); released = false; } }
                        Timer { id: relTimer; interval: 300; onTriggered: gw.released = true }
                        // the closing window's own capture stops the moment Hyprland announces the close
                        readonly property bool closing: !!root.hub && root.hub.closingWins[String(addr).replace(/^0x/, "")] === true
                        readonly property var tl: { if (!root.hub || released || closing) return null; var t = root.hub.tlTick; return root.hub.tlFor(addr); }
                        // does this window reach the glass (Dock + the backdrop margin the refraction / blur read from)?
                        readonly property real dockTop: dock.y + bd.height - ui.height
                        readonly property bool overlap: x < dock.x + dock.width + 100 && x + width > dock.x - 100
                            && y < dockTop + dock.height + 100 && y + height > dockTop - 100
                        // only keep capturing windows that actually reach the Dock (+ refraction margin)
                        // real-time: EVERY visible window stays captured (also while the Dock is tucked and for windows far from the Dock), so a window
                        // dragged over the Dock or a revealed Dock never starts from the bare wallpaper
                        readonly property bool nearNow: root.glassRT || (!ui.tucked
                            && x < dock.x + dock.width + 48 && x + width > dock.x - 48
                            && y < dockTop + dock.height + 48
                            && y + height > dockTop - 48)
                        // a capture is only torn down 2.5 s after the window left the dock area: creating / destroying
                        // live window captures every time a window brushes past the dock is what the compositor can choke on
                        property bool near: false
                        onNearNowChanged: { if (nearNow) { nearHold.stop(); near = true; } else nearHold.restart(); }
                        Component.onCompleted: near = nearNow
                        Timer { id: nearHold; interval: 2500; onTriggered: gw.near = gw.nearNow }
                        Loader {
                            anchors.fill: parent
                            active: gw.near && !gw.released
                            sourceComponent: ScreencopyView {
                                id: sc
                                captureSource: gw.tl
                                // Real-time glass ON: a window that reaches the Dock STREAMS (live: every frame the compositor renders), windows
                                // elsewhere refresh at 5 Hz so they are fresh the moment they slide under the Dock. Opening / closing windows no
                                // longer freeze the glass: only the closing window's own capture stops.
                                // Real-time glass OFF: the old behaviour (15 fps polling, paused while windows open / close).
                                readonly property bool canRun: root.glassRT
                                    ? !(root.hub && root.hub.captureQuiet) && !(root.bar && root.bar.gaming) && !gw.gone && !gw.closing
                                    : (!root.glassHold && !ui.tucked)
                                live: root.glassRT && canRun && gw.overlap && !ui.tucked
                                Timer {
                                    interval: root.glassRT ? (gw.overlap ? 33 : 200) : 66
                                    repeat: true
                                    running: win.visible && sc.canRun && !sc.live && sc.captureSource !== null
                                    onTriggered: if (typeof sc.captureFrame === "function") sc.captureFrame()
                                }
                                onCaptureSourceChanged: { if (captureSource !== null && sc.canRun) firstShot.restart(); }
                                Timer {
                                    id: firstShot
                                    interval: 60
                                    onTriggered: { if (sc.captureSource !== null && !sc.live && sc.canRun && typeof sc.captureFrame === "function") sc.captureFrame(); }
                                }
                            }
                        }
                    }
                }

                function sync() {
                    var mon = null;
                    for (var i = 0; i < root.monData.length; i++)
                        if (root.monData[i].name === dockGeo.sname) mon = root.monData[i];
                    if (!mon) return;
                    var ws = [mon.activeWorkspace ? mon.activeWorkspace.id : -999];
                    if (mon.specialWorkspace && mon.specialWorkspace.id !== 0) ws.push(mon.specialWorkspace.id);
                    var zoneTop = bd.height - win.height;
                    var want = {};
                    var cs = root.glassClients;
                    for (var c = 0; c < cs.length; c++) {
                        var cl = cs[c];
                        if (!cl.mapped || cl.hidden || cl.monitor !== mon.id || ws.indexOf(cl.workspace.id) < 0) continue;
                        var x = cl.at[0] - mon.x, y = cl.at[1] - mon.y, w = cl.size[0], h = cl.size[1];
                        if (x + w <= 0 || x >= bd.width || y + h <= zoneTop || y >= bd.height) continue;
                        var z = cl.floating ? 100 - Math.min(cl.focusHistoryID, 90) : 0;   // floating on top, most recently focused highest
                        want[cl.address] = { addr: cl.address, wx: x, wy: y, ww: w, wh: h, wz: z, gone: false };
                    }
                    for (var j = wm.count - 1; j >= 0; j--) {
                        var a = wm.get(j).addr;
                        if (want[a] === undefined) { if (!wm.get(j).gone) { wm.setProperty(j, "gone", true); sweep.restart(); } }
                        else { wm.set(j, want[a]); delete want[a]; }
                    }
                    for (var k in want) wm.append(want[k]);
                    bd.lastCount = wm.count;
                }
                Timer {
                    id: sweep
                    interval: 600
                    onTriggered: { for (var q = wm.count - 1; q >= 0; q--) if (wm.get(q).gone) wm.remove(q); bd.lastCount = wm.count; }
                }
                property int lastCount: -1
                Connections {
                    target: root
                    function onGlassClientsChanged() { bd.sync(); }
                    function onMonDataChanged() { bd.sync(); }
                }
                Component.onCompleted: sync()
            }
        }

        Item {
            id: maskItem
            x: ui.menuOpen ? 0 : dock.x
            width: ui.menuOpen ? ui.width : dock.width
            y: ui.menuOpen ? 0 : (ui.tucked ? ui.height - 3 : (hh.hovered ? ui.activeTop : dock.y))
            height: ui.height - y
        }

        Item {
            id: dock
            width: row.width + root.hPad * 2
            height: root.bgHeight
            anchors.horizontalCenter: parent.horizontalCenter
            y: ui.height - root.margin - height + (ui.tucked ? height + root.margin + 6 : 0)
            Behavior on y { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }

            // ── Apple Liquid Glass: real-time refraction of the backdrop (see liquidglass.frag) ──
            Loader {
                id: glassLayer
                anchors.fill: parent
                active: root.liquidActive          // exactly as before: runs on the shared shader until dockglass.frag is built, then swaps
                sourceComponent: Item {
                    id: dg
                    // wallpaper's dominant colour: the edge light leans toward it (slides to the new colour when the wallpaper changes)
                    property color edgeCol: AuditTheme.Theme.outlineVariant
                    Behavior on edgeCol { ColorAnimation { duration: 450; easing.type: Easing.OutCubic } }
                    // blurring at half resolution is visually identical for radii >= 8 px and costs a quarter of the GPU work
                    readonly property real ds: root.glassBlur >= 8 ? 0.5 : 1.0
                    readonly property real bn: root.glassBlur * 1.5 * ds / 64.0
                    readonly property real margin: 72      // extra backdrop captured around the Dock (refraction + blur reach)
                    readonly property real padPx: root.dockGlassNew ? 30 : 10   // shader item padding (shadow room); dockglass.frag needs >= 30, the shared shader keeps its original 10
                    ShaderEffectSource {
                        id: bsrc
                        sourceItem: glassBackdrop.item
                        hideSource: true
                        live: !ui.tucked
                        visible: false
                        sourceRect: Qt.rect(dock.x - parent.padPx - parent.margin,
                                            dock.y + (dockGeo.sh - ui.height) - parent.padPx - parent.margin,
                                            dock.width + 2 * (parent.padPx + parent.margin),
                                            dock.height + 2 * (parent.padPx + parent.margin))
                        textureSize: Qt.size(Math.max(1, Math.round(sourceRect.width * dg.ds)), Math.max(1, Math.round(sourceRect.height * dg.ds)))
                    }
                    MultiEffect {
                        id: bblurFx
                        source: bsrc
                        width: bsrc.sourceRect.width * dg.ds; height: bsrc.sourceRect.height * dg.ds
                        blurEnabled: true
                        blurMax: 64
                        blur: Math.min(1.0, dg.bn)
                        autoPaddingEnabled: false
                        visible: false
                    }
                    // real Gaussian pre-blur of the backdrop (Qt MultiEffect): the glass shader refracts THIS texture,
                    // so there are no sampled copies of the background any more
                    ShaderEffectSource {
                        id: bblur
                        sourceItem: bblurFx
                        live: !ui.tucked
                        visible: false
                    }
                    MultiEffect {
                        id: bblur2Fx
                        source: bblur
                        width: bsrc.sourceRect.width * dg.ds; height: bsrc.sourceRect.height * dg.ds
                        blurEnabled: dg.bn > 1.0
                        blurMax: 64
                        blur: Math.max(0.0, Math.min(1.0, dg.bn - 1.0))
                        autoPaddingEnabled: false
                        visible: false
                    }
                    // second Gaussian pass: only active when the slider goes past a single pass's 64 px limit
                    ShaderEffectSource {
                        id: bblur2
                        // the 2nd pass is a pure copy unless the blur radius exceeds one pass: skip it then (same pixels, one GPU pass less)
                        sourceItem: dg.bn > 1.0 ? bblur2Fx : null
                        live: !ui.tucked
                        visible: false
                    }
                    ShaderEffect {
                        id: glassFx
                        x: -padPx; y: -padPx
                        width: dock.width + 2 * padPx
                        height: dock.height + 2 * padPx
                        fragmentShader: root.dockGlassUrl
                        onStatusChanged: {
                            console.log("[macdock-glass] shader status:", status, "(0 = compiled, 1 = uncompiled, 2 = error)", log);
                            if (status === ShaderEffect.Error) {
                                // the Dock's own shader failed to load: drop back to the shared one; only if THAT fails too, give up on Liquid Glass
                                if (root.dockGlassNew) root.dockGlassState = "failed";
                                else root.glassState = "failed";
                            }
                        }
                        // dockglass.frag only (ignored by liquidglass.frag): rgb = wallpaper colour, a = how strongly the edge light follows it
                        property vector4d edgeTint: Qt.vector4d(dg.edgeCol.r, dg.edgeCol.g, dg.edgeCol.b, root.dockGlassNew ? 0.5 : 0)

                        property variant src: dg.bn > 1.0 ? bblur2 : bblur
                        property real padPx: parent.padPx
                        property vector2d itemSize: Qt.vector2d(width, height)
                        property vector2d glassSize: Qt.vector2d(dock.width, dock.height)
                        property vector2d srcSize: Qt.vector2d(bsrc.sourceRect.width, bsrc.sourceRect.height)
                        property vector2d srcOffset: Qt.vector2d(parent.margin, parent.margin)
                        property real pad: padPx
                        property real radius: root.cornerRadius
                        property real bezel: Math.min(dock.height * 0.36, 26)
                        property real thickness: 30 * root.glassLiquid
                        property real dispersion: 0.06 * root.glassLiquid
                        property real magnify: 0.08 * root.glassLiquid
                        property real rim: root.glassRim * 0.20
                        property real grain: root.glassGrain * 0.3     // quieter noise on the Dock glass
                        property real blurPx: 1.5            // tiny residual smoothing; the real blur is the MultiEffect pre-pass
                        property real tintMix: root.glassOpacity * 0.55
                        property real saturation: 1.25
                        property real dark: root.dockDark ? 1 : 0
                        property real debug: root.glassDebug ? 1 : 0
                        // Keep the Dock glass clean: no drop shadow.
                        property real shadowAmt: 0
                        property real rimTint: 0
                        property real ringW: 0
                    }
                }
            }

            HyperionShape.StyleRect {
                visible: !root.liquidActive
                anchors.fill: parent
                radius: root.cornerRadius
                color: Qt.alpha(AuditTheme.Theme.surfaceContainerLow, root.glassOpacity)
                border.width: 0.35
                border.color: AuditTheme.Theme.outlineVariant

                HyperionShape.StyleRect {
                    anchors.fill: parent
                    anchors.margins: 0.35
                    radius: parent.radius - 0.35
                    color: "transparent"
                    border.width: 0.25
                    border.color: AuditTheme.Theme.outlineVariant
                }
            }

            // Control Center style border (same colour logic, follows the wallpaper), but even on all four corners and subtler.
            // With dockglass.frag the edge is drawn by the shader (crisp light line + outer hairline), so this Canvas - which repaints
            // every frame the Dock changes width while icons magnify - is not even created. It stays for Normal Blur and as the
            // fallback when the Dock's own shader is unavailable.
            Loader {
                anchors.fill: parent
                active: !(root.liquidActive && root.dockGlassNew)
                sourceComponent: MacParts.CornerBorder {
                    anchors.fill: parent
                    cornerR: root.cornerRadius
                    dark: root.dockDark
                    tint: root.bar ? root.bar.menuBorderColor : AuditTheme.Theme.outlineVariant
                    amount: 0.12
                    lineW: 0.35
                    fade: false
                }
            }

            Row {
                id: row
                spacing: root.spacing
                height: root.iconSize
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom
                anchors.bottomMargin: root.bottomPad

                Repeater {
                    id: rep
                    model: dockModel

                    delegate: Item {
                        id: cell
                        required property string key
                        required property int index
                        readonly property var modelData: root.itemMap[key] || ({ kind: "sep", key: key, nA: 0, nS: 0 })
                        readonly property bool isSep: modelData.kind === "sep"
                        readonly property bool canDrag: !isSep && modelData.pinned === true && !modelData.special
                        readonly property bool torn: ui.tearing && ui.tearItem && !isSep && ui.tearItem.key === modelData.key
                        opacity: (torn ? 0.3 : (isDragged ? 0.92 : 1)) * (leavingCell ? appear : 1)
                        Behavior on opacity { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                        readonly property bool isDragged: ui.dragging && modelData.key === ui.dragKey

                        // app cells always show their plain icon; only window cells show a live preview
                        // (with the app's icon as a badge), grouped next to the Trash
                        readonly property var thumbWin: (!isSep && modelData.kind === "win") ? modelData.tl : null
                        // the capture only restarts when the window itself changes — refreshed Dock data hands the cell
                        // the same window again, and re-binding it used to blank the live preview for ~2 s
                        property var heldTl: null
                        readonly property string winAddr: { if (!thumbWin) return ""; var h = ui.hyprOf(thumbWin); return h ? String(h.address).replace(/^0x/, "") : ""; }
                        readonly property bool closingWin: winAddr !== "" && root.hub && root.hub.closingWins[winAddr] === true
                        onThumbWinChanged: if (thumbWin !== heldTl) heldTl = thumbWin
                        readonly property bool useThumb: thumbWin !== null
                        readonly property bool thumbReady: useThumb && (sv.hasContent === undefined || sv.hasContent === true)

                        property real dx: {
                            if (!ui.dragging || isSep) return 0;
                            if (isDragged) return ui.dragDelta;
                            return ui.shiftFor(index);
                        }
                        Behavior on dx {
                            enabled: !cell.isDragged
                            NumberAnimation { duration: 160; easing.type: Easing.OutCubic }
                        }
                        transform: Translate { x: cell.dx }
                        z: isDragged ? 100 : 0

                        readonly property bool leavingCell: modelData.leaving === true
                        property real appear: modelData.fresh ? 0 : 1
                        Behavior on appear { NumberAnimation { duration: cell.leavingCell ? root.leaveMs : 320; easing.type: cell.leavingCell ? Easing.InOutCubic : Easing.OutCubic } }
                        Component.onCompleted: { heldTl = thumbWin; Qt.callLater(function () { cell.appear = cell.leavingCell ? 0 : 1; cell.bounceStep(); }); }
                        onLeavingCellChanged: appear = leavingCell ? 0 : 1
                        enabled: !leavingCell

                        readonly property real c0: modelData.nA * (root.iconSize + root.spacing)
                                                   + modelData.nS * (root.sepWidth + root.spacing)
                                                   + (isSep ? root.sepWidth : root.iconSize) / 2
                        readonly property real s: {
                            if (isSep) return 1;
                            var dist = Math.abs(ui.mx - ui.refLeft - cell.c0);
                            var R = root.magRadius;
                            var f = dist < R ? 0.5 * (1 + Math.cos(Math.PI * dist / R)) : 0;
                            return 1 + (root.effMag - 1) * f * ui.strength;
                        }

                        width: isSep ? root.sepWidth * appear : root.iconSize * s * appear
                        height: root.iconSize

                        Rectangle {
                            visible: cell.isSep
                            width: 1
                            height: root.iconSize * 0.85
                            anchors.centerIn: parent
                            color: root.dockDark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(0, 0, 0, 0.22)
                        }

                        Image {
                            id: img
                            visible: false
                            property real lift: 0
                            width: root.iconSize * cell.s * cell.appear
                            height: width
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: lift
                            property string preferredIconSource: cell.isSep ? "" : root.gokkoIconSrc(cell.modelData)
                            property bool iconLoadFailed: false
                            source: cell.isSep ? "" : (iconLoadFailed
                                ? ("file://" + root.logoPath) : preferredIconSource)
                            onPreferredIconSourceChanged: iconLoadFailed = false
                            onStatusChanged: {
                                if (!cell.isSep && status === Image.Error && !iconLoadFailed) {
                                    console.warn("[gokko-icons] failed to load " + source);
                                    iconLoadFailed = true;
                                }
                            }
                            onSourceChanged: {
                                if (!cell.isSep && cell.modelData)
                                    console.log("[gokko-icons] "
                                        + String(cell.modelData.appId || cell.modelData.name || "unknown")
                                        + " -> " + source);
                            }
                            sourceSize: Qt.size(Math.ceil(root.iconSize * root.magnification * 1.25),
                                                Math.ceil(root.iconSize * root.magnification * 1.25))
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            mipmap: true
                            asynchronous: true
                        }
                        MultiEffect {
                            visible: !cell.isSep && !cell.thumbReady
                            source: img
                            anchors.fill: img
                            shadowEnabled: true
                            shadowColor: "black"
                            shadowOpacity: 0.32
                            shadowBlur: 0.55
                            shadowVerticalOffset: 3
                            // icon tint: desaturate, then colourise (no shader build needed)
                            saturation: root.iconTint ? -0.75 * root.iconTintStrength : 0.0
                            colorization: root.iconTint ? 1.0 * root.iconTintStrength : 0.0
                            brightness: (ma.pressed ? -0.3 : 0.0) + (root.iconTint ? 0.14 * root.iconTintStrength : 0.0)
                            contrast: root.iconTint ? 0.04 * root.iconTintStrength : 0.0
                            colorizationColor: root.iconTintColor
                        }

                        // ── window thumbnail (same box as the icon, so magnification just works) ──
                        Item {
                            id: th
                            anchors.fill: img
                            // kept (almost) opaque while loading so the capture isn't paused by the renderer
                            visible: cell.useThumb
                            opacity: cell.thumbReady ? 1 : 0.01

                            HyperionShape.StyleRect {      // soft drop shadow
                                x: sv.x
                                y: sv.y + 3
                                width: sv.width
                                height: sv.height
                                radius: AuditTheme.Theme.designRadius(5, AuditTheme.Theme.cuts.small)
                                color: Qt.rgba(0, 0, 0, 0.32)
                            }
                            ScreencopyView {
                                id: sv
                                anchors.centerIn: parent
                                captureSource: (root.hub && !root.hub.windowCapture) ? null : cell.heldTl
                                // live only while the pointer is on the Dock (where you look at them); otherwise one fresh
                                // frame every 2 s — live previews of every window were ~8% CPU at idle
                                live: !ui.tucked && !root.previewHold && !cell.closingWin && hh.hovered
                                Timer {
                                    interval: 2000; repeat: true; triggeredOnStart: true
                                    running: !sv.live && !ui.tucked && !root.previewHold && !cell.closingWin && sv.captureSource !== null
                                    onTriggered: if (typeof sv.captureFrame === "function") sv.captureFrame()
                                }
                                readonly property real ar: (implicitWidth > 0 && implicitHeight > 0)
                                                           ? implicitWidth / implicitHeight : 4 / 3
                                width: Math.min(th.width, th.height * ar)
                                height: width / ar
                            }
                            HyperionShape.StyleRect {      // thin frame + pressed dimming
                                anchors.fill: sv
                                radius: AuditTheme.Theme.designRadius(3, AuditTheme.Theme.cuts.token)
                                color: ma.pressed ? Qt.rgba(0, 0, 0, 0.3) : "transparent"
                                border.width: 1
                                border.color: AuditTheme.Theme.outlineVariant
                            }
                        }
                        // small app icon in the corner, so you can tell which app the window belongs to
                        Image {
                            id: badge
                            visible: cell.thumbReady
                            width: img.width * 0.46
                            height: width
                            x: img.x + img.width - width + 3
                            y: img.y + img.height - height + 3
                            source: img.source
                            sourceSize: Qt.size(Math.ceil(root.iconSize * root.magnification * 0.6),
                                                Math.ceil(root.iconSize * root.magnification * 0.6))
                            fillMode: Image.PreserveAspectFit
                            smooth: true
                            mipmap: true
                        }

                        HyperionShape.StyleRect {
                            visible: !cell.isSep && cell.modelData.running && root.showIndicators
                            width: 4; height: 4; radius: AuditTheme.Theme.designRadius(2, AuditTheme.Theme.cuts.token)
                            color: root.dockDark ? Qt.rgba(1, 1, 1, 0.85) : Qt.rgba(0, 0, 0, 0.6)
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: cell.height + 3
                        }

                        // ── launch bounce ──
                        // Bounces while the app launches. When the app opens, the bounce in progress finishes its landing, then a
                        // couple of smaller bounces settle it back onto the Dock. Nothing plays while the Dock is tucked away.
                        readonly property bool wantBounce: !cell.isSep && root.bounceOnLaunch && root.launching[cell.modelData.key] !== undefined
                        property bool bounceShown: false          // a bounce was actually visible, so it deserves a settle
                        function bounceStep() {
                            if (ui.tucked) return;
                            if (cell.wantBounce) { cell.bounceShown = true; if (!bounceAnim.running && !settleAnim.running) bounceAnim.start(); }
                            else if (cell.bounceShown && !bounceAnim.running && !settleAnim.running) { cell.bounceShown = false; settleAnim.start(); }
                        }
                        onWantBounceChanged: bounceStep()
                        Connections {
                            target: ui
                            function onTuckedChanged() {
                                if (ui.tucked) {                       // dock slid away: drop the bounce, it must not poke out
                                    bounceAnim.stop(); settleAnim.stop(); img.lift = 0; cell.bounceShown = false;
                                } else cell.bounceStep();
                            }
                        }
                        SequentialAnimation {
                            id: bounceAnim
                            NumberAnimation { target: img; property: "lift"; to: root.iconSize * 0.42
                                              duration: 280; easing.type: Easing.OutCubic }
                            NumberAnimation { target: img; property: "lift"; to: 0
                                              duration: 280; easing.type: Easing.InCubic }
                            onFinished: cell.bounceStep()              // goes again while still launching, otherwise settles
                        }
                        SequentialAnimation {
                            id: settleAnim
                            NumberAnimation { target: img; property: "lift"; to: root.iconSize * 0.16
                                              duration: 170; easing.type: Easing.OutQuad }
                            NumberAnimation { target: img; property: "lift"; to: 0
                                              duration: 170; easing.type: Easing.InQuad }
                            NumberAnimation { target: img; property: "lift"; to: root.iconSize * 0.06
                                              duration: 120; easing.type: Easing.OutQuad }
                            NumberAnimation { target: img; property: "lift"; to: 0
                                              duration: 120; easing.type: Easing.InQuad }
                            onFinished: cell.bounceStep()              // relaunched while settling: bounce again
                        }

                        HyperionShape.StyleRect {
                            id: tip
                            visible: opacity > 0
                            opacity: (root.showLabels && !cell.isSep && ma.containsMouse && !ma.pressed && !ui.menuOpen && !ui.dragging) ? 1 : 0
                            Behavior on opacity { NumberAnimation { duration: 120 } }
                            z: 10
                            width: label.implicitWidth + 22
                            height: label.implicitHeight + 10
                            radius: AuditTheme.Theme.designRadius(9, AuditTheme.Theme.cuts.small)
                            color: AuditTheme.Theme.surfaceContainerHigh
                            border.width: 1
                            border.color: AuditTheme.Theme.outlineVariant
                            // dark hairline just outside, so the label keeps its edge over a bright window behind it
                            HyperionShape.StyleRect {
                                anchors.fill: parent
                                anchors.margins: -1
                                z: -1
                                radius: parent.radius + 1
                                color: "transparent"
                                border.width: 1
                                border.color: AuditTheme.Theme.outlineVariant
                            }
                            anchors.horizontalCenter: parent.horizontalCenter
                            y: cell.height - img.height - img.lift - height - 10

                            Text {
                                id: label
                                anchors.centerIn: parent
                                text: cell.isSep ? "" : ((cell.modelData.kind === "win" && cell.modelData.tl && cell.modelData.tl.title) ? cell.modelData.tl.title : cell.modelData.name)
                                color: AuditTheme.Theme.onSurface
                                font.pixelSize: 13
                                font.family: root.fontForWeight(Font.Normal, root.fontFamily)
                            }
                        }

                        MouseArea {
                            id: ma
                            visible: !cell.isSep
                            anchors.horizontalCenter: parent.horizontalCenter
                            anchors.bottom: parent.bottom
                            anchors.bottomMargin: -root.bottomPad
                            width: cell.width
                            height: img.height + root.bottomPad
                            hoverEnabled: true
                            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
                            property real pressX: 0

                            property real pressY: 0
                            onPressed: mouse => {
                                if (mouse.button === Qt.LeftButton) {
                                    var pp = ma.mapToItem(ui, mouse.x, mouse.y);
                                    pressX = pp.x; pressY = pp.y;
                                }
                            }
                            onPositionChanged: mouse => {
                                if (!(pressedButtons & Qt.LeftButton) || cell.isSep) return;
                                var ap = ma.mapToItem(ui, mouse.x, mouse.y);
                                // pulled up out of the Dock → tear the icon off (any app icon, pinned or running)
                                if (ui.tearing) { ui.tearX = ap.x; ui.tearY = ap.y; return; }
                                if (pressY - ap.y > 56 && (cell.modelData.kind === "app" || cell.modelData.kind === "win") && !cell.modelData.special) {
                                    var home = img.mapToItem(ui, img.width / 2, img.height / 2);
                                    ui.tearX = ap.x; ui.tearY = ap.y;
                                    ui.beginTear(cell.modelData, root.cellIconSrc(cell.modelData), home.x, home.y);
                                    return;
                                }
                                if (!cell.canDrag) return;
                                var ax = ap.x;
                                if (!ui.dragging) {
                                    if (Math.abs(ax - pressX) < 8) return;
                                    ui.beginDrag(cell.index, cell.modelData.key, pressX, cell.width + root.spacing);
                                }
                                if (cell.isDragged) ui.dragUpdate(ax);
                            }
                            onReleased: mouse => {
                                if (ui.tearing) { ui.endTear(); return; }
                                if (ui.dragging && cell.isDragged) ui.endDrag();
                            }
                            onClicked: mouse => {
                                if (ui.justDragged) return;
                                if (mouse.button === Qt.RightButton) {
                                    ui.menuCx = cell.mapToItem(ui, cell.width / 2, 0).x;
                                    ui.menuModel = root.menuFor(cell.modelData);
                                    ui.menuItem = cell.modelData;
                                } else {
                                    root.activate(cell.modelData, mouse.button === Qt.MiddleButton);
                                }
                            }
                        }
                    }
                }
            }
        }

        MouseArea {
            anchors.fill: parent
            z: 50
            visible: ui.menuOpen
            enabled: ui.menuOpen
            acceptedButtons: Qt.AllButtons
            onPressed: ui.menuItem = null
        }

        HyperionShape.StyleRect {
            id: menu
            z: 60
            visible: opacity > 0
            opacity: ui.menuOpen ? 1 : 0
            scale: ui.menuOpen ? 1 : 0.96
            transformOrigin: Item.Bottom
            Behavior on opacity { NumberAnimation { duration: 110 } }
            Behavior on scale { NumberAnimation { duration: 110; easing.type: Easing.OutCubic } }

            width: 230
            height: menuCol.height + 10
            x: Math.max(8, Math.min(ui.width - width - 8, ui.menuCx - width / 2))
            y: ui.height - root.margin - root.bgHeight - root.iconSize * (root.effMag - 1) - 14 - height
            radius: AuditTheme.Theme.designRadius(10, AuditTheme.Theme.cuts.small)
            color: AuditTheme.Theme.surfaceContainer
            border.width: 1
            border.color: AuditTheme.Theme.outlineVariant

            Column {
                id: menuCol
                x: 5
                y: 5
                width: parent.width - 10

                Repeater {
                    model: ui.menuModel

                    delegate: Item {
                        id: mi
                        required property var modelData
                        readonly property bool isSep: modelData.kind === "sep"
                        readonly property bool off: !isSep && modelData.disabled === true
                        readonly property bool armedNow: !isSep && modelData.confirm === true && ui.armed === modelData.label
                        width: menuCol.width
                        height: isSep ? 9 : 26

                        Rectangle {
                            visible: mi.isSep
                            anchors.verticalCenter: parent.verticalCenter
                            x: 6
                            width: parent.width - 12
                            height: 1
                            color: Qt.rgba(1, 1, 1, 0.14)
                        }
                        HyperionShape.StyleRect {
                            visible: !mi.isSep && !mi.off && mia.containsMouse
                            anchors.fill: parent
                            radius: AuditTheme.Theme.designRadius(5, AuditTheme.Theme.cuts.small)
                            color: mi.armedNow ? AuditTheme.Theme.error : root.accent
                        }
                        Text {
                            visible: !mi.isSep
                            x: 10
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 20
                            elide: Text.ElideRight
                            text: mi.isSep ? "" : (mi.armedNow ? I18n.tr("Click again to confirm") : I18n.tr(mi.modelData.label))
                            color: mi.off ? AuditTheme.Theme.onSurfaceVariant
                                : mia.containsMouse ? (mi.armedNow ? AuditTheme.Theme.onError : AuditTheme.Theme.onPrimary)
                                : AuditTheme.Theme.onSurface
                            font.pixelSize: 13
                            font.family: root.fontForWeight(Font.Normal, root.fontFamily)
                        }
                        MouseArea {
                            id: mia
                            anchors.fill: parent
                            enabled: !mi.isSep && !mi.off
                            hoverEnabled: true
                            onContainsMouseChanged: if (!containsMouse && ui.armed === mi.modelData.label) ui.armed = ""
                            onClicked: {
                                if (mi.modelData.confirm === true && ui.armed !== mi.modelData.label) { ui.armed = mi.modelData.label; return; }
                                var run = mi.modelData.run;
                                ui.menuItem = null;
                                if (run) run();
                            }
                        }
                    }
                }
            }
        }
    }
}

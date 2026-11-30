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
import "../lib/EmojiData.js" as EmojiData
import "../lib/I18n.js" as I18n
import "../lib/Fonts.js" as Fonts
import gokko as MacParts

Item {
    id: bd
    required property var controller
    required property var modelData
    property var outputSnapshot: null
    property bool panelsVisible: false
    readonly property var root: controller
    // never drawn on screen: only captured by the glass (a ShaderEffectSource ignores its source's own
    // opacity). Without this, window captures (e.g. Spotify's player) showed through the panel mid-animation.
    opacity: 0
    property bool hostShown: true      // false while the window hosting this backdrop is hidden (set by its Loader)
    property rect region: Qt.rect(0, 0, 0, 0)      // the glass that is on screen right now (set by its Loader); windows behind it stay live while recording
    x: 0; y: 0
    width: bdGeo.sw
    height: bdGeo.sh

    // hotplug-safe geometry: never re-binds sizes to a dying ShellScreen (see ScreenGeom.qml)
    MacParts.ScreenGeom { id: bdGeo; screen: bd.modelData }
    // This backdrop is also built inside the switcher and wallpaper-picker windows, while the
    // output snapshot lives in the bar window. A cross-window ShaderEffectSource crashed Quickshell
    // when an output was removed, so the snapshot only feeds a backdrop in its own window.
    readonly property bool snapUsable: !!(root.nativeBackdrop) && !!bd.outputSnapshot && bd.outputSnapshot.hasContent
        && bd.Window.window !== null && bd.Window.window === bd.outputSnapshot.Window.window

    Rectangle {
        z: -3
        anchors.fill: parent
        color: AuditTheme.Theme.surface
    }
    // Niri exposes whole-output screencopy, not the
    // per-window export used on Hyprland. Keep the output
    // aligned to the full monitor instead of constructing
    // it inside a zero-opacity miniature wrapper.
    ShaderEffectSource {
        z: -2
        anchors.fill: parent
        sourceItem: bd.snapUsable ? bd.outputSnapshot : null
        sourceRect: Qt.rect(0, 0, bd.width, bd.height)
        live: true
        visible: bd.snapUsable
    }
    Image {
        z: -2
        anchors.fill: parent
        visible: status === Image.Ready && !bd.snapUsable
        source: root.fileUrl(root.wallpaperFor(bdGeo.sname))
        fillMode: Image.PreserveAspectCrop
        asynchronous: true
        sourceSize.width: bd.width
        smooth: true
    }
    // Never refract a prior image of our own menu bar.
    Item {
        z: -1
        visible: bd.snapUsable
        x: 0; y: 0; width: bd.width; height: root.barHeight
        clip: true
        Image {
            anchors.top: parent.top
            width: bd.width; height: bd.height
            source: root.fileUrl(root.wallpaperFor(bdGeo.sname))
            fillMode: Image.PreserveAspectCrop
            asynchronous: true
            sourceSize.width: bd.width
            smooth: true
            visible: status === Image.Ready
        }
    }
    // animated wallpaper: plays behind the glass (menus, bar, Spotlight, switcher) only while "Animated wallpaper in glass" is on
    // (root.glassVideo is "" otherwise, and then no decoder exists at all)
    MacParts.LiveWall {
        z: -2
        anchors.fill: parent
        video: root.glassVideo
        live: true
        paused: root.gaming || root.screenCovered[bdGeo.sname] === true
    }

    // the desktop widgets (they sit on the desktop layer, below every window), drawn from the same
    // content as the real ones, so the glass shows them under the live windows
    Repeater {
        model: (root.hub && root.hub.widgets && Quickshell.screens.length > 0 && bdGeo.sname === Quickshell.screens[0].name)
               ? root.hub.widgets.model : null
        delegate: Item {
            id: mw
            required property string wid
            required property string wtype
            required property string wsrc
            required property string wstyle
            required property string wsize
            required property string wmode
            required property real wx
            required property real wy
            z: -1
            x: wx; y: wy
            width: root.hub.widgets.dims(wsize)[0]
            height: root.hub.widgets.dims(wsize)[1]
            MacParts.WidgetVisual {
                anchors.fill: parent
                host: root.hub.widgets
                wtype: mw.wtype; wstyle: mw.wstyle; wsize: mw.wsize; wmode: mw.wmode; wsrc: mw.wsrc
                sx: mw.x; sy: mw.y
                sname: bdGeo.sname; sw: bdGeo.sw; sh: bdGeo.sh
            }
        }
    }

    ListModel { id: wm }
    Repeater {
        id: wrep
        model: wm
        delegate: Item {
            id: gw
            required property string addr
            required property real wx
            required property real wy
            required property real ww
            required property real wh
            required property real wz
            required property bool gone      // window closed: capture is released first, the item is swept shortly after
            property alias cap: sv
            x: wx; y: wy; width: ww; height: wh; z: wz
            readonly property var tl: { if (!root.hub || gone) return null; var t = root.hub.tlTick; return root.hub.tlFor(addr); }
            // behind the glass that is on screen right now (popover / panel + refraction margin)?
            readonly property bool onGlass: bd.region.width > 0 && x < bd.region.x + bd.region.width && x + width > bd.region.x
                                            && y < bd.region.y + bd.region.height && y + height > bd.region.y
            ScreencopyView {
                id: sv
                anchors.fill: parent
                captureSource: gw.tl
                // While a screen recording / screen share runs the window captures sit out (root.captureQuiet). `hush` follows it
                // with a random 0.6 s spread, so dozens of captures never start or stop in the same instant (that burst, with a
                // recorder pulling frames at the same time, is what the compositor choked on).
                property bool hush: root.captureQuiet
                property int misses: 0
                Connections {
                    target: root
                    function onCaptureQuietChanged() { hushT.interval = 20 + Math.random() * 600; hushT.restart(); }
                }
                Timer { id: hushT; onTriggered: sv.hush = root.captureQuiet }
                // REAL-TIME: with glassRealtime every capture stays live all the time, so a popover opens on
                // frames that are already current and nothing is torn down / restarted when it opens (the restart
                // is what used to show the bare wallpaper first). Backdrops that live in a window which is
                // hidden right now (Spotlight, switcher, ...) are only kept warm with slow single captures.
                // While recording only the windows behind visible glass stay live (so the glass is real-time exactly where you see it,
                // e.g. a video behind the Control Center), every other window sits out.
                live: !gw.gone && !root.captureHeld && bd.hostShown && (!sv.hush || gw.onGlass) && (root.glassRealtime || bd.panelsVisible)
                onCaptureSourceChanged: {
                    // a brand-new capture grabs its first frame immediately instead of waiting for the timer
                    // (a short delay: asking before the capture context exists only logged "no recording context is ready")
                    sv.misses = 0;
                    if (captureSource !== null && !live && !sv.hush && !root.captureHeld) firstShot.restart();
                }
                Timer {
                    id: firstShot
                    interval: 90
                    onTriggered: { if (sv.captureSource !== null && !sv.live && typeof sv.captureFrame === "function") sv.captureFrame(); }
                }
                // single captures: hidden backdrops stay warm once a second (their window goes live the moment it opens);
                // while recording only a backdrop that is actually on screen refreshes, slowly
                Timer {
                    interval: sv.misses >= 4 ? 8000
                              : sv.hush ? 1500
                              : bd.hostShown ? 250 : 1000
                    repeat: true
                    running: !root.captureHeld && !sv.live && sv.captureSource !== null
                             && (!sv.hush || (bd.hostShown && (bd.panelsVisible)))
                    onTriggered: {
                        sv.misses = sv.hasContent ? 0 : sv.misses + 1;
                        if (typeof sv.captureFrame === "function") sv.captureFrame();
                    }
                }
            }
        }
    }

    // take a brand-new frame of every window (after the bar changed size and the windows moved / resized)
    function recapture() {
        for (var q = 0; q < wrep.count; q++) {
            var it = wrep.itemAt(q);
            if (it && it.cap && it.cap.captureSource !== null && typeof it.cap.captureFrame === "function") it.cap.captureFrame();
        }
    }
    Connections {
        target: root
        function onBarRelayout() { bd.sync(); bd.recapture(); }
    }
    function sync() {
        var mon = null, i;
        for (i = 0; i < root.monData.length; i++)
            if (root.monData[i].name === bdGeo.sname) mon = root.monData[i];
        if (!mon) return;
        var ws = [mon.activeWorkspace ? mon.activeWorkspace.id : -999];
        if (mon.specialWorkspace && mon.specialWorkspace.id !== 0) ws.push(mon.specialWorkspace.id);
        var zoneBottom = bd.height;
        var want = {};
        var cs = root.glassClients;
        for (var c = 0; c < cs.length; c++) {
            var cl = cs[c];
            if (!cl.mapped || cl.hidden || cl.monitor !== mon.id || ws.indexOf(cl.workspace.id) < 0) continue;
            var x = cl.at[0] - mon.x, y = cl.at[1] - mon.y, w = cl.size[0], h = cl.size[1];
            if (x + w <= 0 || x >= bd.width || y + h <= 0 || y >= zoneBottom) continue;
            var z = cl.floating ? 100 - Math.min(cl.focusHistoryID, 90) : 0;
            want[cl.address] = { addr: cl.address, wx: x, wy: y, ww: w, wh: h, wz: z, gone: false };
        }
        for (var j = wm.count - 1; j >= 0; j--) {
            var a = wm.get(j).addr;
            if (want[a] === undefined) { if (!wm.get(j).gone) { wm.setProperty(j, "gone", true); sweep.restart(); } }
            else { wm.set(j, want[a]); delete want[a]; }
        }
        for (var k in want) wm.append(want[k]);
    }
    // a closed window first lets go of its capture (gone → captureSource null), the item itself is removed a moment later
    Timer {
        id: sweep
        interval: 600
        onTriggered: { for (var q = wm.count - 1; q >= 0; q--) if (wm.get(q).gone) wm.remove(q); }
    }
    Connections {
        target: root
        function onGlassClientsChanged() { bd.sync(); }
        function onMonDataChanged() { bd.sync(); }
    }
    Component.onCompleted: sync()
}

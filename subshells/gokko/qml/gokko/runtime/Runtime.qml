pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import "../../macshell"
import "../../macshell/CaptureGate.js" as CaptureGate

// Gokko's stand-in for MacShell's shell.qml: the one shared hub MacBar, MacDock,
// ClockApp and AboutApp read through their `hub` property. It keeps upstream's
// member names and capture gating, but reads windows through the Wm-backed
// Hyprland facade, the wallpaper from Ryogami, notifications from Ryoku's
// server, and colours and light/dark from Ryoku Settings. Each part loads only
// while one of Gokko's entries uses it.
Singleton {
    id: hub

    // ── who uses which part (entries count themselves in and out) ──
    property int barUsers: 0
    property int dockUsers: 0
    property int dockShown: 0
    property int launcherUsers: 0
    property int clipboardUsers: 0
    property int sidebarUsers: 0
    property int wallpaperUsers: 0
    property int switcherUsers: 0
    property int osdUsers: 0
    property int fullUsers: 0
    property bool settingsRequested: false

    readonly property bool spotlightWanted: launcherUsers > 0 || clipboardUsers > 0
    // Parts drawn on MacBar's per-screen windows that are not the bar itself.
    readonly property bool layerWanted: sidebarUsers > 0 || wallpaperUsers > 0 || switcherUsers > 0 || osdUsers > 0
    readonly property bool barWanted: barUsers > 0 || dockUsers > 0 || spotlightWanted || layerWanted || fullUsers > 0 || settingsRequested

    // ── the parts, under the names MacShell's files use ──
    readonly property var bar: barLoader.item
    readonly property var dock: dockLoader.item
    readonly property var clock: clockLoader.item
    readonly property var about: aboutLoader.item
    readonly property var widgets: null
    readonly property var desktop: null
    function openSettings(pane) {
        hub.settingsRequested = true;
        if (hub.dock)
            hub.dock.openPrefs(pane);
    }

    FontLoader { id: uiFontLoader; source: Qt.resolvedUrl("../../macshell/assets/fonts/OpenRunde-Regular.otf") }
    FontLoader { id: uiBoldFontLoader; source: Qt.resolvedUrl("../../macshell/assets/fonts/OpenRunde-Semibold.otf") }
    readonly property string boldFontFamily: uiBoldFontLoader.status === FontLoader.Ready ? uiBoldFontLoader.name : "Open Runde Semibold"

    // ── the wallpaper the glass refracts: Ryogami's, resolved to a still image ──
    readonly property string wallpaperInput: String(Ryoku.Session.wallpaper || "")
    readonly property string wallpaperResolver: decodeURIComponent(
        String(Qt.resolvedUrl("../../../bin/resolve-wallpaper.sh")).replace(/^file:\/\//, ""))
    property string hostWallpaper: ""
    readonly property var wallpaperMap: hub.hostWallpaper === "" ? ({}) : ({ "wallpaper.default": hub.hostWallpaper })
    // MacShell asks for a fresh lookup; Ryogami's wallpaper is already followed live.
    function refreshWallpaper() {
    }
    function resolvePoster() {
        if (posterProc.running)
            posterProc.running = false;
        if (hub.wallpaperInput === "") {
            hub.hostWallpaper = "";
            return;
        }
        posterProc.command = ["sh", hub.wallpaperResolver, hub.wallpaperInput, Ryoku.Session.livePoster];
        posterProc.running = true;
    }
    onWallpaperInputChanged: hub.resolvePoster()
    Component.onCompleted: hub.resolvePoster()
    Process {
        id: posterProc
        stdout: StdioCollector {
            onStreamFinished: hub.hostWallpaper = text.trim().split("\n")[0] || ""
        }
        stderr: StdioCollector {
            onStreamFinished: if (text.trim() !== "") console.warn("[gokko] wallpaper:", text.trim())
        }
    }

    // set by MacBar / MacDock (Binding elements) when their glass needs live data
    property bool barWantsGeo: false
    property bool dockWantsGeo: false
    property bool barWantsWallpaper: false
    property bool dockWantsWallpaper: false
    property bool widgetsWantWallpaper: false

    // ── screen recording / screen sharing: the window captures sit out (upstream shell.qml) ──
    property bool captureQuiet: false
    readonly property bool wantQuiet: hub.bar ? (hub.bar.recording || hub.bar.recRun || hub.bar.privacy.share.length > 0) : false
    onWantQuietChanged: {
        if (wantQuiet) {
            quietRelease.stop();
            captureQuiet = true;
        } else {
            quietRelease.restart();
        }
    }
    Timer { id: quietRelease; interval: 1500; onTriggered: hub.captureQuiet = false }

    readonly property bool gaming: hub.bar ? hub.bar.gaming : false
    readonly property bool windowCapture: hub.dock ? hub.dock.windowCapture : false
    property bool churn: false
    readonly property bool captureHold: churn || !windowCapture || gaming
    readonly property bool glassHold: (churn && Quickshell.env("MACSHELL_CHURNPAUSE") !== "0") || storm || preClose || gaming
    property bool captureCut: false
    property bool storm: false
    Timer {
        interval: 250
        repeat: true
        running: hub.barWantsGeo || hub.dockWantsGeo
        onTriggered: {
            if (CaptureGate.recentFails(2000) >= 5) {
                stormEnd.restart();
                if (!hub.storm)
                    hub.storm = true;
            }
        }
    }
    Timer { id: stormEnd; interval: 1200; onTriggered: hub.storm = false }
    readonly property bool barHold: preClose || gaming || (churn && Quickshell.env("MACSHELL_CHURNPAUSE") === "1")
    readonly property bool previewHold: !windowCapture || storm || preClose || gaming
    property var closingWins: ({})
    onCaptureHoldChanged: {
        if (captureHold) {
            cutDelay.restart();
        } else {
            cutDelay.stop();
            captureCut = false;
        }
    }
    Timer { id: cutDelay; interval: 500; onTriggered: hub.captureCut = true }
    Timer { id: closingForget; interval: 3000; onTriggered: hub.closingWins = ({}) }
    Timer { id: churnRelease; interval: 350; onTriggered: hub.churn = false }

    // ── closing on purpose: go quiet first, then close ──
    property bool preClose: false
    property var preCloseQueue: []
    Timer {
        id: preCloseT
        interval: 150
        onTriggered: {
            const queue = hub.preCloseQueue;
            hub.preCloseQueue = [];
            for (let i = 0; i < queue.length; i++) {
                try {
                    queue[i]();
                } catch (err) {
                    console.log("[macshell] close:", err);
                }
            }
            preCloseDone.restart();
        }
    }
    Timer { id: preCloseDone; interval: 250; onTriggered: if (hub.preCloseQueue.length === 0) hub.preClose = false }
    function closeQuietly(fn) {
        hub.preClose = true;
        preCloseDone.stop();
        const queue = hub.preCloseQueue.slice();
        queue.push(fn);
        hub.preCloseQueue = queue;
        preCloseT.restart();
    }

    // ── window capture gate (shared by the Menu Bar and the Dock glass) ──
    property int tlTick: 0
    property var tlState: ({ "ready": {}, "last": 0, "next": 0 })
    Timer { id: tlYoung; onTriggered: { hub.tlState.next = 0; hub.tlTick++; } }
    Timer { id: tlDebounce; interval: 120; onTriggered: { hub.tlPrune(); hub.tlSeed(); hub.tlTick++; } }
    function tlArm() {
        const d = hub.tlState.next - Date.now();
        tlYoung.interval = Math.max(10, d) + 15;
        tlYoung.restart();
    }
    function tlPrune() {
        const ts = Hyprland.toplevels.values, live = {};
        for (let i = 0; i < ts.length; i++)
            live[ts[i].address] = true;
        for (const k in hub.tlState.ready)
            if (!live[k])
                delete hub.tlState.ready[k];
    }
    function tlSeed() {
        const ts = Hyprland.toplevels.values, st = hub.tlState, now = Date.now();
        for (let i = 0; i < ts.length; i++) {
            const a = ts[i].address;
            if (st.ready[a] === undefined) {
                st.ready[a] = Math.max(now + 100, st.last + 70);
                st.last = st.ready[a];
            }
        }
    }
    function tlFor(addr) {
        const a = String(addr).replace(/^0x/, "");
        const ts = Hyprland.toplevels.values;
        for (let i = 0; i < ts.length; i++) {
            if (ts[i].address !== a)
                continue;
            const st = hub.tlState, now = Date.now();
            if (st.ready[a] === undefined) {
                st.ready[a] = Math.max(now + 100, st.last + 70);
                st.last = st.ready[a];
            }
            if (st.ready[a] > now) {
                if (st.next === 0 || st.ready[a] < st.next) {
                    st.next = st.ready[a];
                    Qt.callLater(hub.tlArm);
                }
                return null;
            }
            return ts[i].wayland;
        }
        return null;
    }

    // ── window + monitor geometry for the Liquid Glass backdrops ──
    // Wm streams its state, so the geometry is re-read when it changes instead
    // of being polled; the fingerprint keeps a retitled window from re-syncing
    // every backdrop.
    property var monData: []
    property var glassClients: []
    property string geoLast: ""
    property string lastActive: ""
    readonly property bool geoWanted: hub.barWantsGeo || hub.dockWantsGeo
    onGeoWantedChanged: if (geoWanted) hub.kickGeo()
    function readGeometry() {
        if (!hub.geoWanted)
            return;
        const ts = Hyprland.toplevels.values, ms = Hyprland.monitors.values, cl = [], mo = [];
        for (let i = 0; i < ts.length; i++) {
            const o = ts[i].lastIpcObject;
            if (o && o.address !== undefined)
                cl.push(o);
        }
        for (let i = 0; i < ms.length; i++) {
            const m = ms[i].lastIpcObject;
            if (m && m.name !== undefined)
                mo.push(m);
        }
        hub.tlSeed();
        let key = "";
        for (const m of mo)
            key += m.name + "," + m.x + "," + m.y + "," + m.width + "," + m.height + "," + m.scale + ","
                + (m.activeWorkspace ? m.activeWorkspace.id : 0) + ";";
        key += "|";
        for (const c of cl)
            key += c.address + "," + c.at + "," + c.size + "," + (c.workspace ? c.workspace.id : 0) + ","
                + c.monitor + "," + (c.floating ? 1 : 0) + "," + c.fullscreen + ";";
        if (key === hub.geoLast)
            return;
        hub.geoLast = key;
        hub.monData = mo;
        hub.glassClients = cl;
    }
    function kickGeo() {
        hub.geoLast = "";
        tlDebounce.restart();
        Qt.callLater(hub.readGeometry);
    }
    Connections {
        target: Hyprland
        function onRawEvent(event) {
            const en = event.name;
            if (en === "openwindow" || en === "closewindow") {
                hub.churn = true;
                churnRelease.restart();
            }
            if (en === "closewindow") {
                const cw = {}, a = String(event.data).replace(/^0x/, "");
                for (const k in hub.closingWins)
                    cw[k] = true;
                cw[a] = true;
                hub.closingWins = cw;
                closingForget.restart();
            }
            if (en === "windowtitlev2")
                return;
            if (en === "activewindowv2") {
                if (event.data === hub.lastActive)
                    return;
                hub.lastActive = event.data;
            }
            tlDebounce.restart();
            Qt.callLater(hub.readGeometry);
        }
    }

    // ── Ryoku drives these MacShell settings while Gokko is in use ──
    // `heldSettings` keeps each file's own values, so MacShell's save writes
    // them back instead of Ryoku's.
    property var heldSettings: ({})
    property var heldDockSettings: ({})
    readonly property var barDefaults: ({
        "barEnabled": true, "spotlightEnabled": true, "ccEnabled": true, "notificationsEnabled": true, "launcher": "",
        "accent": "#0a84ff", "darkMode": true, "appearanceMode": "dark", "wallpaperPath": "",
        "nightOn": false, "keepAwake": false, "dnd": false
    })
    readonly property var dockDefaults: ({
        "dockEnabled": true, "accent": "#0A84FF", "darkMode": true, "appearanceMode": "dark", "wallpaperPath": ""
    })
    function held(json, defaults) {
        const out = {};
        let saved = {};
        try {
            saved = JSON.parse(json) || {};
        } catch (e) {
            saved = {};
        }
        for (const k in defaults)
            out[k] = saved[k] !== undefined ? saved[k] : defaults[k];
        return out;
    }
    FileView {
        path: Quickshell.env("HOME") + "/.config/macbar/settings.json"
        blockLoading: true
        printErrors: false
        onLoaded: hub.heldSettings = hub.held(text(), hub.barDefaults)
        onLoadFailed: hub.heldSettings = hub.held("{}", hub.barDefaults)
    }
    FileView {
        path: Quickshell.env("HOME") + "/.config/macdock/settings.json"
        blockLoading: true
        printErrors: false
        onLoaded: hub.heldDockSettings = hub.held(text(), hub.dockDefaults)
        onLoadFailed: hub.heldDockSettings = hub.held("{}", hub.dockDefaults)
    }

    readonly property var barHolds: ({
        "barEnabled": hub.barUsers > 0,
        "spotlightEnabled": hub.spotlightWanted,
        "launcher": hub.launcherUsers > 0 ? "" : "ryoku-shell launcher",
        "ccEnabled": hub.barUsers > 0 || hub.sidebarUsers > 0,
        "notificationsEnabled": hub.barUsers > 0,
        "osdReady": hub.osdUsers > 0,
        "accent": String(Ryoku.Theme.primary),
        "darkMode": Ryoku.Theme.dark,
        "appearanceMode": Ryoku.Theme.dark ? "dark" : "light",
        "wallpaperPath": hub.hostWallpaper,
        "nightOn": Ryoku.Nightlight.on,
        "keepAwake": Ryoku.Flags.keepAwake,
        "dnd": Ryoku.Flags.dnd
    })
    readonly property var dockHolds: ({
        "dockEnabled": hub.dockUsers > 0 && hub.dockShown > 0,
        "accent": String(Ryoku.Theme.primary),
        "darkMode": Ryoku.Theme.dark,
        "appearanceMode": Ryoku.Theme.dark ? "dark" : "light",
        "wallpaperPath": hub.hostWallpaper
    })
    onBarChanged: hub.hold(hub.bar, hub.barHolds)
    onDockChanged: hub.hold(hub.dock, hub.dockHolds)
    // Applied from creation on, so MacShell's own load is re-held key by key
    // and nothing it would have shown for a frame appears.
    function hold(target, holds) {
        if (!target)
            return;
        for (const k in holds) {
            if (k === "wallpaperPath" && holds[k] === "")
                continue;
            if (String(target[k]) !== String(holds[k]))
                target[k] = holds[k];
        }
    }
    function holdAll() {
        hub.hold(hub.bar, hub.barHolds);
        hub.hold(hub.dock, hub.dockHolds);
    }
    onBarHoldsChanged: hub.hold(hub.bar, hub.barHolds)
    onDockHoldsChanged: hub.hold(hub.dock, hub.dockHolds)
    Connections {
        target: hub.bar
        ignoreUnknownSignals: true
        function onSettingsReadyChanged() { hub.holdAll(); }
        function onBarEnabledChanged() { hub.holdAll(); }
        function onSpotlightEnabledChanged() { hub.holdAll(); }
        function onLauncherChanged() { hub.holdAll(); }
        function onCcEnabledChanged() { hub.holdAll(); }
        function onNotificationsEnabledChanged() { hub.holdAll(); }
        function onOsdReadyChanged() { hub.holdAll(); }
        function onAccentChanged() { hub.holdAll(); }
        function onDarkModeChanged() { hub.holdAll(); }
        function onAppearanceModeChanged() { hub.holdAll(); }
        function onWallpaperPathChanged() { hub.holdAll(); }
        function onNightOnChanged() { hub.holdAll(); }
        function onKeepAwakeChanged() { hub.holdAll(); }
        function onDndChanged() { hub.holdAll(); }
    }
    Connections {
        target: hub.dock
        ignoreUnknownSignals: true
        function onSettingsReadyChanged() { hub.holdAll(); }
        function onDockEnabledChanged() { hub.holdAll(); }
        function onAccentChanged() { hub.holdAll(); }
        function onDarkModeChanged() { hub.holdAll(); }
        function onAppearanceModeChanged() { hub.holdAll(); }
        function onWallpaperPathChanged() { hub.holdAll(); }
    }

    // ── notifications: Ryoku keeps the server; the bar draws what arrives ──
    property var bridgedNotifications: ({})
    readonly property double bridgeStartedAt: Date.now()
    function syncNotifications() {
        if (!hub.bar || hub.barUsers === 0 || !hub.bar.notificationsEnabled)
            return;
        const tracked = Ryoku.Notifs.tracked || [];
        for (const n of tracked) {
            const key = String(n.id);
            if (hub.bridgedNotifications[key])
                continue;
            hub.bridgedNotifications[key] = true;
            if (Number(Ryoku.Notifs.arrivalMs[n.id] || 0) >= hub.bridgeStartedAt)
                hub.bar.notifReceive(n);
        }
    }
    Connections {
        target: Ryoku.Notifs
        function onTrackedChanged() { hub.syncNotifications(); }
    }

    // ── the parts ──
    Loader {
        id: barLoader
        active: hub.barWanted
        sourceComponent: MacBar { hub: hub }
    }
    Loader {
        id: dockLoader
        active: hub.dockUsers > 0 || hub.settingsRequested
        sourceComponent: MacDock { hub: hub; bar: hub.bar }
    }
    Loader {
        id: clockLoader
        active: hub.barUsers > 0 && hub.bar !== null
        sourceComponent: ClockApp {
            id: clockApp
            hub: hub
            appEnabled: clockApp.manualOverride ? clockApp.manualVal : hub.bar.clockAppEnabled
        }
    }
    Loader {
        id: aboutLoader
        active: hub.barUsers > 0
        sourceComponent: AboutApp { hub: hub }
    }

    // ── upstream shell.qml's IPC, prefixed so it never meets another item's ──
    IpcHandler {
        target: "macshell-settings"
        function open(): void { hub.openSettings("general"); }
        function toggle(): void {
            hub.settingsRequested = true;
            if (hub.dock)
                hub.dock.togglePrefs("general");
        }
        function pane(id: string): void { hub.openSettings(id); }
    }
    IpcHandler {
        target: "macshell-clock"
        function open(): void { if (hub.clock) hub.clock.open(); }
        function tab(name: string): void { if (hub.clock) hub.clock.open(name); }
        function stop(): void { if (hub.clock) hub.clock.stopRing(); }
        function snooze(): void { if (hub.clock) hub.clock.snooze(); }
    }
    IpcHandler {
        target: "macshell-about"
        function open(): void { if (hub.about) hub.about.open(); }
        function close(): void { if (hub.about) hub.about.close(); }
        function toggle(): void { if (hub.about) hub.about.toggle(); }
    }
    IpcHandler {
        target: "macshell-notifications"
        function open(): void { if (hub.bar) hub.bar.notifPopRequest(true); }
        function close(): void { if (hub.bar) hub.bar.notifPopRequest(false); }
        function clear(): void { if (hub.bar) hub.bar.notifClearAnimated(); }
        function dismiss(id: int): void {
            if (!hub.bar)
                return;
            hub.bar.notifDelete(id);
            hub.bar.notifUnread = Math.max(0, hub.bar.notifUnread - 1);
        }
    }
    IpcHandler {
        target: "macshell-gaming"
        function toggle(): void { if (hub.bar) hub.bar.gamingMode = !hub.bar.gaming; }
        function on(): void { if (hub.bar) hub.bar.gamingMode = true; }
        function off(): void {
            if (!hub.bar)
                return;
            hub.bar.gamingMode = false;
            hub.bar.gamingAutoActive = false;
        }
    }
    IpcHandler {
        target: "macshell-glass"
        function captures(on: bool): void { if (hub.dock) hub.dock.windowCapture = on; }
    }

    // The dock window MacDock made for one output, for the dock contract's `surface`.
    function dockSurfaceFor(name) {
        const d = hub.dock;
        if (!d)
            return null;
        const kids = d.data || d.children || [];
        for (let i = 0; i < kids.length; i++) {
            const instances = kids[i] && kids[i].instances;
            if (!instances)
                continue;
            for (let j = 0; j < instances.length; j++) {
                const w = instances[j];
                if (w && w.screen && w.screen.name === name)
                    return w;
            }
        }
        return null;
    }
}

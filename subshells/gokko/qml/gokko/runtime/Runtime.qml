pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import gokko

Scope {

    id: runtime

    property var monData: []
    property var glassClients: []
    // Wallpaper Engine entries may be project directories rather than images.
    // Resolve their preview without treating the directory as an Image source.
    readonly property string wallpaperInput: String(Ryoku.Session.wallpaper || "")
    readonly property string wallpaperResolver: decodeURIComponent(
        String(Qt.resolvedUrl("../../../bin/resolve-wallpaper.sh")).replace(/^file:\/\//, ""))
    property string posterPath: ""
    readonly property string hostWallpaper: posterPath
    // Niri can blur the actual animated desktop through ext-background-effect.
    // Do not sample a Steam Workshop folder or substitute a low-res poster.
    readonly property bool nativeBackdrop: macWm.provider === "niri"
    readonly property var wallpaperMap: hostWallpaper === "" ? ({})
        : ({ "wallpaper.default": hostWallpaper })
    function resolvePoster() {
        if (posterProc.running) posterProc.running = false;
        if (wallpaperInput === "") { posterPath = ""; return; }
        // Do not emit an empty wallpaper map between Ryogami updates:
        // every glass surface stays on the last resolved image until ready.
        posterProc.command = ["sh", wallpaperResolver, wallpaperInput, Ryoku.Session.livePoster];
        posterProc.running = true;
    }
    onWallpaperInputChanged: resolvePoster()
    Component.onCompleted: resolvePoster()
    Process {
        id: posterProc
        stdout: StdioCollector {
            onStreamFinished: {
                const path = text.trim().split("\n")[0] || "";
                runtime.posterPath = path;
                if (Quickshell.env("RYOKU_MACSHELL_PROBE"))
                    console.log("MACSHELL_POSTER " + (path || "MISSING"));
            }
        }
        stderr: StdioCollector {
            onStreamFinished: if (text.trim() !== "") console.warn(text.trim())
        }
    }
    readonly property string boldFontFamily: uiBoldFontLoader.status === FontLoader.Ready ? uiBoldFontLoader.name : "Open Runde Semibold"

    // the single settings window lives in MacDock.qml; everything else reaches it through here
    readonly property var bar: barLoader.item
    readonly property var dock: dockLoader.item
    property var widgets: null
    property var clock: clockLoader.item
    readonly property var about: aboutApp
    function openSettings(pane) { settingsRequested = true; dockLoader.item.openPrefs(pane); }
    property bool settingsRequested: false

    // set by MacBar / MacDock (Binding elements) when their glass needs live data
    property bool barWantsGeo: false
    property bool dockWantsGeo: false
    property bool launcherWantsGeo: false
    property bool barWantsWallpaper: false
    property bool dockWantsWallpaper: false
    property bool widgetsWantWallpaper: false

    // ── screen recording / screen sharing: the window captures sit out ──
    // A recorder (wf-recorder, a screen share) and the glass's live ScreencopyViews all pull frames from Hyprland at the same
    // time. With dozens of captures running, the compositor cut the Wayland connection ("invalid object NN") and the shell
    // crashed. While something records, the glass keeps its last frames (and refreshes slowly, only while a popover is open);
    // live capture resumes 1.5 s after the recording ends, spread over 0.6 s.
    property bool captureQuiet: false
    readonly property bool wantQuiet: bar ? (bar.recording || bar.recRun || bar.privacy.share.length > 0) : false
    onWantQuietChanged: { if (wantQuiet) { quietRelease.stop(); captureQuiet = true; } else quietRelease.restart(); }
    Timer { id: quietRelease; interval: 1500; onTriggered: runtime.captureQuiet = false }

    // ── capture hold: the Dock's window PREVIEWS (thumbnails) are not captured while windows are being opened / closed ──
    // (Liquid Glass backdrops are NOT affected: they capture exactly as in the older version, see tlFor below.)
    // Crash: opening / closing many windows quickly ended with
    //   wl_display#1: error 0: invalid object NNN
    // (WAYLAND_DEBUG showed a hyprland_toplevel_export_frame_v1 destroyed by the shell while it was still in flight, i.e. before
    // Hyprland answered ready / failed; the compositor then killed the whole Wayland connection.)
    // Two stages, so an in-flight frame is never aborted:
    //   stage 1 (captureHold): live capture stops, the current frame finishes;
    //   stage 2 (captureCut, 0.5 s later): the capture source is released. A short hold never reaches stage 2.
    // The hold starts on every openwindow / closewindow and ends 1.2 s after the last one; the previews then resume.
    // windowCapture = false (Dock Preferences, or  qs -c <config> ipc call glass captures false) switches the window previews off.
    readonly property bool windowCapture: dock ? dock.windowCapture : false      // Dock Preferences -> "Live window capture" (saved in macdock/settings.json)
    property bool churn: false
    readonly property bool captureHold: churn || !windowCapture || (bar ? bar.gaming : false)
    // Liquid Glass: only stage 1, and only while windows open / close. Live capture pauses (the glass keeps its last frame, the capture
    // source stays attached, so nothing goes blank), then resumes. Not tied to the previews switch, never cut.
    readonly property bool glassHold: churn || (bar ? bar.gaming : false)
    property bool captureCut: false
    // Dock previews no longer pause as a whole while windows open / close (that froze every preview for ~1.5 s):
    // only the CLOSING window's own preview stops its live capture, the moment Hyprland announces the close
    // (before the toplevel is destroyed, so no frame is ever aborted in flight). Everything else keeps running.
    readonly property bool previewHold: !windowCapture || (bar ? bar.gaming : false)
    property var closingWins: ({})
    onCaptureHoldChanged: { if (captureHold) cutDelay.restart(); else { cutDelay.stop(); captureCut = false; } }
    Timer { id: cutDelay; interval: 500; onTriggered: runtime.captureCut = true }
    Timer { id: closingForget; interval: 3000; onTriggered: runtime.closingWins = ({}) }
    Timer { id: churnRelease; interval: 1200; onTriggered: runtime.churn = false }
    // forget admission records of windows that no longer exist (the table grew by one entry per window ever opened)
    function tlPrune() {
        var ts = macWm.toplevels.values, live = {}, k;
        for (var i = 0; i < ts.length; i++) live[ts[i].address] = true;
        for (k in tlState.ready) if (!live[k]) delete tlState.ready[k];
    }


    // window + monitor geometry for the Liquid Glass backdrops

    // Fast (90 ms, exactly as before) while windows are opening / moving / being dragged, relaxed (250 ms) once
    // nothing has changed for 1.5 s. Every poll spawns three processes, so an idle desktop now costs ~1/4 of before.
    property bool geoHot: true
    property string lastActive: ""
    property string geoLast: ""
    Timer { id: geoCool; interval: 1500; onTriggered: runtime.geoHot = false }
    Connections {
        target: macWm
        function onRawEvent(event) {
            if (event.name === "openwindow" || event.name === "closewindow") { runtime.churn = true; churnRelease.restart(); }
            if (event.name === "closewindow") {
                var cw = {}, a = String(event.data).replace(/^0x/, "");
                for (var k in runtime.closingWins) cw[k] = true;
                cw[a] = true;
                runtime.closingWins = cw;
                closingForget.restart();
            }
            // titles changing (terminals, browsers, players do it all the time) move nothing on screen
            var en = event.name;
            if (en === "windowtitle" || en === "windowtitlev2" || en === "activewindow") return;
            // our own window previews / screen captures announce themselves as "screencast": not a change
            if (en === "screencast" || en === "screencastv2") return;
            // workspace switch, window moved to another workspace / monitor, fullscreen, float toggle, special workspace:
            // refresh monitors + windows NOW so the glass (and smart hide) follow within a frame, not on the next poll
            if (en === "workspace" || en === "workspacev2" || en === "focusedmon" || en === "focusedmonv2" || en === "activespecial" || en === "activespecialv2"
                || en === "moveworkspace" || en === "moveworkspacev2" || en === "movewindow" || en === "movewindowv2" || en === "fullscreen"
                || en === "changefloatingmode" || en === "openwindow" || en === "closewindow") {
                try { macWm.refreshMonitors(); macWm.refreshToplevels(); } catch (err) { }
            }
            // focus only matters when it moves to ANOTHER window (titles changing re-send the same one)
            if (en === "activewindowv2") { if (event.data === runtime.lastActive) return; runtime.lastActive = event.data; }
            runtime.geoHot = true; geoCool.restart(); tlDebounce.restart();
        }
    }

    // ── window capture gate (shared by the Menu Bar and the Dock glass) ──
    // A window is only handed to a ScreencopyView 0.2 s after it appeared (shorter than the open animation, so nobody sees it),
    // and windows that appear together (opening a batch of apps, a game launcher...) are admitted ONE EVERY 110 ms instead of
    // all at once. Hyprland answers every live capture with a frame request; starting a dozen of them in the same instant
    // while a screen recorder is also pulling frames is what made the compositor drop frames and the Wayland connection
    // die ("invalid object NN"). Short-lived dialogs that close while their first frame is in flight are covered by the 0.2 s.
    property int tlTick: 0
    property var tlState: ({ ready: {}, last: 0, next: 0 })     // plain bookkeeping: mutated inside bindings WITHOUT notifying (no binding loop)
    Timer { id: tlYoung; onTriggered: { runtime.tlState.next = 0; runtime.tlTick++; } }
    Timer { id: tlDebounce; interval: 120; onTriggered: { runtime.tlPrune(); runtime.tlSeed(); runtime.tlTick++; } }
    function tlArm() {
        var st = tlState, d = st.next - Date.now();
        tlYoung.interval = Math.max(10, d) + 15;
        tlYoung.restart();
    }
    // Windows are admitted the moment Hyprland first lists them (not the first time their workspace becomes visible), so switching to a
    // workspace whose windows are already open captures them AT ONCE instead of after the 0.2 s "young window" delay.
    function tlSeed() {
        var ts = macWm.toplevels.values, st = tlState, now = Date.now();
        for (var i = 0; i < ts.length; i++) {
            var a = ts[i].address;
            if (st.ready[a] === undefined) { st.ready[a] = Math.max(now + 200, st.last + 110); st.last = st.ready[a]; }
        }
    }
    function tlFor(addr) {
        var a = String(addr).replace(/^0x/, "");
        var ts = macWm.toplevels.values;
        for (var i = 0; i < ts.length; i++) {
            if (ts[i].address !== a) continue;
            var st = tlState, now = Date.now();
            if (st.ready[a] === undefined) {
                st.ready[a] = Math.max(now + 200, st.last + 110);
                st.last = st.ready[a];
            }
            if (st.ready[a] > now) {
                if (st.next === 0 || st.ready[a] < st.next) { st.next = st.ready[a]; Qt.callLater(tlArm); }
                return null;
            }
            return ts[i].wayland;
        }
        return null;
    }
    // Fallback path (hyprctl, three processes per poll). Only used while the fast path below is not available.


    // Fast path: ask Hyprland over Quickshell's own IPC socket (no process spawns), so the glass follows windows every
    // ~16 ms while they open / move / resize and the backdrop is real-time. Falls back to the hyprctl poller above
    // when this Quickshell build can't provide the data.
    property bool ipcOk: false
    property bool ipcBroken: false
    function ipcPoll() {
        var ts, ms, i, o, m, cl = [], mo = [];
        try {
            ts = macWm.toplevels.values;
            ms = macWm.monitors.values;
            for (i = 0; i < ts.length; i++) { o = ts[i].lastIpcObject; if (o && o.address !== undefined) cl.push(o); }
            for (i = 0; i < ms.length; i++) { m = ms[i].lastIpcObject; if (m && m.name !== undefined) mo.push(m); }
            macWm.refreshToplevels();      // the answer lands in lastIpcObject and is read on the next tick
            macWm.refreshMonitors();
        } catch (err) { ipcBroken = true; ipcOk = false; return; }
        if (mo.length === 0 || (ts.length > 0 && cl.length === 0)) { ipcOk = false; return; }
        ipcOk = true;
        tlSeed();
        // fingerprint the GEOMETRY only: a window retitling itself (a terminal, a browser tab, a player) is no
        // reason to wake the 60 Hz path — that kept it hot (and the main thread busy) the whole time
        var gk = [], j, c;
        for (j = 0; j < cl.length; j++) {
            c = cl[j];
            gk.push([c.address, c.at, c.size, c.workspace ? c.workspace.id : 0, c.monitor, c.floating, c.fullscreen, c.mapped, c.hidden]);
        }
        var mk = [];
        for (j = 0; j < mo.length; j++) mk.push([mo[j].name, mo[j].x, mo[j].y, mo[j].width, mo[j].height, mo[j].scale, mo[j].activeWorkspace ? mo[j].activeWorkspace.id : 0, mo[j].specialWorkspace ? mo[j].specialWorkspace.id : 0]);
        var key = JSON.stringify([mk, gk]);
        if (key === geoLast) return;
        geoLast = key;
        geoHot = true; geoCool.restart();
        monData = mo;
        glassClients = cl;
    }
    // Re-read monitors + windows right now (the bar changed size, so every tiled window just moved) and keep re-reading for a moment
    // while Hyprland settles, even when nothing is polling at the time. Forgets the last fingerprint so the result is always applied.
    function kickGeo() {
        geoLast = ""; geoHot = true; geoCool.restart(); tlDebounce.restart();
        kickPass = 0; kickT.restart();
    }
    property int kickPass: 0
    Timer {
        id: kickT; interval: 120; repeat: true
        onTriggered: {
            runtime.kickPass++;
            if (runtime.ipcOk && !runtime.ipcBroken) runtime.ipcPoll();
            else if (macWm.ready) runtime.ipcPoll();
            if (runtime.kickPass >= 6) kickT.stop();
        }
    }
    Timer {
        // fast (60 Hz) for 1.5 s after any window event, otherwise a relaxed 2.5 Hz check (idle CPU)
        interval: runtime.geoHot ? 16 : 400
        repeat: true
        running: (runtime.barWantsGeo || runtime.dockWantsGeo || runtime.launcherWantsGeo) && macWm.ready
        triggeredOnStart: true
        onTriggered: runtime.ipcPoll()
    }

    onHostWallpaperChanged: {
        if (Quickshell.env("RYOKU_MACSHELL_PROBE"))
            console.log("MACSHELL_HOST_WALLPAPER " + hostWallpaper);
    }


    property int barUsers: 0
    property int dockUsers: 0
    property int fullUsers: 0
    readonly property bool barActive: barUsers > 0
    readonly property bool dockActive: dockUsers > 0
    readonly property bool fullActive: fullUsers > 0
    WmBridge { id: macWm }
    property int launcherUsers: 0
    readonly property var launcher: launcherLoader.item
    readonly property var glass: sharedGlass
    GlassShader { id: sharedGlass }
    Loader { id: barLoader; active: runtime.barActive || runtime.fullActive; sourceComponent: BarModel { hub: runtime } }
    Loader { id: dockLoader; active: runtime.dockActive || runtime.fullActive || runtime.settingsRequested; sourceComponent: DockModel { hub: runtime } }
    Loader { id: launcherLoader; active: runtime.launcherUsers > 0; sourceComponent: LauncherModel { hub: runtime } }
    FontLoader { id: uiFontLoader; source: Qt.resolvedUrl("../assets/fonts/OpenRunde-Regular.otf") }
    FontLoader { id: uiBoldFontLoader; source: Qt.resolvedUrl("../assets/fonts/OpenRunde-Semibold.otf") }
    Loader {
        id: clockLoader
        active: runtime.fullActive || runtime.barActive
        sourceComponent: ClockApp { hub: runtime }
    }
    AboutApp { id: aboutApp; hub: runtime }
    IpcHandler {
        target: "macshell-settings"
        function open(): void { runtime.openSettings("general"); }
        function toggle(): void { runtime.openSettings("general"); }
        function pane(id: string): void { runtime.openSettings(id); }
    }
    IpcHandler {
        target: "macshell-clock"
        function open(): void { if (runtime.clock) runtime.clock.open(); }
        function tab(name: string): void { if (runtime.clock) runtime.clock.open(name); }
        function stop(): void { if (runtime.clock) runtime.clock.stopRing(); }
        function snooze(): void { if (runtime.clock) runtime.clock.snooze(); }
    }
    IpcHandler {
        target: "macshell-about"
        function open(): void { aboutApp.open(); }
        function close(): void { aboutApp.close(); }
        function toggle(): void { aboutApp.toggle(); }
    }
}

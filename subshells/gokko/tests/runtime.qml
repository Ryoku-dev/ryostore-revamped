import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import gokko
import Ryoku.Ui.Singletons as Platform
import shell.services as Shell
Scope {
    id: test
    property var entries: ({})
    property int step: 0
    property bool proceed: false
    property var routed: []
    property bool failed: false
    property bool snapshotReceived: false
    readonly property string mode: Quickshell.env("GOKKO_TEST_MODE")
    property int pageIndex: 0
    OutputSnapshot {
        id: outputSnapshot
        captureSource: Quickshell.screens[0]
    }
    function check(condition, message) {
        if (condition) return;
        failed = true;
        console.error("GOKKO_FAIL " + message);
    }
    PanelWindow {
        anchors { left: true; right: true; top: true; bottom: true }
        visible: !!Shell.Shells.desktopCanvas
        screen: Quickshell.screens[0]
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.namespace: "gokko-test-canvas"
        WlrLayershell.layer: WlrLayer.Background
        mask: Region {}
        Loader {
            anchors.fill: parent
            sourceComponent: Shell.Shells.desktopCanvas ? Shell.Shells.desktopCanvas.desktopCanvasComponent : null
        }
    }
    Timer {
        interval: 170; repeat: true
        running: test.mode === "settings" && test.step >= 1 && test.step < 4
        onTriggered: {
            const window = Runtime.dock.preferences;
            if (test.pageIndex < window.panes.length) window.go(test.pageIndex++);
            else stop();
        }
    }
    function create(path, name) {
        const c = Qt.createComponent("file://" + path);
        if (c.status !== Component.Ready) { test.failed = true; console.error("GOKKO_FAIL " + c.errorString()); Qt.quit(); return; }
        const props = name === "dock" ? {screen: Quickshell.screens[0]} : (name === "launcher" || name === "host") ? {} : {modelData: Quickshell.screens[0]};
        const obj = c.createObject(test, props);
        if (!obj) { test.failed = true; console.error("GOKKO_FAIL createObject failed: " + path); Qt.quit(); return; }
        entries[name] = obj;
    }
    Component.onCompleted: {
        outputSnapshot.captureFrame(function() { test.snapshotReceived = true; });
        Platform.Wm._apply({ready:true,provider:"niri",outputs:Quickshell.screens.map(s => ({name:s.name,width:s.width,height:s.height,scale:1,activeWorkspace:"1"})),focusedOutput:Quickshell.screens[0].name,windows:[],workspaces:[]});
        // CREATE_ENTRIES
    }
    Connections {
        target: Shell.ShellState
        function onSurfaceRequested(id, monitor, context) { test.routed.push(id); }
    }
    IpcHandler {
        target: "gokko-test"
        function proceed(): void { test.proceed = true; }
        function query(): string { return Runtime.launcher ? Runtime.launcher.launcherQuery : ""; }
    }
    Timer {
        interval: 2000; running: true; repeat: true
        onTriggered: {
            if (test.step === 3 && !test.proceed) return;
            test.step++;
            if (test.step === 1) {
                if (test.mode === "routing") {
                    Runtime.bar.search();
                    test.check(test.routed.length === 1 && test.routed[0] === "launcher", "Bar bypassed the selected launcher");
                }
                if (test.mode === "settings") Runtime.openSettings("general");
                if (Shell.Shells.desktopCanvas) Shell.Shells.desktopCanvas.addWidget("clock", "normal", "small", "");
                if (test.entries.dock) test.entries.dock.stageEditing = true;
                if (test.mode === "launcher") test.check(!Runtime.bar && !Runtime.dock, "Spotlight started another surface model");
                if (test.mode === "dock") test.check(!Runtime.bar && !Runtime.launcher, "Dock started another surface model");
                if (test.mode === "bar") test.check(!Runtime.dock && !Runtime.launcher, "Bar started another surface model");
                if (test.entries.launcher) test.entries.launcher.show(Quickshell.screens[0].name);
                console.log("GOKKO_STATE " + JSON.stringify({bar:Runtime.barActive,dock:Runtime.dockActive,full:Runtime.fullActive,barModel:!!Runtime.bar,dockModel:!!Runtime.dock,launcherModel:!!Runtime.launcher,barSettings:Runtime.bar ? Runtime.bar.settingsReady : null,dockSettings:Runtime.dock ? Runtime.dock.settingsReady : null}));
            }
            if (test.step === 2) {
                test.check(test.snapshotReceived && outputSnapshot.hasContent, "Output snapshot failed");
                if (test.entries.host) test.check(!!Shell.Shells.desktopCanvas, "Core host did not load extras");
                if (test.entries.dock) {
                    test.entries.dock.surfaceVisible = false;
                    test.check(!test.entries.dock.surface.visible, "Dock ignored surfaceVisible");
                    test.entries.dock.surfaceVisible = true;
                    test.entries.dock.stageEditing = false;
                }
                if (Runtime.bar) {
                    Preferences.update({appUsage: {"kept.desktop": 3}, emojiRecent: ["🌙"], futureKey: "preserved"});
                    Runtime.bar.barHeight += 1;
                    Runtime.bar.saveSettings();
                    test.check(Preferences.get("futureKey", "") === "preserved" && Preferences.get("appUsage", ({}))["kept.desktop"] === 3, "Bar settings overwrote another component's data");
                }
                if (Runtime.launcher) {
                    test.check(Runtime.launcher.calcValue("(2+3)*4") === 20, "Calculator query failed");
                    test.check(Runtime.launcher.calcValue("1/0") === null, "Invalid calculation was accepted");
                    test.check(Runtime.launcher.emojiItems("smile", 1).length > 0, "Emoji search failed");
                    test.check(Runtime.launcher.emojiItems("", 1).length > 0, "Emoji category failed");
                    const clips = Runtime.launcher.clipParse("42\texample text\n@@TIMES@@\n42\t1700000000\n");
                    test.check(clips.length === 1 && clips[0].id === "42", "Clipboard query parse failed");
                }
            }
            if (test.step === 3) {
                if (test.entries.launcher && !test.entries.launcher.shown) test.check(false, "Launcher did not open");
                if (test.entries.dock && !test.entries.dock.surface) test.check(false, "Dock did not expose its surface");
                if (!test.failed) console.log("GOKKO_READY");
            }
            if (test.step === 4) {
                if (test.entries.launcher) test.entries.launcher.hide();
                if (test.entries.launcher && test.entries.launcher.shown) test.check(false, "Launcher did not hide");
                if (Runtime.dock && Runtime.dock.preferences) Runtime.dock.preferences.visible = false;
                console.log("GOKKO_HIDDEN");
            }
            if (test.step === 5) {
                for (const key of Object.keys(test.entries)) test.entries[key].destroy();
                test.entries = ({});
            }
            if (test.step === 6) {
                if (Runtime.bar || Runtime.dock || Runtime.launcher || Runtime.fullActive) test.check(false, "Models survived their entrypoints");
                test.check(Shell.AudioBars.activeOwners.length === 0 && Shell.StatsFeed.owners.length === 0, "Shared demand survived unload");
                if (!test.failed) console.log("GOKKO_DONE");
                Qt.quit();
            }
        }
    }
}

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import gokko
import Ryoku.Ui.Singletons as Platform
import shell.services as Shell

Scope {
    id: capture
    property var entries: ({})
    readonly property string mode: Quickshell.env("GOKKO_CAPTURE_MODE")

    PanelWindow {
        anchors { left: true; right: true; top: true; bottom: true }
        screen: Quickshell.screens[0]
        WlrLayershell.namespace: "gokko-capture-background"
        WlrLayershell.layer: WlrLayer.Background
        exclusionMode: ExclusionMode.Ignore
        mask: Region {}
        color: "transparent"
        Image { anchors.fill: parent; source: "file://" + Quickshell.env("GOKKO_CAPTURE_WALLPAPER"); fillMode: Image.PreserveAspectCrop }
        Loader {
            anchors.fill: parent
            sourceComponent: Shell.Shells.desktopCanvas ? Shell.Shells.desktopCanvas.desktopCanvasComponent : null
        }
    }

    function create(path, name) {
        const component = Qt.createComponent("file://" + path);
        if (component.status !== Component.Ready) throw new Error(component.errorString());
        const props = name === "dock" ? {screen: Quickshell.screens[0]}
            : name === "launcher" ? {} : {modelData: Quickshell.screens[0]};
        const entry = component.createObject(capture, props);
        if (!entry) throw new Error("Could not create " + path);
        entries[name] = entry;
    }

    Component.onCompleted: {
        Platform.Wm._apply({ready:true,provider:"niri",outputs:Quickshell.screens.map(s => ({name:s.name,width:s.width,height:s.height,scale:1,activeWorkspace:"1"})),focusedOutput:Quickshell.screens[0].name,windows:[],workspaces:[]});
        // CREATE_ENTRIES
    }

    Timer {
        interval: 2500; running: true
        onTriggered: {
            if (Runtime.widgets) {
                Runtime.widgets.addWidget("clock", "normal", "small", "");
                Runtime.widgets.addWidget("calendar", "normal", "small", "");
                for (let i = 0; i < Runtime.widgets.model.count; i++) {
                    Runtime.widgets.model.setProperty(i, "wx", 48 + i * 200);
                    Runtime.widgets.model.setProperty(i, "wy", 80);
                }
            }
            if (capture.entries.dock) capture.entries.dock.stageEditing = true;
            console.log("GOKKO_CAPTURE_READY");
        }
    }

    IpcHandler {
        target: "gokko-capture"
        function state(name: string): void {
            if (Runtime.bar) Runtime.bar.ccRequest(false);
            const launcherState = ["home", "apps", "emoji"].indexOf(name) >= 0;
            if (capture.entries.launcher && !launcherState) capture.entries.launcher.hide();
            if (Runtime.widgets) Runtime.widgets.editing = false;
            if (Runtime.dock && Runtime.dock.preferences) Runtime.dock.preferences.visible = false;
            if (name === "control-center") Runtime.bar.ccRequest(true);
            else if (name === "widgets") Runtime.widgets.editing = true;
            else if (name === "compact") { Runtime.dock.iconSize = 38; Runtime.dock.spacing = 4; }
            else if (launcherState) {
                Runtime.launcher.spotWant = name;
                capture.entries.launcher.show(Quickshell.screens[0].name);
                Runtime.launcher.spotRequest++;
            }
        }
        function launcherState(): string {
            return JSON.stringify({shown: capture.entries.launcher.shown,
                query: Runtime.launcher.launcherQuery,
                matches: Runtime.launcher.searchApps("fire").length,
                icon: Runtime.launcher.iconSrc("firefox")});
        }
    }
}

pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "../.."
import "../../panels" as Panels
import "../../guide" as Settings
import shell.services as Ryoku

Item {
    id: runtime
    property int barUsers: 0
    property int dockUsers: 0
    property int launcherUsers: 0
    property int subshellUsers: 0
    // Parts selected on their own in Hub (qml/components/<kind>/python-*):
    // each counts here while Ryoku holds it, so the item stays in use.
    property int componentUsers: 0
    property int osdUsers: 0
    readonly property bool barActive: barUsers > 0
    readonly property bool subshellActive: subshellUsers > 0
    readonly property bool inUse: barUsers + dockUsers + launcherUsers + subshellUsers + componentUsers > 0

    function acquire(part) {
        componentUsers++;
        if (part === "osd") osdUsers++;
    }
    function release(part) {
        componentUsers = Math.max(0, componentUsers - 1);
        if (part === "osd") osdUsers = Math.max(0, osdUsers - 1);
    }
    readonly property var panels: panelLoader.item
    readonly property var dockMenu: dockMenuLoader.item
    readonly property var settingsHost: settings
    property bool panelRequested: false

    onBarActiveChanged: {
        if (!barActive) {
            panelRequested = false;
            OsdController.hide();
            TrayMenuController.hide();
            SideMusicController.hide();
        }
    }

    onInUseChanged: {
        if (!inUse) {
            panelRequested = false;
            settings.hide();
            DockAppMenuController.hide();
        }
    }

    function openSettings() { if (runtime.inUse) settings.show(); }

    function command(action, target, argument) {
        if (!runtime.inUse) return;
        const name = target || action;
        if (["guide", "settings"].indexOf(name) >= 0) {
            if (action === "close") settings.hide();
            else if (action === "toggle") settings.toggle();
            else runtime.openSettings();
            return;
        }
        if (["launcher", "applauncher", "clipboard", "clip"].indexOf(name) >= 0) {
            if (action !== "close")
                Ryoku.ShellState.requestSurface(name === "clipboard" || name === "clip" ? "clipboard" : "launcher", "", undefined);
            return;
        }
        if (action === "close") {
            settings.hide();
            DockAppMenuController.hide();
            if (runtime.panels) runtime.panels.command(action, target || "", argument || "");
            return;
        }
        if (!runtime.barActive) runtime.panelRequested = true;
        Qt.callLater(function() {
            if (runtime.panels) runtime.panels.command(action, target || "", argument || "");
        });
    }

    Settings.SettingsWindow { id: settings }
    Loader {
        id: panelLoader
        active: runtime.inUse && (runtime.barActive || runtime.panelRequested)
        sourceComponent: Panels.Host {}
    }
    Connections {
        target: runtime.panels
        function onIsVisibleChanged() {
            Qt.callLater(function() {
                if (runtime.panels && !runtime.panels.isVisible && !runtime.barActive)
                    runtime.panelRequested = false;
            });
        }
    }
    Loader {
        id: dockMenuLoader
        active: runtime.dockUsers > 0
        sourceComponent: DockAppMenu {}
    }
    // The OSD selected on its own: the bar's Popouts draws it while the bar is up.
    Loader {
        active: runtime.osdUsers > 0 && !runtime.barActive
        sourceComponent: Osd {}
    }
    Connections {
        target: Ryoku.ShellState
        enabled: runtime.inUse
        function onSurfaceRequested(id, mon, context) {
            if (id === "python-settings") settings.toggle();
        }
    }
    IpcHandler {
        target: "python"
        function settings(): void { runtime.openSettings(); }
        function command(action: string, target: string, argument: string): void { runtime.command(action, target, argument); }
    }
}

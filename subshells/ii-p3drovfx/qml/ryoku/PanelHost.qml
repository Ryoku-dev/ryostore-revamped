pragma Singleton

import QtQuick
import Quickshell
import "../services"
import "../modules/common"
import ".."

// Holds the upstream panels ii's components share. Upstream's panel family
// loads each panel once (Overview, the dock, the session screen...); here a
// panel is created when the first Ryoku component that needs it loads and
// destroyed when the last one unloads, so selecting the launcher and the
// clipboard together still gives one Overview, and nothing stays alive once
// no ii part is selected.
//
// It also keeps ii's buttons working in a mixed desktop: when ii's bar asks
// for a panel whose ii component is not selected (the session screen, the
// overview, the sidebar...), the request goes to Ryoku's route, which opens
// whichever part the user chose.
Singleton {
    id: root

    property var instances: ({})
    property var counts: ({})
    property bool booted: false
    // The ii sidebar component is the open control menu.
    property bool iiSidebarOpen: false

    // Upstream's shell.qml first paint: Appearance gets the palette before a panel draws.
    // That first touch also builds ii's singleton graph; `booted` flips after it, so
    // what waits on it (the notification card) never starts that build itself.
    property bool _booting: false
    function boot() {
        if (root.booted || root._booting)
            return;
        root._booting = true;
        MaterialThemeLoader.reapplyTheme();
        root.booted = true;
    }

    // `path` is relative to the item's qml/ folder, as upstream's shellPath() was to its root.
    function acquire(name, path, props) {
        root.boot();
        const counts = Object.assign({}, root.counts);
        counts[name] = (counts[name] ?? 0) + 1;
        root.counts = counts;
        if (root.instances[name])
            return root.instances[name];
        const component = Qt.createComponent(Qt.resolvedUrl("../" + path));
        if (component.status !== Component.Ready) {
            console.warn("ii-p3drovfx: " + name + " did not load: " + component.errorString());
            return null;
        }
        const instance = component.createObject(root, props ?? {});
        const instances = Object.assign({}, root.instances);
        instances[name] = instance;
        root.instances = instances;
        return instance;
    }

    function release(name) {
        const counts = Object.assign({}, root.counts);
        counts[name] = Math.max(0, (counts[name] ?? 0) - 1);
        root.counts = counts;
        if (counts[name] > 0 || !root.instances[name])
            return;
        const instances = Object.assign({}, root.instances);
        const instance = instances[name];
        delete instances[name];
        root.instances = instances;
        Qt.callLater(() => instance.destroy());
    }

    function get(name) {
        return root.instances[name] ?? null;
    }

    function held(name) {
        return (root.counts[name] ?? 0) > 0;
    }

    Connections {
        target: root.booted ? GlobalStates : null
        function onOverviewOpenChanged() {
            if (!GlobalStates.overviewOpen || root.held("overview"))
                return;
            GlobalStates.overviewOpen = false;
            RyokuHost.route([GlobalStates.searchOnlyMode ? "launcher" : "overview"]);
        }
        function onSessionOpenChanged() {
            if (!GlobalStates.sessionOpen || root.held("sessionScreen"))
                return;
            GlobalStates.sessionOpen = false;
            RyokuHost.route(["power"]);
        }
        function onCheatsheetOpenChanged() {
            if (!GlobalStates.cheatsheetOpen || root.held("cheatsheet"))
                return;
            GlobalStates.cheatsheetOpen = false;
            RyokuHost.route(["cheatsheet"]);
        }
        function onWallpaperSelectorOpenChanged() {
            if (!GlobalStates.wallpaperSelectorOpen || root.held("wallpaperSelector"))
                return;
            GlobalStates.wallpaperSelectorOpen = false;
            Quickshell.execDetached(["ryogami", "wallpaper", "ui"]);
        }
        function onSidebarRightOpenChanged() {
            // The control menu is Ryoku's route; it opens the selected sidebar, ii's or another.
            // While ii's own is the open one, its component answers a close itself.
            if (!GlobalStates.sidebarRightOpen || root.iiSidebarOpen)
                return;
            GlobalStates.sidebarRightOpen = false;
            RyokuHost.route(["quicksettings"]);
        }
    }

    // ii's record button and indicator read upstream's recorder state; Ryoku's Recorder owns recording.
    Connections {
        target: root.booted ? RyokuHost.recorder : null
        function onActiveChanged() {
            Persistent.states.screenRecord.active = RyokuHost.recorder.active;
        }
    }
}

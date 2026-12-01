import QtQuick
import Quickshell
import "../../../services"

// The Tansu Phone launcher on its own: Ryoku's launcher route (Super+Space)
// drives this controller. It owns no bar, quick panel or notification host; it
// opens the phone app drawer (upstream's Apps screen, LauncherFace.qml) in a
// standalone phone on the selected monitor.
Scope {
    id: root
    property bool open: false
    property var targetScreen: null
    readonly property bool shown: root.open
    readonly property var surface: surfaceLoader.item

    function screenFor(mon) {
        for (const screen of Quickshell.screens)
            if (screen.name === mon) return screen;
        return Quickshell.screens[0] ?? null;
    }
    function show(mon) {
        if (PhoneLink.panel) PhoneLink.panel.close();
        root.targetScreen = root.screenFor(mon);
        root.open = true;
    }
    function hide() { root.open = false; }
    function toggle(mon) { root.open ? root.hide() : root.show(mon); }
    function stateDump() {
        return {open: root.open, query: root.surface ? root.surface.query : "",
            resultCount: root.surface ? root.surface.resultCount : 0,
            monitor: root.targetScreen ? root.targetScreen.name : ""};
    }
    function search(text) { if (root.surface) root.surface.search(text); }

    Loader {
        id: surfaceLoader
        active: root.open
        sourceComponent: LauncherWindow {
            screen: root.targetScreen
            onCloseRequested: root.hide()
        }
    }
}

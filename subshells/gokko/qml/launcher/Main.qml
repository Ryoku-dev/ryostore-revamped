import QtQuick
import Quickshell
import gokko

Item {
    id: launcher

    readonly property bool shown: !!Runtime.launcher && Runtime.launcher.launcherOpenRequested

    function show(mon) {
        Runtime.launcher.launcherMonitor = mon || "";
        Runtime.launcher.launcherOpenRequested = true;
    }

    function hide() {
        if (Runtime.launcher)
            Runtime.launcher.launcherOpenRequested = false;

    }

    function toggle(mon) {
        if (shown)
            hide();
        else
            show(mon);
    }

    function stateDump() {
        return JSON.stringify({
            "shown": shown,
            "monitor": Runtime.launcher.launcherMonitor,
            "query": Runtime.launcher.launcherQuery
        });
    }

    width: 0
    height: 0
    Component.onCompleted: Runtime.launcherUsers++
    Component.onDestruction: {
        hide();
        Qt.callLater(function() {
            Runtime.launcherUsers--;
        });
    }

    Connections {
        function onLauncherDismissed() {
            launcher.hide();
        }

        target: Runtime.launcher
    }

    Variants {
        model: Runtime.launcher ? Quickshell.screens : []

        SpotlightWindow {
            controller: Runtime.launcher
        }

    }

}

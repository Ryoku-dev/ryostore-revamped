import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Ryoku
import gokko

Item {
    id: scene

    property var modelData: null
    readonly property string iconHook: decodeURIComponent(String(Qt.resolvedUrl("../bin/gokko-icons.py")).replace(/^file:\/\//, ""))

    width: 0
    height: 0
    Component.onCompleted: {
        Runtime.fullUsers++;
        Runtime.widgets = widgets;
        Ryoku.Shells.desktopCanvas = widgets;
        icons.running = true;
    }
    Component.onDestruction: {
        if (Ryoku.Shells.desktopCanvas === widgets)
            Ryoku.Shells.desktopCanvas = null;

        if (Runtime.widgets === widgets)
            Runtime.widgets = null;

        Qt.callLater(function() {
            Runtime.fullUsers--;
        });
        Quickshell.execDetached(["python3", scene.iconHook, "restore"]);
    }

    DesktopWidgets {
        id: widgets

        hub: Runtime
    }

    Process {
        id: icons

        command: ["python3", scene.iconHook, "activate"]
        onExited: (code, status) => {
            if (code === 0)
                Runtime.dock.rebuild();

        }
    }

}

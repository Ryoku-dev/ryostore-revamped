pragma Singleton
import QtQuick
import Quickshell
import inir.modules.common
import inir.modules.iris
import shell.services as Ryoku

Singleton {
    id: runtime
    property int barUsers: 0
    property int fullUsers: 0
    readonly property bool barActive: barUsers > 0
    readonly property bool fullActive: fullUsers > 0
    readonly property bool active: barActive || fullActive

    function acquire(part) {
        if (part === "bar") barUsers++
        else if (part === "full") fullUsers++
    }
    function release(part) {
        if (part === "bar") barUsers = Math.max(0, barUsers - 1)
        else if (part === "full") fullUsers = Math.max(0, fullUsers - 1)
    }
    onActiveChanged: {
        if (active && Config.ready) boot.restart()
        else if (!active) {
            boot.stop()
            GlobalStates.shellEntryReady = false
            GlobalStates.deferredPanelsReady = false
        }
    }
    Connections {
        target: Config
        function onReadyChanged() { if (Config.ready && runtime.active) boot.restart() }
    }
    Timer {
        id: boot
        interval: 200
        onTriggered: {
            GlobalStates.shellEntryReady = true
            GlobalStates.deferredPanelsReady = true
        }
    }
    Binding {
        when: runtime.active
        target: Ryoku.Shells
        property: "notificationMs"
        value: Math.round(Math.max(2000, Math.min(12000, Number(Ryoku.Config.inir?.iris?.notifications?.duration ?? 4000))))
    }
    Loader {
        active: runtime.active && Config.ready && Directories.ready
        sourceComponent: ShellIrisPanelsImpl {
            barPanels: runtime.barActive
            extraPanels: runtime.fullActive
        }
    }
    Loader {
        active: runtime.fullActive && Config.ready && Directories.ready
        source: Qt.resolvedUrl("FullPanels.qml")
    }
}

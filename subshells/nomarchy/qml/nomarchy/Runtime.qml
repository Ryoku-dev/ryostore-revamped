pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import ".." as Backend
import "../services" as Services

Singleton {
    id: runtime
    property int barUsers: 0
    property int fullUsers: 0
    property int launcherUsers: 0
    readonly property bool barActive: barUsers > 0
    readonly property bool fullActive: fullUsers > 0
    readonly property bool active: barActive || fullActive || launcherUsers > 0
    readonly property var host: hostLoader.item
    readonly property var appLibrary: library.item
    property string menuRequest: "root"
    property bool settingsOpen: false
    function openSettings() { settingsOpen = true; if (settingsLoader.item) settingsLoader.item.open('{"menu":"style.bar"}') }
    property bool settingsReady: false
    readonly property string itemPath: String(Qt.resolvedUrl("../..")).replace(/^file:\/\//, "")
    readonly property string directory: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/ryoku/subshells/nomarchy"

    onBarActiveChanged: if (!barActive) settingsOpen = false
    Connections {
        target: settingsLoader.item
        function onOpenedChanged() { if (settingsLoader.item && !settingsLoader.item.opened) runtime.settingsOpen = false }
    }
    function acquire(part) {
        if (part === "bar") barUsers++
        else if (part === "full") fullUsers++
        else if (part === "launcher") launcherUsers++
    }
    function release(part) {
        if (part === "bar") barUsers = Math.max(0, barUsers - 1)
        else if (part === "full") fullUsers = Math.max(0, fullUsers - 1)
        else if (part === "launcher") launcherUsers = Math.max(0, launcherUsers - 1)
    }
    Process {
        command: ["env", "RYOKU_ITEM_DIR=" + runtime.itemPath, "RYOKU_ITEM_ID=nomarchy", runtime.itemPath + "/bin/activate", "--prepare"]
        running: runtime.active && !runtime.settingsReady
        onExited: (code, status) => {
            runtime.settingsReady = code === 0
            if (code !== 0) console.error("Nomarchy could not prepare its private settings")
        }
    }
    Loader {
        id: settingsLoader
        active: runtime.barActive && runtime.settingsReady && runtime.settingsOpen
        source: Qt.resolvedUrl("../bar/Settings.qml")
    }
    Loader {
        id: library
        active: runtime.active && runtime.settingsReady
        sourceComponent: Services.AppLibrary {}
    }
    Loader {
        id: hostLoader
        active: (runtime.barActive || runtime.fullActive) && runtime.settingsReady
        sourceComponent: Backend.Host {
            barEnabled: runtime.barActive
            extrasEnabled: runtime.fullActive
            appLibrary: runtime.appLibrary
            userConfigPath: runtime.directory + "/shell.json"
        }
    }
}

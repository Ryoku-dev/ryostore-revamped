pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import ".." as Backend
import "../services" as Services
import "../plugins/osd" as OsdPlugin
import shell.services as Ryoku

Singleton {
    id: runtime
    property int barUsers: 0
    property int fullUsers: 0
    property int launcherUsers: 0
    // Parts selected on their own in Hub (qml/components/<kind>/nomarchy-*).
    // They prepare the private settings and the app library like the launcher,
    // never the Host, which only the bar and the complete subshell bring.
    property int componentUsers: 0
    property int osdUsers: 0
    readonly property bool barActive: barUsers > 0
    readonly property bool fullActive: fullUsers > 0
    readonly property bool active: barActive || fullActive || launcherUsers > 0 || componentUsers > 0
    // Whether the Host's own plugins draw these parts right now.
    readonly property bool hostShowsOsd: fullActive && settingsReady && (Ryoku.Config.nomarchy?.osd ?? true)
    readonly property bool hostShowsNotifications: fullActive && settingsReady && (Ryoku.Config.nomarchy?.notifications ?? true)
    // The OSD selected on its own, while the Host's does not show.
    readonly property var osd: osdLoader.item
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
        else {
            componentUsers++
            if (part === "osd") osdUsers++
        }
    }
    function release(part) {
        if (part === "bar") barUsers = Math.max(0, barUsers - 1)
        else if (part === "full") fullUsers = Math.max(0, fullUsers - 1)
        else if (part === "launcher") launcherUsers = Math.max(0, launcherUsers - 1)
        else {
            componentUsers = Math.max(0, componentUsers - 1)
            if (part === "osd") osdUsers = Math.max(0, osdUsers - 1)
        }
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
    Loader {
        id: osdLoader
        active: runtime.osdUsers > 0 && runtime.settingsReady && !runtime.hostShowsOsd
        sourceComponent: OsdPlugin.Osd {}
    }
}

pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Host
import ".."
import "common"

Singleton {
    id: root

    property int barUsers: 0
    property int subshellUsers: 0
    property int dockUsers: 0
    readonly property bool barActive: barUsers > 0
    readonly property bool subshellActive: subshellUsers > 0
    readonly property bool inUse: barActive || subshellActive || dockUsers > 0
    readonly property var settingsWindow: settings.item

    function closeExtras(): void {
        GlobalStates.sidebarLeftOpen = false;
        GlobalStates.sidebarRightOpen = false;
        GlobalStates.sessionOpen = false;
        GlobalStates.mediaControlsOpen = false;
        GlobalStates.modesOpen = false;
    }

    onSubshellActiveChanged: if (!subshellActive) closeExtras()
    onBarActiveChanged: {
        if (!barActive) {
            GlobalStates.closeAllBarPopups();
            GlobalStates.osdBrightnessOpen = false;
            GlobalStates.osdVolumeOpen = false;
            GlobalStates.editMode = false;
        }
    }
    onInUseChanged: if (!inUse) {
        GlobalStates.settingsOpen = false;
        GlobalStates.settingsPendingPageName = "";
    }

    LazyLoader {
        id: settings
        active: root.inUse && (GlobalStates.settingsOpen || GlobalStates.settingsPendingPageName !== "")
        source: Qt.resolvedUrl("../settings/Window.qml")
    }

    Connections {
        target: Host.ShellState
        function onSurfaceRequested(id, monitor, context): void {
            if (!root.inUse) return;
            const base = id.split("#")[0];
            if (base === "settings") GlobalStates.openSettings();
            if (!root.subshellActive) return;
            if (base === "sidebar-left") GlobalStates.toggleLeftSidebar(monitor);
            if (base === "sidebar-right" || base === "dashboard") GlobalStates.toggleRightSidebar(monitor);
            if (base === "session") GlobalStates.sessionOpen = !GlobalStates.sessionOpen;
        }
    }

    IpcHandler {
        target: "imi"
        function open(): void { if (root.inUse) GlobalStates.openSettings(); }
        function openSettings(): void { if (root.inUse) GlobalStates.openSettings(); }
        function toggle(): void { if (root.barActive) GlobalStates.editMode = !GlobalStates.editMode; }
    }
}

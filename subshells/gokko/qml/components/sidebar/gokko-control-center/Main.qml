import QtQuick
import gokko

// MacShell's Control Center as Ryoku's control menu. The Control Center opens
// on MacBar's window of the focused output; this entry follows `active` and
// reports back when the panel is closed from inside.
Item {
    id: sidebar

    property var screen
    property real us: 1
    property bool active: false
    property real availableWidth: 0
    property real availableHeight: 0
    readonly property string placement: "right"
    readonly property bool open: !!Runtime.bar && Runtime.bar.hostPop === "cc"

    signal closeRequested()

    function sync() {
        if (!Runtime.bar)
            return;
        if (sidebar.active && !sidebar.open)
            Runtime.bar.ccRequest(true);
        else if (!sidebar.active && sidebar.open)
            Runtime.bar.ccRequest(false);
    }

    width: 0
    height: 0
    onActiveChanged: sidebar.sync()
    onOpenChanged: if (sidebar.active && !sidebar.open) sidebar.closeRequested()
    Component.onCompleted: {
        Runtime.sidebarUsers++;
        Qt.callLater(sidebar.sync);
    }
    Component.onDestruction: {
        if (sidebar.open && Runtime.bar)
            Runtime.bar.ccRequest(false);
        Qt.callLater(function() {
            Runtime.sidebarUsers--;
        });
    }
}

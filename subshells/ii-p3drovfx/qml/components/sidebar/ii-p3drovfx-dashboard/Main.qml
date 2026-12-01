import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../modules/common"
import "../../../modules/ii/sidebarDashboard"
import "../../.."

// ii's right sidebar (the dashboard: quick toggles, sliders, notifications,
// calendar and the rest) as Ryoku's control menu, Super+Escape. Ryoku's panel
// holds it on the right edge at full height; the content is upstream's own.
// GlobalStates.sidebarRightOpen follows the panel, as upstream's window sets it.
Item {
    id: root

    property var screen: null
    property real us: 1
    property bool active: false
    property real availableWidth: 0
    property real availableHeight: 0
    readonly property string placement: Config.options.sidebar.position === "left" ? "left" : "right"

    signal closeRequested()

    implicitWidth: Appearance.sizes.sidebarWidth
    implicitHeight: root.availableHeight

    onActiveChanged: {
        PanelHost.iiSidebarOpen = root.active;
        if (GlobalStates.sidebarRightOpen !== root.active)
            GlobalStates.sidebarRightOpen = root.active;
    }
    Component.onCompleted: PanelHost.boot()
    Component.onDestruction: PanelHost.iiSidebarOpen = false

    Connections {
        target: GlobalStates
        function onSidebarRightOpenChanged() {
            if (!GlobalStates.sidebarRightOpen && root.active)
                root.closeRequested();
        }
    }

    SidebarDashboardContent {
        anchors.fill: parent
    }
}

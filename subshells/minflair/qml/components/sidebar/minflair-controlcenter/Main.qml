import QtQuick
import "../../../Core/Services"
import "../../../Core/Windows"
import "../../../Modules/ControlCenter"

// Ryoku control menu (Super+Escape) as minflair's control center: quick
// settings tiles, sliders and the performance card. With the minflair bar on
// screen the bar opens it from its right side, as upstream does; with another
// bar it slides in as upstream's own sidebar window.
Item {
    id: root

    property var screen: null
    property real us: 1
    property bool active: false
    property real availableWidth: 0
    property real availableHeight: 0
    readonly property bool open: AppState.isWidgetOpen("controlCenter")

    signal closeRequested()

    onActiveChanged: {
        if (root.active)
            AppState.openWidget("controlCenter");
        else
            AppState.closeWidget("controlCenter");
    }
    onOpenChanged: {
        if (!root.open && root.active)
            root.closeRequested();

    }
    Component.onCompleted: {
        if (root.active)
            AppState.openWidget("controlCenter");

    }
    Component.onDestruction: AppState.closeWidget("controlCenter")

    NotificationService {
        id: notifications
    }

    WidgetLoader {
        widgetId: "controlCenter"
        sourceComponent: Component {
            ControlCenter {
                notificationService: notifications
            }

        }

    }

}

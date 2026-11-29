pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import "../shared"
import "../shared/common"
import "." as Horizontal
import "vertical" as Vertical
import "island"
import "island/core"
import "feedback/osd"
import "feedback/osd/minimalist"
import "feedback/notifications"

Scope {
    property var modelData: null

    Component.onCompleted: Runtime.barUsers++
    Component.onDestruction: Qt.callLater(() => Runtime.barUsers--)

    Variants {
        model: !BarPlacement.vertical ? Quickshell.screens : []
        Horizontal.Bar {
            required property var modelData
            screen: modelData
        }
    }
    Loader {
        active: BarPlacement.vertical
        sourceComponent: Vertical.VerticalBar {}
    }
    Loader {
        active: IslandPolicy.enabled
        sourceComponent: DynamicIsland {}
    }
    Loader {
        active: !["minimalist", "material"].includes(Config.options.osd.style)
        sourceComponent: OnScreenDisplay {}
    }
    Loader {
        active: ["minimalist", "material"].includes(Config.options.osd.style)
        sourceComponent: MinimalistOsd {}
    }
    Loader {
        active: !IslandPolicy.ownsNotifications
        sourceComponent: NotificationPopup {}
    }
}

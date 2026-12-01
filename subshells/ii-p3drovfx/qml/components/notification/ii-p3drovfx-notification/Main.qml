import QtQuick
import Quickshell
import "../../../ryoku"
import "../../../modules/common"
import "../../../modules/common/widgets"
import "../../../services"

// One ii notification card for one of Ryoku's notifications. Ryoku keeps the
// server and the column; ii's Notifications seam wraps the same notification,
// so the card keeps upstream's actions, grouping look and swipe to dismiss.
Item {
    id: root

    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: ""
    property bool showImages: true

    readonly property var wrapper: {
        const n = root.notification;
        if (!n)
            return null;
        const id = n.id + Notifications.idOffset;
        return Notifications.list.find(item => item && item.notificationId === id) ?? null;
    }
    readonly property var group: root.wrapper ? ({
        appName: root.wrapper.appName,
        appIcon: root.wrapper.appIcon,
        notifications: [root.wrapper],
        time: root.wrapper.time
    }) : null

    Component.onCompleted: {
        PanelHost.boot();
        Notifications.list;
    }

    implicitWidth: card.implicitWidth
    implicitHeight: root.group ? card.implicitHeight : 0

    NotificationGroup {
        id: card
        width: parent.width
        visible: root.group !== null
        popup: true
        notificationGroup: root.group
    }
}

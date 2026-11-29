import QtQuick

// Connections die with the bar model, even if a platform notification lives on.
Connections {
    id: link

    required property var controller
    required property var notification
    required property int notificationId

    function onClosed() {
        if (controller)
            controller.notifToastRemove(notificationId);

        link.destroy();
    }

    function onSummaryChanged() {
        if (controller)
            controller.updateNotification(notificationId, "summary", notification.summary);

    }

    function onBodyChanged() {
        if (controller)
            controller.updateNotification(notificationId, "body", notification.body);

    }

    target: notification
}

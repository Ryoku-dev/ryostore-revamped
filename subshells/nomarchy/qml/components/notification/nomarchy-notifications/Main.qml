// Nomarchy is based on Omarchy by 37signals LLC and Omarchy contributors, MIT.
// Ryoku adapter: Omarchy's notification card (plugins/notifications/components
// /NotificationCard.qml, which is purely presentational) as Ryoku's
// notification component. Ryoku keeps the server, the column and the lifespan;
// this fills the card from the notification as Omarchy's service snapshots it
// and answers its close and click. While the complete subshell's Host shows
// its own toasts, the card stays empty.
import QtQuick
import nomarchy
import nomarchy.Commons
import shell.services as Ryoku
import "../../../plugins/notifications/components" as Cards
import "../../../plugins/notifications/NotificationLogic.js" as NotificationLogic

Item {
    id: root

    property var notification: null
    property real us: 1
    property int lifespanMs: 0
    property string position: "Right"
    property bool showImages: false

    readonly property bool ownToasts: Runtime.hostShowsNotifications
    readonly property var snapshot: root.notification ? NotificationLogic.snapshotOf(root.notification, Ryoku.Notifs.arrivalMs[root.notification.id]) : null

    implicitWidth: card.implicitWidth
    implicitHeight: root.ownToasts || !root.snapshot ? 0 : card.implicitHeight
    visible: !root.ownToasts && root.snapshot !== null

    function activate() {
        const n = root.notification;
        if (!n) return;
        // Omarchy's own toasts carry a command to run in their hints.
        const argv = NotificationLogic.parseExecArgv(root.snapshot ? root.snapshot.execArgv : "");
        if (argv) {
            Util.execAppArgv(argv);
        } else {
            const actions = n.actions || [];
            for (let i = 0; i < actions.length; i++) {
                if (actions[i] && actions[i].identifier === "default") {
                    actions[i].invoke();
                    break;
                }
            }
        }
        Ryoku.Notifs.removePopup(n);
    }

    Cards.NotificationCard {
        id: card
        x: root.position === "Left" ? 0
            : root.position === "Center" ? Math.round((root.width - card.width) / 2)
            : root.width - card.width
        app: root.snapshot ? root.snapshot.app : ""
        appIcon: root.snapshot ? root.snapshot.appIcon : ""
        summary: root.snapshot ? root.snapshot.summary : ""
        body: root.snapshot ? root.snapshot.body : ""
        image: root.snapshot ? root.snapshot.image : ""
        glyph: root.snapshot ? root.snapshot.glyph : ""
        urgency: root.snapshot && root.snapshot.urgency !== undefined ? root.snapshot.urgency : 1
        timestamp: root.snapshot ? root.snapshot.timestamp : 0
        cornerRadius: Style.cornerRadius
        fontFamily: Style.font.family

        onCloseRequested: Ryoku.Notifs.dismiss(root.notification)
        onCardClicked: root.activate()
    }

    Component.onCompleted: Runtime.acquire("notification")
    Component.onDestruction: Runtime.release("notification")
}

import QtQuick
import Quickshell
import Quickshell.Io
import "shared/services"
import "shared/common"
import "extras/quickPanel"

Scope {
    id: root
    required property var modelData

    readonly property bool primary: !!modelData && Quickshell.screens.length > 0
        && modelData.name === Quickshell.screens[0].name
    readonly property var phone: phoneLoader.item

    QuickSource {
        id: quickState
        active: !!root.phone && (root.phone.open || root.phone.settingsShown)
        targetScreen: root.phone ? root.phone.targetScreen : root.modelData
    }
    NotificationSource {
        id: notifications
        doNotDisturb: !quickState.notificationsOn
        popupsSuppressed: !!root.phone && root.phone.open
    }
    MediaSource { id: media }

    Loader {
        id: phoneLoader
        active: root.primary
        sourceComponent: QuickPanel {
            source: quickState
            notificationSource: notifications
            mediaSource: media
            Component.onDestruction: {
                if (PhoneLink.panel === this) PhoneLink.panel = null;
                PanelImages.close();
            }
        }
        onLoaded: PhoneLink.panel = item
    }

    IpcHandler {
        target: root.primary ? "tansu" : ""
        function settings(): void { if (root.phone) root.phone.openSettings(root.modelData); }
        function toggle(): void { if (root.phone) root.phone.toggleOn(root.modelData); }
        function show(): void { if (root.phone) root.phone.openOn(root.modelData); }
        function hide(): void { if (root.phone) root.phone.close(); }
    }
}

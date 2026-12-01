pragma ComponentBehavior: Bound

import stage.modules.common as PlatformTime
import QtQuick
import Quickshell
import shell.services as HostServices
import "shared/common"
import "bar/island/core"
import "extras/sidebarPolicies"
import "extras/sidebarDashboard"
import "extras/mediaControls"
import "extras/bluetoothConnectionPopup"
import "extras/bluetoothPairing"
import "extras/modeFlashPopup"
import "extras/alarmRingingPopup"
import "extras/timerAlertPopup"
import "extras/screenCorners"
import "extras/wrappedFrame"
import "extras/modes"
import "shared/common/panels/windowSwitcher"
import "shared/services"
import "shared"

Scope {
    id: scene

    property var modelData: null

    readonly property bool usingWrappedFrame: Config.options.appearance.fakeScreenRounding === 3

    Component.onCompleted: {
        Runtime.subshellUsers++;
        Qt.callLater(scene.syncWallpaperPath);
    }
    Component.onDestruction: Qt.callLater(() => Runtime.subshellUsers--)

    SidebarPolicies {}
    SidebarDashboard {}

    // The session screen and the password prompt are separate parts
    // (components/powerMenu/imi-session, components/polkit/imi-polkit), which
    // imi-default selects with this bundle.
    MediaControls {}

    Loader {
        active: !IslandPolicy.ownsBluetoothPopup
        sourceComponent: BluetoothConnectionPopup {}
    }
    BluetoothPairing {}
    Loader {
        active: !IslandPolicy.ownsModeFlash && Config.options.modes.overlayEnabled
        sourceComponent: ModeFlashPopup {}
    }
    Loader {
        active: AlarmService.ringingAlarmIndex !== -1 && PlatformTime.Config.options.time.alarms.useFullscreenPopup
        sourceComponent: AlarmRingingPopup {}
    }
    Loader {
        active: TimerAlerts.alert !== null
        sourceComponent: TimerAlertPopup {}
    }
    ScreenCorners {}

    Loader {
        active: scene.usingWrappedFrame
        sourceComponent: WrappedFrame {}
    }
    Loader {
        active: Config.options.modes.overlayEnabled
        sourceComponent: ModesApp {}
    }
    WindowSwitcherPanel {}
    WindowSwitcherPeek {}
    // background.wallpaperPath follows the host Session wallpaper (used by
    // the sidebar banner and search previews).
    function syncWallpaperPath() {
        const live = HostServices.Session.wallpaper || "";
        if (live !== "" && Config.ready && Config.options.background.wallpaperPath !== live)
            Config.options.background.wallpaperPath = live;
    }
    Connections {
        target: HostServices.Session
        function onWallpaperChanged() { scene.syncWallpaperPath(); }
    }

}

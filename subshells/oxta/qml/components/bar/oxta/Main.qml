import QtQuick
import Quickshell
import shell.services as Ryoku
import "../../../modules/shell"
import "../../../modules/corners"
import "../../../modules/components"
import "../../../modules/services"
import "../../../modules/globals"
import "../../../config"

// 0xta's bar entry, one per monitor. It is Ambxst's per-screen shell
// container from shell.qml: the unified panel (frame, bar, island and, when
// the whole 0xta desktop and 0xta's dock are selected, the dock), the screen
// corners and the exclusive-zone reservations. The island opens the
// launcher, dashboard, overview and power menu inline only when those parts
// are 0xta's own selections (Visibilities); otherwise Ryoku's routes open
// whatever the user picked.
Item {
    id: root

    required property var modelData

    UnifiedShellPanel {
        id: unifiedPanel
        targetScreen: root.modelData
    }

    Loader {
        active: Config.theme.enableCorners && Config.roundness > 0
        sourceComponent: ScreenCorners {
            screen: root.modelData
        }
    }

    ReservationWindows {
        screen: root.modelData
        barEnabled: {
            const list = (Config.bar && Config.bar.screenList !== undefined ? Config.bar.screenList : []);
            return (!list || list.length === 0 || list.indexOf(screen.name) !== -1);
        }
        barPosition: unifiedPanel.barPosition
        barPinned: unifiedPanel.pinned
        barSize: (unifiedPanel.barPosition === "left" || unifiedPanel.barPosition === "right") ? unifiedPanel.barTargetWidth : unifiedPanel.barTargetHeight
        barOuterMargin: unifiedPanel.barOuterMargin
        dockEnabled: unifiedPanel.dockEnabled
        dockPosition: unifiedPanel.dockPosition
        dockPinned: unifiedPanel.dockPinned
        dockHeight: unifiedPanel.dockHeight
        containBar: unifiedPanel.containBar
        frameEnabled: (Config.bar && Config.bar.frameEnabled !== undefined ? Config.bar.frameEnabled : false)
        frameThickness: (Config.bar && Config.bar.frameThickness !== undefined ? Config.bar.frameThickness : 6)
        sidebarEnabled: false
        sidebarPinned: false
        sidebarWidth: 0
        sidebarPosition: "right"
    }

    // Ambxst's shared right-click menu; the first bar instance provides it.
    ContextMenu {
        id: contextMenu
        screen: root.modelData
        Component.onCompleted: {
            if (!Visibilities.contextMenu)
                Visibilities.setContextMenu(contextMenu);
        }
        Component.onDestruction: {
            if (Visibilities.contextMenu === contextMenu)
                Visibilities.setContextMenu(null);
        }
    }

    // Ryoku's own surfaces keep clear of the edge the bar sits on.
    Binding {
        target: Ryoku.Shells
        property: "activeBarEdge"
        value: Config.bar.position
    }
}

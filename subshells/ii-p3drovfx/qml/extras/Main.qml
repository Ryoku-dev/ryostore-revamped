import QtQuick
import Quickshell
import "../ryoku"
import "../modules/common"
import ".."
import "../modules/ii/dynamicIsland/core"

// The parts of ii that only the complete subshell brings, with upstream's own
// conditions: the dynamic island, the left sidebar (AI chat, translator, anime,
// phone and the other policies), the media controls, the screen corners and
// the overlay. Every other part is its own Ryoku component (see item.toml).
Scope {
    id: root

    property var modelData: null

    PanelClaim {
        name: "dynamicIsland"
        path: "modules/ii/dynamicIsland/DynamicIsland.qml"
        active: PanelHost.booted && IslandPolicy.enabled
    }
    PanelClaim {
        name: "sidebarPolicies"
        path: "modules/ii/sidebarPolicies/SidebarPolicies.qml"
        active: PanelHost.booted && GlobalStates.policiesEnabled && (!GlobalStates.connectModeActive || GlobalStates.connectSidebarsSeparate)
    }
    PanelClaim {
        name: "mediaControls"
        path: "modules/ii/mediaControls/MediaControls.qml"
    }
    PanelClaim {
        name: "screenCorners"
        path: "modules/ii/screenCorners/ScreenCorners.qml"
        active: PanelHost.booted && (Config.options.appearance.fakeScreenRounding !== 0 || Config.options.sidebar.cornerOpen.enable)
    }
    PanelClaim {
        name: "overlay"
        path: "modules/ii/overlay/Overlay.qml"
    }
}

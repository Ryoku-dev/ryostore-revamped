import QtQuick
import Quickshell
import "../shared/services"

Scope {
    id: root
    required property var modelData
    readonly property var surfaces: bars.instances

    readonly property var barModels: modelData && BarPositionService.loaded && SettingsService.flag("bar.visible")
        ? [{screen: modelData, position: BarPositionService.position}] : []

    TraySource { id: tray }
    Variants {
        id: bars
        model: root.barModels
        Bar {
            traySource: tray
            quickPanel: PhoneLink.panel
        }
    }
}

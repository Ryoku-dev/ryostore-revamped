import QtQuick
import gokko

Item {
    id: entry

    property var screen
    property bool surfaceVisible: true
    property bool stageEditing: false
    readonly property var surface: surfaceLoader.item

    width: 0
    height: 0
    Component.onCompleted: Runtime.dockUsers++
    Component.onDestruction: Qt.callLater(function() {
        Runtime.dockUsers--;
    })

    Loader {
        id: surfaceLoader

        active: !!Runtime.dock && Runtime.dock.settingsReady && !!entry.screen

        sourceComponent: DockSurface {
            controller: Runtime.dock
            modelData: entry.screen
            surfaceVisible: entry.surfaceVisible
            stageEditing: entry.stageEditing
        }

    }

}

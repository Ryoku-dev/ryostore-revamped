import QtQuick
import Quickshell
import gokko

Scope {
    id: barHost

    required property var controller

    ScreenshotOverlay {
        controller: barHost.controller
    }

    Variants {
        model: barHost.controller.barActive && barHost.controller.settingsReady && barHost.controller.barLayerNeeded ? Quickshell.screens : []

        Scope {
            id: output

            required property var modelData

            BarBackground {
                controller: barHost.controller
                modelData: output.modelData
            }

            BarSurface {
                id: menuBar

                controller: barHost.controller
                modelData: output.modelData
            }

            WindowSwitcher {
                controller: barHost.controller
                modelData: output.modelData
                activeOutput: menuBar.activeOutput
                backdropComponent: menuBar.backdropComponent
            }

            WallpaperPicker {
                controller: barHost.controller
                modelData: output.modelData
                activeOutput: menuBar.activeOutput
                backdropComponent: menuBar.backdropComponent
            }

        }

    }

}

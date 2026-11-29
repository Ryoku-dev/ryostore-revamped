import QtQuick
import Quickshell
import Quickshell.Wayland
import Lithic
import shell.services as Ryoku
import shell.barkit as Style

PanelWindow {
    id: root
    required property var modelData
    screen: modelData
    color: "transparent"
    implicitHeight: 44
    anchors { top: true; left: true; right: true }
    WlrLayershell.namespace: "example-bar"

    Style.StyleRect {
        anchors.fill: parent
        color: Ryoku.Theme.surface
        radius: Ryoku.Theme.designRadius(12, Ryoku.Theme.cuts.small)
        Plaque {
            anchors { left: parent.left; leftMargin: LithicTokens.space.s3; verticalCenter: parent.verticalCenter }
            text: "Applications"
            onClicked: Ryoku.ShellState.requestSurface("launcher", root.modelData.name)
        }
    }
    Component.onCompleted: Ryoku.Shells.activeBarEdge = "top"
}

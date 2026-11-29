import QtQuick
import Quickshell
import Quickshell.Wayland
import "../shared/common"
import "../shared/phone"

PanelWindow {
    id: win
    anchors { top: true; bottom: true; left: true; right: true }
    color: "transparent"
    exclusionMode: ExclusionMode.Ignore
    WlrLayershell.namespace: "ryoku:tansu-launcher"
    WlrLayershell.layer: WlrLayer.Overlay
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive
    signal closeRequested()
    readonly property string query: drawer.query
    readonly property int resultCount: drawer.results.length
    function search(text) { drawer.setText(text); }

    MouseArea {
        anchors.fill: parent
        onClicked: win.closeRequested()
    }
    Item {
        id: placement
        readonly property real fit: Math.min((win.height - 100) / phone.implicitHeight,
            (win.width - 100) / phone.implicitWidth, 0.8)
        width: phone.implicitWidth * fit
        height: phone.implicitHeight * fit
        anchors.centerIn: parent

        PhoneBody {
            id: phone
            scale: placement.fit
            transformOrigin: Item.TopLeft
            renderScale: placement.fit
            windowShown: win.visible
            yaw: 16
            pitch: 6
            LauncherFace {
                id: drawer
                x: -phone.screenInset
                y: -phone.screenInset
                renderScale: phone.renderScale
                visibleBottom: phone.faceHeight
                visibleReach: phone.faceHeight
                screenName: win.screen ? win.screen.name : ""
                onAppActivated: app => {
                    win.closeRequested();
                    if (app && typeof app.execute === "function") app.execute();
                }
                onCloseRequested: win.closeRequested()
                onDoneRequested: win.closeRequested()
            }
        }
    }
}

import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../../services"
import "../../../modules/tansu/launcher"
import "../../../modules/tansu/phone"

// One monitor's phone app drawer: upstream's LauncherFace in a PhoneBody, on an
// overlay surface that closes on a click outside the phone.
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
    readonly property int resultCount: drawer.searching ? drawer.drawerEntries.length : 0
    function search(text) { drawer.setText(text); }

    AppSource {
        id: apps
    }

    SystemClock {
        id: clock
        precision: SystemClock.Minutes
    }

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
            yaw: 16
            pitch: 6
            LauncherFace {
                id: drawer
                x: -phone.screenInset
                y: -phone.screenInset
                source: apps
                renderScale: phone.renderScale
                visibleBottom: phone.faceHeight
                visibleReach: phone.faceHeight
                screenName: win.screen ? win.screen.name : ""
                clockText: Qt.formatTime(clock.date, "hh:mmAP")
                dateText: Qt.formatDate(clock.date, "ddd, d  MMM")
                onAppActivated: app => {
                    win.closeRequested();
                    apps.launch(app);
                }
                onCloseRequested: win.closeRequested()
                onDoneRequested: win.closeRequested()
                Component.onCompleted: drawer.focusSearch()
            }
        }
    }
}

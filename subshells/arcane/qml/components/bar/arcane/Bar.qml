pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import Quickshell
import shell.services as R
import Ryoku.Ui.Singletons
import "Cards.js" as C

Paper {
    id: root
    required property string output
    property bool motion: true
    property bool showMedia: true
    property bool showWeather: true
    property bool opened: false
    property bool preview: false
    ornament: true
    signal draw(string card)
    signal settingsRequested()
    signal wallpapersRequested()
    readonly property var spaces: C.workspaces(Wm.workspaces || [], output)
    readonly property var audio: R.Audio.sink ? R.Audio.sink.audio : null
    SystemClock { id: clock; precision: SystemClock.Minutes }
    implicitHeight: 48
    RowLayout {
        anchors.left: parent.left
        anchors.right: centre.left
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: 16
        anchors.rightMargin: 12
        height: 34
        spacing: 9
        InkButton {
            colors: root.colors
            animate: root.motion
            text: root.width > 900 ? "✷  ARCANE" : "✷"
            marked: root.opened
            onClicked: root.draw("")
        }
        Rectangle { Layout.preferredWidth: 1; Layout.fillHeight: true; color: root.colors.rule }
        Flickable {
            Layout.preferredWidth: Math.min(290, workspaceRow.implicitWidth)
            Layout.maximumWidth: root.width * 0.27
            Layout.fillHeight: true
            contentWidth: workspaceRow.implicitWidth
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            Row {
                id: workspaceRow
                spacing: 3
                anchors.verticalCenter: parent.verticalCenter
                Repeater {
                    model: root.spaces
                    delegate: InkButton {
                        required property var modelData
                        required property int index
                        colors: root.colors
                        animate: root.motion
                        implicitHeight: 30
                        implicitWidth: Math.max(29, contentItem.implicitWidth + 14)
                        text: C.label(modelData,index)
                        marked: modelData.active === true
                        onClicked: if (!root.preview) Wm.focusWorkspace(C.key(modelData))
                    }
                }
            }
        }
        Item { Layout.fillWidth: true }
        InkButton {
            visible: root.showMedia && root.width > 1300 && R.Media.present
            Layout.maximumWidth: 170
            colors: root.colors
            animate: root.motion
            text: "☾  " + R.Media.line
            onClicked: root.draw("moon")
        }
    }
    InkButton {
        id: centre
        anchors.centerIn: parent
        colors: root.colors
        animate: root.motion
        text: "☉  " + Qt.formatTime(clock.date, "hh:mm") + (root.width > 1100 ? "  ·  " + Qt.formatDate(clock.date, "ddd dd MMM") : "")
        onClicked: root.draw("sun")
    }
    RowLayout {
        anchors.left: centre.right
        anchors.right: parent.right
        anchors.verticalCenter: parent.verticalCenter
        anchors.leftMargin: 12
        anchors.rightMargin: 16
        height: 34
        spacing: 6
        Item { Layout.fillWidth: true }
        InkButton {
            visible: root.showWeather && root.width > 1500 && R.Weather.available
            colors: root.colors
            animate: root.motion
            text: R.Weather.temp
            onClicked: root.draw("sun")
        }
        InkButton {
            colors: root.colors
            animate: root.motion
            text: root.width > 1000 ? "☆  " + (R.Network.connection.online ? "Linked" : "Offline") : "☆"
            onClicked: root.draw("star")
        }
        InkButton {
            colors: root.colors
            animate: root.motion
            text: "♫  " + (root.audio ? (root.audio.muted ? "Mute" : Math.round(root.audio.volume*100)+"%") : "—")
            onClicked: root.draw("temperance")
        }
        InkButton {
            visible: root.width > 950
            colors: root.colors
            animate: root.motion
            text: R.Notifs.hasUnread ? "✉  New" : "✉"
            marked: R.Notifs.hasUnread
            onClicked: root.draw("priestess")
        }
        InkButton {
            visible: R.Battery.present && root.width > 1450
            colors: root.colors
            animate: root.motion
            text: R.Battery.pct+"%"
            onClicked: root.draw("wheel")
        }
        InkButton { colors: root.colors; text: "▧"; Accessible.name: "Wallpapers"; onClicked: root.wallpapersRequested() }
        InkButton { colors: root.colors; text: "⚙"; Accessible.name: "Arcane settings"; onClicked: root.settingsRequested() }
    }
}

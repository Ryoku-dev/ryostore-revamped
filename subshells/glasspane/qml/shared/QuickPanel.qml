pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import shell.services as R

Rectangle {
    id: root
    required property var colors
    property string output: ""
    signal closeRequested()
    radius: 9; color: colors.panel; border.color: colors.border
    implicitWidth: 360; implicitHeight: body.implicitHeight+36
    readonly property var audio: R.Audio.sink ? R.Audio.sink.audio : null
    MouseArea { anchors.fill: parent }
    component ToggleTile: Button {
        id: btn
        property string glyph: ""
        property string title: ""
        property bool on: false
        Layout.fillWidth: true
        Layout.preferredHeight: 72
        hoverEnabled: true
        Accessible.name: title
        background: Rectangle { radius: 6; color: btn.on ? root.colors.accent : btn.hovered ? root.colors.hover : root.colors.field; border.color: btn.on ? "transparent" : root.colors.border; opacity: btn.enabled ? 1 : 0.5 }
        contentItem: Column {
            spacing: 4
            anchors.centerIn: parent
            Glyph { anchors.horizontalCenter: parent.horizontalCenter; text: btn.glyph; color: btn.on ? root.colors.accentText : root.colors.ink; font.pixelSize: 23 }
            Text { anchors.horizontalCenter: parent.horizontalCenter; text: btn.title; color: btn.on ? root.colors.accentText : root.colors.ink; font.pixelSize: 11; font.family: root.colors.font }
        }
    }
    ColumnLayout {
        id: body
        anchors.left: parent.left; anchors.right: parent.right; anchors.top: parent.top; anchors.margins: 18
        spacing: 15
        GridLayout {
            Layout.fillWidth: true; columns: 3; columnSpacing: 9; rowSpacing: 9
            ToggleTile { glyph: "wifi"; title: "Wi-Fi"; on: R.Network.wifiRadio; enabled: R.Network.wifiPresent; onClicked: R.Network.setWifiEnabled(!on) }
            ToggleTile { glyph: "bluetooth"; title: "Bluetooth"; on: R.BluetoothPower.enabled; enabled: R.BluetoothPower.available; onClicked: R.BluetoothPower.toggle() }
            ToggleTile { glyph: "nightlight"; title: "Night light"; on: R.Nightlight.on; onClicked: R.Nightlight.toggle() }
            ToggleTile { glyph: "do_not_disturb_on"; title: "Do not disturb"; on: R.Flags.dnd; onClicked: R.Flags.dnd=!on }
            ToggleTile { glyph: "notifications_paused"; title: "Keep awake"; on: R.Flags.keepAwake; onClicked: R.Flags.keepAwake=!on }
            ToggleTile { glyph: "settings"; title: "Settings"; onClicked: { root.closeRequested(); Quickshell.execDetached(["ryoku-shell","hub","open"]) } }
        }
        RowLayout {
            Layout.fillWidth: true
            Tile { colors: root.colors; glyph: root.audio?.muted ? "volume_off" : "volume_up"; enabled: !!root.audio; hint: "Mute"; onClicked: if(root.audio) root.audio.muted=!root.audio.muted }
            Slider { Layout.fillWidth: true; from: 0; to: 1; value: Math.min(1,root.audio?.volume || 0); enabled: !!root.audio; onMoved: if(root.audio) root.audio.volume=value }
            Text { text: Math.round((root.audio?.volume || 0)*100)+"%"; color: root.colors.ink; font.pixelSize: 11 }
        }
        RowLayout {
            Layout.fillWidth: true; visible: R.Devices.backlightAvailable
            Glyph { text: "brightness_6"; color: root.colors.ink; font.pixelSize: 23 }
            Slider { Layout.fillWidth: true; from: 1; to: 100; value: Math.max(1,R.Devices.backlightPct); onMoved: R.Devices.setBacklight(value) }
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: root.colors.border }
        RowLayout {
            Layout.fillWidth: true
            Text { Layout.fillWidth: true; text: R.Battery.present ? R.Battery.pct+"% battery" : R.Network.activeSsid || (R.Network.kind==="wired" ? "Ethernet" : "Network"); color: root.colors.muted; font.pixelSize: 12 }
            Tile { colors: root.colors; glyph: "arrow_forward"; text: "More"; onClicked: { root.closeRequested(); R.ShellState.requestSurface("sidebar-left",root.output) } }
        }
    }
}

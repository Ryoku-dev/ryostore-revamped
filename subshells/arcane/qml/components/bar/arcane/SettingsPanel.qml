pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls

Paper {
    id: root
    required property var prefs
    property bool preview: false
    signal changed()
    signal closeRequested()
    signal wallpapersRequested()
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 22
        spacing: 12
        RowLayout {
            Layout.fillWidth: true
            Text { text: "Arcane Settings"; font.family: root.colors.serif; font.pixelSize: 24; color: root.colors.ink; Layout.fillWidth: true }
            InkButton { colors: root.colors; ornamental: true; text: "×"; onClicked: root.closeRequested() }
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: root.colors.rule }
        Repeater {
            model: [{label:"Nocturne",key:"darkPaper"},{label:"Card animations",key:"motion"},{label:"Music in bar",key:"showMedia"},{label:"Weather in bar",key:"showWeather"}]
            delegate: RowLayout {
                required property var modelData
                Layout.fillWidth: true
                Text { Layout.fillWidth: true; text: modelData.label; color: root.colors.ink; font.family: root.colors.serif; font.pixelSize: 15 }
                InkButton {
                    colors: root.colors
                    ornamental: true
                    marked: !!root.prefs[modelData.key]
                    text: marked ? "On" : "Off"
                    onClicked: { root.prefs[modelData.key] = !root.prefs[modelData.key]; root.changed() }
                }
            }
        }
        Item { Layout.fillHeight: true }
        InkButton { Layout.fillWidth: true; colors: root.colors; ornamental: true; text: "Wallpapers  ·  Ryogami"; onClicked: root.wallpapersRequested() }
    }
}

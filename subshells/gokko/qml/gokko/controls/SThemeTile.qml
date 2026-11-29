import gokko
import QtQuick
import QtQuick.Effects
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import shell.services as Ryoku
import "../lib/I18n.js" as I18n
import "../lib/Fonts.js" as Fonts
import gokko as MacParts

Item {
    property var controller
    readonly property var root: controller

    id: tile
    required property var t
    property bool dark: false
    property bool split: false            // Auto: left half light, right half dark
    property bool selected: false
    property string label: ""
    signal clicked()
    width: 84; height: 78
    readonly property bool leftDark: split ? false : dark
    // the little desktop picture (left half, or the whole tile)
    Item {
        width: 84; height: 56
        Rectangle { width: 84; height: 56; radius: 8; color: tile.leftDark ? "#141416" : "#D9DDE6" }
        Rectangle {   // mini window
            x: 14; y: 9
            width: 56; height: 32
            radius: 4
            color: tile.leftDark ? "#2C2C2E" : "#FFFFFF"
            Rectangle { x: 0; y: 0; width: 15; height: parent.height; radius: 4; color: tile.leftDark ? "#3A3A3C" : "#E9E9EE" }
            Rectangle { x: 20; y: 7;  width: 28; height: 3; radius: 1.5; color: tile.leftDark ? "#5A5A5E" : "#C8C8CE" }
            Rectangle { x: 20; y: 14; width: 20; height: 3; radius: 1.5; color: tile.leftDark ? "#48484A" : "#DADADF" }
            Rectangle { x: 20; y: 21; width: 24; height: 3; radius: 1.5; color: tile.leftDark ? "#48484A" : "#DADADF" }
        }
        Rectangle {   // mini dock
            x: 26; y: 46
            width: 32; height: 6
            radius: 3
            color: tile.leftDark ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(1, 1, 1, 0.75)
        }
    }
    // Auto: the right half is the dark picture
    Item {
        visible: tile.split
        x: 42; width: 42; height: 56
        clip: true
        Item {
            x: -42; width: 84; height: 56
            Rectangle { width: 84; height: 56; radius: 8; color: true ? "#141416" : "#D9DDE6" }
            Rectangle {   // mini window
                x: 14; y: 9
                width: 56; height: 32
                radius: 4
                color: true ? "#2C2C2E" : "#FFFFFF"
                Rectangle { x: 0; y: 0; width: 15; height: parent.height; radius: 4; color: true ? "#3A3A3C" : "#E9E9EE" }
                Rectangle { x: 20; y: 7;  width: 28; height: 3; radius: 1.5; color: true ? "#5A5A5E" : "#C8C8CE" }
                Rectangle { x: 20; y: 14; width: 20; height: 3; radius: 1.5; color: true ? "#48484A" : "#DADADF" }
                Rectangle { x: 20; y: 21; width: 24; height: 3; radius: 1.5; color: true ? "#48484A" : "#DADADF" }
            }
            Rectangle {   // mini dock
                x: 26; y: 46
                width: 32; height: 6
                radius: 3
                color: true ? Qt.rgba(1, 1, 1, 0.28) : Qt.rgba(1, 1, 1, 0.75)
            }
        }
    }
    Rectangle {   // selection / outline ring
        width: 84; height: 56
        radius: 8
        color: "transparent"
        border.width: tile.selected ? 3 : 1
        border.color: tile.selected ? tile.t.accent : tile.t.sep
    }
    Text {
        y: 60
        anchors.horizontalCenter: parent.horizontalCenter
        text: I18n.tr(tile.label)
        color: tile.t.text
        font.family: root.fontForWeight(Font.Normal, tile.t.fam)
        font.pixelSize: 12
    }
    MouseArea { anchors.fill: parent; onClicked: tile.clicked() }
}

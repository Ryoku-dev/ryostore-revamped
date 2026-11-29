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

Rectangle {
    property var controller
    readonly property var root: controller

    id: gl
    property string kind: ""
    property string fam: "Open Runde"   // the selected UI font (set by the sidebar)
    property string wg: ""          // a menu-bar glyph (WGlyph.qml) instead of the hand-drawn kinds below
    property color c1: "#4FA8FF"
    property color c2: "#0A6CFF"
    width: 24; height: 24; radius: 6
    gradient: Gradient {
        GradientStop { position: 0.0; color: gl.c1 }
        GradientStop { position: 1.0; color: gl.c2 }
    }
    border.width: 1
    border.color: Qt.rgba(0, 0, 0, 0.14)

    MacParts.WGlyph { visible: gl.wg !== ""; anchors.centerIn: parent; width: 16; height: 16; kind: gl.wg; color: "white" }
    Item {
        anchors.centerIn: parent
        width: 16; height: 16
        visible: gl.wg === ""

        // dock
        Item {
            visible: gl.kind === "dock"; anchors.fill: parent
            Rectangle { x: 1; y: 11; width: 14; height: 4; radius: 2; color: "white" }
            Rectangle { x: 2;    y: 4.5; width: 3.4; height: 3.4; radius: 1; color: "white" }
            Rectangle { x: 6.3;  y: 4.5; width: 3.4; height: 3.4; radius: 1; color: "white" }
            Rectangle { x: 10.6; y: 4.5; width: 3.4; height: 3.4; radius: 1; color: "white" }
        }
        // appearance (half-filled circle)
        Item {
            visible: gl.kind === "appearance"; anchors.fill: parent
            Rectangle {
                x: 1.5; y: 1.5; width: 13; height: 13; radius: 6.5
                color: "transparent"; border.width: 2; border.color: "white"
            }
            Item {
                x: 8; y: 1.5; width: 6.5; height: 13; clip: true
                Rectangle { x: -6.5; width: 13; height: 13; radius: 6.5; color: "white" }
            }
        }
        // behavior (two toggles)
        Item {
            visible: gl.kind === "behavior"; anchors.fill: parent
            Rectangle { x: 1; y: 2; width: 14; height: 5.5; radius: 2.75; color: "white" }
            Rectangle { x: 10.2; y: 3.2; width: 3.1; height: 3.1; radius: 1.55; color: gl.c2 }
            Rectangle {
                x: 1; y: 9.5; width: 14; height: 5.5; radius: 2.75
                color: "transparent"; border.width: 1; border.color: "white"
            }
            Rectangle { x: 2.7; y: 10.7; width: 3.1; height: 3.1; radius: 1.55; color: "white" }
        }
        // widgets (three tiles and an empty slot)
        Item {
            visible: gl.kind === "widgets"; anchors.fill: parent
            Rectangle { x: 1.5; y: 1.5; width: 5.6; height: 5.6; radius: 1.6; color: "white" }
            Rectangle { x: 8.9; y: 1.5; width: 5.6; height: 5.6; radius: 1.6; color: "white" }
            Rectangle { x: 1.5; y: 8.9; width: 5.6; height: 5.6; radius: 1.6; color: "white" }
            Rectangle { x: 8.9; y: 8.9; width: 5.6; height: 5.6; radius: 1.6; color: "transparent"; border.width: 1.2; border.color: "white" }
        }
        // applications (2×2 grid)
        Item {
            visible: gl.kind === "apps"; anchors.fill: parent
            Rectangle { x: 1.5; y: 1.5; width: 5.6; height: 5.6; radius: 1.6; color: "white" }
            Rectangle { x: 8.9; y: 1.5; width: 5.6; height: 5.6; radius: 1.6; color: "white" }
            Rectangle { x: 1.5; y: 8.9; width: 5.6; height: 5.6; radius: 1.6; color: "white" }
            Rectangle { x: 8.9; y: 8.9; width: 5.6; height: 5.6; radius: 1.6; color: "white" }
        }
        // menu bar
        Item {
            visible: gl.kind === "menubar"; anchors.fill: parent
            Rectangle { x: 1; y: 2; width: 14; height: 4.5; radius: 1.5; color: "white" }
            Rectangle { x: 2.5; y: 3.4; width: 4; height: 1.6; radius: 0.8; color: gl.c2 }
            Rectangle {
                x: 1; y: 8.5; width: 14; height: 6.5; radius: 2
                color: "transparent"; border.width: 1; border.color: "white"
            }
        }
        // wallpaper (picture with a sun and hills)
        Item {
            visible: gl.kind === "wallpaper"; anchors.fill: parent
            Rectangle {
                x: 1; y: 2.5; width: 14; height: 11; radius: 2
                color: "transparent"; border.width: 1.5; border.color: "white"
            }
            Rectangle { x: 9.5; y: 4.6; width: 2.8; height: 2.8; radius: 1.4; color: "white" }
            Canvas {
                anchors.fill: parent
                onPaint: {
                    var c = getContext("2d"); c.reset(); c.fillStyle = "white";
                    c.beginPath(); c.moveTo(2.5, 12.5); c.lineTo(6.2, 7.6); c.lineTo(9.2, 11); c.lineTo(10.8, 9.4); c.lineTo(13.5, 12.5); c.closePath(); c.fill();
                }
            }
        }
        // about
        Item {
            visible: gl.kind === "about"; anchors.fill: parent
            Rectangle {
                x: 1; y: 1; width: 14; height: 14; radius: 7
                color: "transparent"; border.width: 2; border.color: "white"
            }
            Text {
                anchors.centerIn: parent
                text: "i"
                color: "white"
                font.family: Fonts.forWeight((true ? Font.Bold : Font.Normal), gl.fam); font.pixelSize: 10
                font.bold: true
            }
        }
    }
}

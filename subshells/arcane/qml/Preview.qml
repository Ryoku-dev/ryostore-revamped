import QtQuick
import Quickshell
import "components/bar/arcane" as A
import "components/bar/arcane/Cards.js" as C

ShellRoot {
    FloatingWindow {
        id: win
        title: "Arcane · The Reading"
        implicitWidth: 1160
        implicitHeight: 780
        color: "#302e26"
        A.ArcanePalette { id: scheme }
        Item {
            id: canvas
            anchors.centerIn: parent
            width: Math.min(parent.width,parent.height*16/9)
            height: width*9/16
            Rectangle { anchors.fill: parent; color: "#39372e" }
            Repeater {
                model: 8
                delegate: Rectangle {
                    required property int index
                    anchors.centerIn: parent
                    width: 160+index*116
                    height: width
                    radius: width/2
                    color: "transparent"
                    border.color: "#514735"
                }
            }
            A.Bar {
                id: bar
                x: 5; y: 5; width: parent.width-10; height: 48
                colors: scheme
                output: Quickshell.screens.length ? Quickshell.screens[0].name : ""
                opened: deck.visible
                preview: true
                showMedia: false
                showWeather: false
                onDraw: card => { deck.visible = true; if (card !== "") deck.choose(card) }
            }
            A.Reading {
                id: deck
                x: (parent.width-width)/2; y: 68; width: Math.min(parent.width-32,1060); height: Math.max(0,Math.min(590,parent.height-y-16))
                colors: scheme
                output: bar.output
                preview: true
                active: visible
                onCloseRequested: visible = false
            }
            Timer {
                interval: 1400; running: true
                onTriggered: {
                    deck.choose("magician");
                    if (Quickshell.env("ARCANE_CAPTURE")) capture.start();
                }
            }
            Timer {
                id: capture
                interval: 800
                onTriggered: canvas.grabToImage(function(result) {
                    console.log("Arcane capture", result.saveToFile(Quickshell.env("ARCANE_CAPTURE")))
                }, Qt.size(1920,1080))
            }
        }
    }
}

pragma ComponentBehavior: Bound
import QtQuick
import Ryoku.Blobs
import shell.services as R
import "../../bar/arcane/Cards.js" as C

Item {
    id: root
    required property var colors
    property var options: ({})
    readonly property string cardId: C.cards.some(c=>c.id===options.tarot) ? options.tarot : "star"
    readonly property string sinkName: R.Audio.sink ? String(R.Audio.sink.name || "") : ""
    readonly property bool wanted: visible && sinkName.length>0
    readonly property bool shared: sinkName.length>0 && R.Audio.musicSink===sinkName
    readonly property bool sharedWanted: wanted && shared
    readonly property var levels: shared ? R.AudioBars.levels : outputFeed.levels
    readonly property real peak: Math.max(0,...levels)
    readonly property real energy: shared ? R.AudioBars.energy : outputFeed.energy
    onSharedWantedChanged: R.AudioBars.setActive(root,sharedWanted)
    Component.onCompleted: R.AudioBars.setActive(root,sharedWanted)
    Component.onDestruction: R.AudioBars.setActive(root,false)

    CavaFeed {
        id: outputFeed
        active: root.wanted && !root.shared && !R.Perf.pillFrozen
        bars: 40
        framerate: 30
        method: "pipewire"
        source: root.sinkName ? root.sinkName+".monitor" : "auto"
        autosens: true
        sensitivity: 150
        noiseReduction: 25
        peakFollow: true
        staleMs: 120
    }

    Rectangle {
        anchors.fill: frame
        anchors.topMargin: 5
        color: "#44000000"
        radius: 5
    }
    Rectangle {
        id: frame
        anchors.fill: parent
        anchors.margins: 5
        color: root.colors.paper
        radius: 3
        border.color: root.colors.rule
        border.width: 1
        Rectangle {
            anchors.fill: parent
            anchors.margins: 5
            color: "transparent"
            border.color: root.colors.rule
            opacity: 0.55
        }
        Image {
            anchors.fill: parent
            source: "../../../shared/art/paper.svg"
            fillMode: Image.Tile
            opacity: root.colors.night ? 0.11 : 0.2
        }
        Repeater {
            model: 4
            delegate: Image {
                required property int index
                x: index%2 ? frame.width-width-10 : 10
                y: index>1 ? frame.height-height-10 : 10
                width: 32
                height: 32
                rotation: [0,90,270,180][index]
                source: "../../../shared/art/corner.svg"
            }
        }
        Repeater {
            model: 2
            delegate: Rectangle {
                required property int index
                anchors.centerIn: parent
                width: frame.width-56-index*20
                height: width
                radius: width/2
                color: "transparent"
                border.color: root.colors.rule
                opacity: 0.22+root.energy*0.22
            }
        }
        Repeater {
            model: 2
            delegate: Item {
                id: wing
                required property int index
                width: (frame.width-card.width)/2-17
                height: frame.height-72
                x: index===0 ? 15 : frame.width-width-15
                anchors.verticalCenter: parent.verticalCenter
                Repeater {
                    model: 12
                    delegate: Item {
                        id: band
                        required property int index
                        readonly property int frequency: Math.round(index*39/11)
                        readonly property real value: Math.max(0,Math.min(1,root.levels[frequency] || 0))
                        readonly property real reach: 0.42+0.58*Math.sin((index+1)*Math.PI/13)
                        width: wing.width
                        height: wing.height/12
                        y: index*height
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            x: wing.index===0 ? parent.width-width : 0
                            width: Math.max(2,band.width*band.reach*(0.10+0.90*Math.pow(band.value,0.65)))
                            height: Math.max(2,band.height*0.34)
                            color: band.index%4===0 ? root.colors.red : root.colors.rule
                            opacity: 0.62+band.value*0.38
                        }
                        Rectangle {
                            anchors.verticalCenter: parent.verticalCenter
                            x: wing.index===0 ? 0 : parent.width-width
                            width: 2
                            height: 2
                            color: root.colors.muted
                            opacity: 0.6
                        }
                    }
                }
            }
        }
        Rectangle {
            anchors.centerIn: card
            anchors.verticalCenterOffset: 4
            width: card.width+10
            height: card.height+10
            radius: 3
            color: "#50000000"
        }
        Rectangle {
            id: card
            anchors.centerIn: parent
            height: 239
            width: 150
            radius: 2
            color: root.colors.shadow
            border.color: root.colors.rule
            border.width: 1
            Image {
                anchors.fill: parent
                anchors.margins: 3
                source: Qt.resolvedUrl("../../bar/arcane/art/"+root.cardId+(root.colors.night ? "-night.png" : ".png"))
                fillMode: Image.PreserveAspectFit
            }
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            y: 12
            text: "✧"
            font.family: root.colors.serif
            font.pixelSize: 17
            color: root.colors.rule
            opacity: 0.65+Math.min(0.35,root.energy)
        }
        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            anchors.bottom: parent.bottom
            anchors.bottomMargin: 10
            text: "◇"
            font.pixelSize: 16
            color: root.colors.rule
        }
    }
}

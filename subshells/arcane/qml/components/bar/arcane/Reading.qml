pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Quickshell
import shell.services as R
import "Cards.js" as C

Paper {
    id: root
    required property string output
    property bool motion: true
    property string selection: ""
    property string drawnId: ""
    property real flipScale: 1
    property bool active: true
    property bool preview: false
    signal closeRequested()
    readonly property var chosen: C.cards.find(c => c.id === selection) || C.cards[0]
    readonly property real cardWidth: Math.min(132, Math.max(30, (width-76)/8.5), Math.max(30, (height-375)/1.64))
    readonly property real controlsViewportHeight: controls.height
    readonly property real controlsContentHeight: controls.item ? controls.item.contentHeight : 0
    readonly property real cardHeight: cardWidth*1.64
    function choose(id) {
        if (selection === id) return;
        selection = id;
        turn.stop();
        if (motion) turn.start();
        else { drawnId = id; flipScale = 1; }
    }
    onActiveChanged: if (!active) turn.stop()
    SequentialAnimation {
        id: turn
        NumberAnimation { target: root; property: "flipScale"; to: 0; duration: 150; easing.type: Easing.InQuad }
        ScriptAction { script: root.drawnId = root.selection }
        NumberAnimation { target: root; property: "flipScale"; to: 1; duration: 220; easing.type: Easing.OutBack }
    }
    MouseArea { anchors.fill: parent }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 7
        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                spacing: 1
                Text {
                    text: "A R C A N E"
                    font.family: root.colors.serif
                    font.pixelSize: 12
                    color: root.colors.red
                    font.bold: true
                }
                Text {
                    text: "The Reading"
                    font.family: root.colors.serif
                    font.pixelSize: 30
                    color: root.colors.ink
                }
            }
            Item { Layout.fillWidth: true }
            Text {
                text: "MAJOR ARCANA  ·  IX CARDS"
                font.family: root.colors.serif
                font.pixelSize: 11
                color: root.colors.muted
                visible: root.width > 600
            }
            InkButton {
                colors: root.colors
                animate: root.motion
                text: "Close"
                onClicked: root.closeRequested()
            }
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: root.colors.rule }
        Item {
            id: fan
            Layout.fillWidth: true
            Layout.minimumHeight: root.cardHeight + 40
            Layout.preferredHeight: root.cardHeight + 40
            Layout.maximumHeight: root.cardHeight + 40
            readonly property real step: Math.max(0, Math.min(root.cardWidth * 0.92, (width-root.cardWidth-28)/8))
            Repeater {
                model: C.cards
                delegate: Item {
                    id: slot
                    required property var modelData
                    required property int index
                    readonly property real offset: index-4
                    readonly property bool selected: root.selection === modelData.id
                    width: root.cardWidth
                    height: root.cardHeight
                    x: (fan.width-width)/2 + offset*fan.step
                    y: 14 + Math.abs(offset)*4 - (selected ? 8 : hover.hovered ? 5 : 0)
                    rotation: selected || hover.hovered ? 0 : offset*3
                    z: selected ? 20 : hover.hovered ? 19 : 9-Math.abs(offset)
                    scale: selected ? 1.05 : hover.hovered ? 1.025 : 1
                    Behavior on rotation { enabled: root.motion; NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                    Behavior on y { enabled: root.motion; NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                    Behavior on scale { enabled: root.motion; NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                    TarotFace {
                        anchors.fill: parent
                        colors: root.colors
                        card: slot.modelData
                        selected: slot.selected
                        hovered: hover.hovered
                        motion: root.motion
                    }
                    HoverHandler { id: hover }
                    TapHandler { onTapped: root.choose(slot.modelData.id) }
                    Accessible.role: Accessible.Button
                    Accessible.name: modelData.name + ", " + modelData.role
                    Accessible.onPressAction: root.choose(slot.modelData.id)
                    activeFocusOnTab: true
                    Keys.onReturnPressed: root.choose(slot.modelData.id)
                    Keys.onSpacePressed: root.choose(slot.modelData.id)
                }
            }
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: root.colors.rule }
        RowLayout {
            Layout.fillWidth: true
            Layout.minimumHeight: 0
            Layout.preferredHeight: 245
            Layout.fillHeight: true
            spacing: 18
            Item {
                id: drawn
                Layout.preferredWidth: Math.min(110,root.width*0.17)
                Layout.fillHeight: true
                Layout.alignment: Qt.AlignVCenter
                Image {
                    anchors.fill: parent
                    anchors.margins: 3
                    source: "art/" + (root.drawnId || "back") + ".svg"
                    fillMode: Image.PreserveAspectFit
                    transform: Scale {
                        origin.x: drawn.width/2
                        xScale: root.flipScale
                    }
                }
            }
            Rectangle {
                Layout.preferredWidth: 1
                Layout.fillHeight: true
                color: root.colors.rule
            }
            ColumnLayout {
                Layout.fillWidth: true
                Layout.fillHeight: true
                spacing: 7
                Text {
                    Layout.fillWidth: true
                    elide: Text.ElideRight
                    text: root.selection === "" ? "Draw a card" : root.chosen.name
                    font.family: root.colors.serif
                    font.pixelSize: 21
                    color: root.colors.ink
                }
                Text {
                    text: root.selection === "" ? "Choose an arcana above to uncover its instrument." : root.chosen.number + "  ·  " + root.chosen.role.toUpperCase()
                    font.family: root.colors.serif
                    color: root.colors.muted
                    font.pixelSize: 11
                    Layout.fillWidth: true
                    wrapMode: Text.WordWrap
                }
                Rectangle {
                    Layout.fillWidth: true
                    height: 1
                    color: root.colors.rule
                    opacity: 0.6
                }
                Loader {
                    id: controls
                    Layout.fillWidth: true
                    Layout.minimumHeight: 0
                    Layout.preferredHeight: 170
                    Layout.fillHeight: true
                    active: root.active && root.selection !== ""
                    sourceComponent: control
                }
                Component {
                    id: control
                    CardControls {
                        colors: root.colors
                        cardId: root.drawnId || root.chosen.id
                        output: root.output
                        motion: root.motion
                        preview: root.preview
                        onCloseRequested: root.closeRequested()
                    }
                }
            }
        }
    }
}

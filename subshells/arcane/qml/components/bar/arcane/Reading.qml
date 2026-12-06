pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "Cards.js" as C

Item {
    id: root
    required property var colors
    required property string output
    property bool motion: true
    property bool active: true
    property bool preview: false
    property int index: 0
    property real reveal: 0
    property bool reversed: false
    readonly property string mode: reversed ? "task" : "deck"
    readonly property string selection: C.cards[index].id
    readonly property var chosen: C.cards[index]
    readonly property real cardHeight: Math.max(0, Math.min(480, height-52, (width-92)*1.18))
    readonly property real cardWidth: cardHeight/1.59
    readonly property real spread: Math.min(105, Math.max(0,(width-cardWidth-132)/5.3))
    readonly property var selectedSlot: cardRepeater.itemAt(index)
    readonly property real controlsViewportHeight: selectedSlot ? selectedSlot.controlsViewportHeight : 0
    readonly property real controlsContentHeight: selectedSlot ? selectedSlot.controlsContentHeight : 0
    signal closeRequested()
    signal grimoireRequested()

    function currentFaceReady() { const item = cardRepeater.itemAt(index); return item ? item.faceReady : false }
    function choose(id) {
        const i = C.cards.findIndex(c => c.id === id)
        reversed = false
        if (i >= 0) index = i
    }
    function cycle(delta) {
        if (reversed) return
        index = C.wrapIndex(index+delta,C.cards.length)
        deckFocus.forceActiveFocus()
    }
    function activate() {
        if (reversed) return
        if (chosen.id === "magician") { grimoireRequested(); return }
        reversed = true
        deckFocus.forceActiveFocus()
    }
    function back() {
        if (reversed) { reversed = false; deckFocus.forceActiveFocus() }
        else closeRequested()
    }
    function enter() {
        reveal = 0
        reveal = 1
        deckFocus.forceActiveFocus()
    }
    onVisibleChanged: if (visible) enter()
    Component.onCompleted: if (visible) enter()
    Behavior on reveal { enabled: root.motion; NumberAnimation { duration: 540; easing.type: Easing.OutCubic } }

    FocusScope {
        id: deckFocus
        anchors.fill: parent
        focus: true
        Keys.onLeftPressed: if (!root.reversed) root.cycle(-1)
        Keys.onRightPressed: if (!root.reversed) root.cycle(1)
        Keys.onEscapePressed: root.back()
        Keys.onReturnPressed: if (!root.reversed) root.activate()
        Keys.onSpacePressed: if (!root.reversed) root.activate()

        MouseArea {
            anchors.fill: parent
            onClicked: root.back()
        }
        Item {
            id: pile
            anchors.fill: parent
            opacity: root.reveal
            WheelHandler {
                target: null
                enabled: !root.reversed
                property real accumulated: 0
                onWheel: event => {
                    accumulated += event.angleDelta.y || event.angleDelta.x
                    if (Math.abs(accumulated) >= 120) {
                        root.cycle(accumulated > 0 ? -1 : 1)
                        accumulated = 0
                    }
                    event.accepted = true
                }
            }
            Repeater {
                id: cardRepeater
                model: C.cards
                delegate: Item {
                    id: slot
                    required property var modelData
                    required property int index
                    readonly property int offset: C.relativeIndex(index,root.index,C.cards.length)
                    readonly property bool selected: offset === 0
                    readonly property bool turned: selected && root.reversed
                    readonly property bool faceReady: face.faceReady
                    readonly property real controlsViewportHeight: details.item ? details.item.height : 0
                    readonly property real controlsContentHeight: details.item ? details.item.contentHeight : 0
                    property real angle: turned ? 180 : 0
                    width: root.cardWidth
                    height: root.cardHeight
                    visible: Math.abs(offset) <= 2 && opacity > 0.001
                    x: (pile.width-width)/2 + offset*root.spread*root.reveal
                    y: (pile.height-height)/2 + Math.abs(offset)*19 + (1-root.reveal)*70 - (selected && !turned && hover.hovered ? 10 : 0)
                    rotation: offset*12*root.reveal
                    scale: (selected ? (!turned && hover.hovered ? 1.025 : 1) : 0.90-Math.abs(offset)*0.055)*(0.82+0.18*root.reveal)
                    opacity: selected ? 1 : root.reversed ? 0.16 : Math.abs(offset) === 1 ? 0.96 : 0.78
                    z: 10-Math.abs(offset)
                    Behavior on x { enabled: root.motion; NumberAnimation { duration: 480; easing.type: Easing.OutBack } }
                    Behavior on y { enabled: root.motion; NumberAnimation { duration: 440; easing.type: Easing.OutCubic } }
                    Behavior on rotation { enabled: root.motion; NumberAnimation { duration: 480; easing.type: Easing.OutBack } }
                    Behavior on scale { enabled: root.motion; NumberAnimation { duration: 440; easing.type: Easing.OutBack } }
                    Behavior on opacity { enabled: root.motion; NumberAnimation { duration: 300 } }
                    Behavior on angle { enabled: root.motion; NumberAnimation { duration: 580; easing.type: Easing.InOutCubic } }

                    Flipable {
                        anchors.fill: parent
                        front: TarotFace {
                            id: face
                            width: slot.width
                            height: slot.height
                            card: slot.modelData
                            colors: root.colors
                            selected: slot.selected
                            hovered: hover.hovered
                            motion: root.motion
                            faceDown: false
                            HoverHandler { id: hover; enabled: !root.reversed }
                            TapHandler {
                                enabled: !root.reversed
                                onTapped: slot.selected ? root.activate() : root.cycle(slot.offset)
                            }
                            Accessible.role: Accessible.Button
                            Accessible.name: slot.modelData.name + ", " + slot.modelData.role
                            Accessible.onPressAction: if (!root.reversed) { if (slot.selected) root.activate(); else root.cycle(slot.offset) }
                        }
                        back: Item {
                            width: slot.width
                            height: slot.height
                            enabled: slot.turned && slot.angle > 90
                            Repeater {
                                model: 6
                                delegate: Rectangle {
                                    required property int index
                                    x: -index*2
                                    y: 8+index*2
                                    width: parent.width+index*4
                                    height: parent.height+index*2
                                    color: "#15000000"
                                    radius: 5+index*3
                                }
                            }
                            Paper {
                                anchors.fill: parent
                                anchors.rightMargin: 3
                                anchors.bottomMargin: 4
                                colors: root.colors
                                MouseArea { anchors.fill: parent }
                                ColumnLayout {
                                    anchors.fill: parent
                                    anchors.margins: Math.min(20,parent.width*0.075)
                                    spacing: 10
                                    Item {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 54
                                        Column {
                                            width: parent.width
                                            anchors.centerIn: parent
                                            spacing: 3
                                            Text {
                                                width: parent.width
                                                text: slot.modelData.number + "  ·  " + slot.modelData.role.toUpperCase()
                                                horizontalAlignment: Text.AlignHCenter
                                                color: root.colors.muted
                                                font.family: root.colors.serif
                                                font.pixelSize: 10
                                            }
                                            Text {
                                                width: parent.width
                                                text: slot.modelData.name
                                                horizontalAlignment: Text.AlignHCenter
                                                elide: Text.ElideRight
                                                color: root.colors.ink
                                                font.family: root.colors.serif
                                                font.pixelSize: Math.min(19,slot.width*0.068)
                                            }
                                        }
                                        TapHandler { onTapped: root.back() }
                                        Accessible.role: Accessible.Button
                                        Accessible.name: "Turn card back"
                                        Accessible.onPressAction: root.back()
                                    }
                                    Rectangle { Layout.fillWidth: true; height: 1; color: root.colors.rule }
                                    Loader {
                                        id: details
                                        Layout.fillWidth: true
                                        Layout.fillHeight: true
                                        Layout.minimumHeight: 0
                                        active: root.active && slot.selected && (slot.turned || slot.angle > 90)
                                        sourceComponent: CardControls {
                                            colors: root.colors
                                            cardId: slot.modelData.id
                                            output: root.output
                                            motion: root.motion
                                            preview: root.preview
                                            onCloseRequested: root.closeRequested()
                                        }
                                    }
                                    Item {
                                        Layout.fillWidth: true
                                        Layout.preferredHeight: 28
                                        Text {
                                            anchors.centerIn: parent
                                            text: "✷"
                                            font.pixelSize: 19
                                            color: root.colors.rule
                                        }
                                        TapHandler { onTapped: root.back() }
                                        Accessible.role: Accessible.Button
                                        Accessible.name: "Turn card back"
                                        Accessible.onPressAction: root.back()
                                    }
                                }
                            }
                        }
                        transform: Rotation {
                            origin.x: slot.width/2
                            origin.y: slot.height/2
                            axis { x: 0; y: 1; z: 0 }
                            angle: slot.angle
                        }
                    }
                }
            }
        }
        Repeater {
            model: [-1,1]
            delegate: InkButton {
                required property int modelData
                visible: !root.reversed
                enabled: visible
                colors: root.colors
                animate: root.motion
                text: modelData < 0 ? "‹" : "›"
                Accessible.name: modelData < 0 ? "Previous card" : "Next card"
                width: 42
                height: 48
                x: Math.max(2,Math.min(root.width-width-2,(root.width-width)/2+modelData*(root.cardWidth/2+root.spread*2+65)))
                anchors.verticalCenter: parent.verticalCenter
                onClicked: root.cycle(modelData)
            }
        }
    }
}

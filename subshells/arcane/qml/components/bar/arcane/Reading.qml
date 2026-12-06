pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import "Cards.js" as C

Paper {
    id: root
    required property string output
    property bool motion: true
    property bool active: true
    property bool preview: false
    property int index: 0
    property string mode: "deck"
    readonly property string selection: C.cards[index].id
    readonly property var chosen: C.cards[index]
    function currentFaceReady() { const item = cardRepeater.itemAt(index); return item ? item.faceReady : false }
    readonly property real controlsViewportHeight: details.item ? details.item.height : 0
    readonly property real controlsContentHeight: details.item ? details.item.contentHeight : 0
    signal closeRequested()
    signal themeRequested()
    signal grimoireRequested()
    function choose(id) {
        var i = C.cards.findIndex(c => c.id === id)
        if (i >= 0) index = i
        mode = "deck"
    }
    function cycle(delta) {
        mode = "deck"
        index = C.wrapIndex(index + delta, C.cards.length)
        deckFocus.forceActiveFocus()
    }
    function activate() {
        if (chosen.id === "magician") { grimoireRequested(); return }
        mode = "task"
        deckFocus.forceActiveFocus()
    }
    function back() {
        if (mode === "task") { mode = "deck"; deckFocus.forceActiveFocus() }
        else closeRequested()
    }
    FocusScope {
        id: deckFocus
        anchors.fill: parent
        focus: true
        Keys.onLeftPressed: if (root.mode === "deck") root.cycle(-1)
        Keys.onRightPressed: if (root.mode === "deck") root.cycle(1)
        Keys.onEscapePressed: root.back()
        Keys.onReturnPressed: if (root.mode === "deck") root.activate()
        Keys.onSpacePressed: if (root.mode === "deck") root.activate()
        Component.onCompleted: forceActiveFocus()
        MouseArea { anchors.fill: parent }
        ColumnLayout {
            anchors.fill: parent
            anchors.margins: 16
            spacing: 8
            RowLayout {
                Layout.fillWidth: true
                Text {
                    text: root.mode === "task" ? "THE INSTRUMENT" : "THE DECK"
                    font.family: root.colors.serif
                    font.pixelSize: 11
                    font.letterSpacing: 2
                    color: root.colors.muted
                }
                Item { Layout.fillWidth: true }
                InkButton {
                    colors: root.colors
                    text: root.colors.night ? "☉" : "☾"
                    Accessible.name: root.colors.night ? "Light mode" : "Dark mode"
                    onClicked: root.themeRequested()
                }
                InkButton { colors: root.colors; text: "×"; Accessible.name: "Close"; onClicked: root.closeRequested() }
            }
            Rectangle { Layout.fillWidth: true; height: 1; color: root.colors.rule }
            Item {
                id: pile
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 0
                visible: root.mode === "deck"
                readonly property real cardH: Math.max(24, Math.min(height-12, 280, (width-80)*1.58))
                readonly property real cardW: cardH/1.59
                WheelHandler {
                    id: wheel
                    target: null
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
                        readonly property bool faceReady: face.faceReady
                        readonly property int offset: C.relativeIndex(index, root.index, C.cards.length)
                        visible: Math.abs(offset) <= 2
                        width: pile.cardW
                        height: pile.cardH
                        x: (pile.width-width)/2 + offset*Math.min(32,pile.width*0.075)
                        y: (pile.height-height)/2 + Math.abs(offset)*3
                        rotation: offset*8
                        scale: offset === 0 ? 1 : 0.91-Math.abs(offset)*0.035
                        opacity: offset === 0 ? 1 : Math.abs(offset) === 1 ? 0.85 : 0.55
                        z: 10-Math.abs(offset)
                        Behavior on x { enabled: root.motion; NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                        Behavior on rotation { enabled: root.motion; NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                        Behavior on scale { enabled: root.motion; NumberAnimation { duration: 250; easing.type: Easing.OutCubic } }
                        Behavior on opacity { enabled: root.motion; NumberAnimation { duration: 180 } }
                        TarotFace {
                            id: face
                            anchors.fill: parent
                            card: slot.modelData
                            colors: root.colors
                            selected: slot.offset === 0
                            hovered: hover.hovered
                            motion: root.motion
                            faceDown: false
                        }
                        HoverHandler { id: hover }
                        TapHandler { onTapped: slot.offset === 0 ? root.activate() : root.cycle(slot.offset) }
                    }
                }
            }
            Text {
                Layout.fillWidth: true
                text: root.chosen.name
                horizontalAlignment: Text.AlignHCenter
                font.family: root.colors.serif
                font.pixelSize: 21
                color: root.colors.ink
                elide: Text.ElideRight
            }
            Text {
                Layout.fillWidth: true
                text: root.chosen.number + "  ·  " + root.chosen.role.toUpperCase()
                horizontalAlignment: Text.AlignHCenter
                font.family: root.colors.serif
                font.pixelSize: 11
                color: root.colors.muted
            }
            Loader {
                id: details
                visible: active
                active: root.active && root.mode === "task"
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 0
                sourceComponent: CardControls {
                    colors: root.colors
                    cardId: root.chosen.id
                    output: root.output
                    motion: root.motion
                    preview: root.preview
                    onCloseRequested: root.closeRequested()
                }
            }
            RowLayout {
                Layout.fillWidth: true
                spacing: 6
                InkButton { visible: root.mode === "deck"; colors: root.colors; text: "‹"; Accessible.name: "Previous card"; onClicked: root.cycle(-1) }
                InkButton {
                    Layout.fillWidth: true
                    colors: root.colors
                    marked: true
                    text: root.mode === "task" ? "Return to deck" : root.chosen.id === "magician" ? "Open Grimoire" : "Draw card"
                    onClicked: root.mode === "task" ? root.back() : root.activate()
                }
                InkButton { visible: root.mode === "deck"; colors: root.colors; text: "›"; Accessible.name: "Next card"; onClicked: root.cycle(1) }
            }
            Text {
                Layout.fillWidth: true
                visible: root.mode === "deck"
                text: (root.index+1) + " / " + C.cards.length + "   ·   Scroll or use arrow keys"
                horizontalAlignment: Text.AlignHCenter
                font.family: root.colors.serif
                font.pixelSize: 10
                color: root.colors.muted
            }
        }
    }
}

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
    readonly property bool browsing: mode === "deck"
    onVisibleChanged: if (visible) { reveal = 0; reveal = 1 }
    Component.onCompleted: reveal = 1
    Behavior on reveal { enabled: root.motion; NumberAnimation { duration: 520; easing.type: Easing.OutCubic } }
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
        Paper {
            anchors.centerIn: parent
            width: Math.min(parent.width, 410)
            height: Math.min(parent.height, 390)
            colors: root.colors
            visible: !root.browsing
            MouseArea { anchors.fill: parent }
        }
        ColumnLayout {
            anchors.centerIn: parent
            width: Math.max(0,Math.min(parent.width-32,root.browsing ? 850 : 378))
            height: Math.max(0,Math.min(parent.height-32,root.browsing ? 650 : 358))
            spacing: 12
            opacity: root.reveal
            Rectangle { visible: !root.browsing; Layout.fillWidth: true; height: 1; color: root.colors.rule }
            Item {
                id: pile
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumHeight: 0
                visible: root.browsing
                readonly property real cardH: Math.max(24, Math.min(height-28, 480, width*0.75))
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
                        x: (pile.width-width)/2 + offset*Math.min(105,pile.width*0.13)*root.reveal
                        y: (pile.height-height)/2 + Math.abs(offset)*24 + (1-root.reveal)*80 - (offset === 0 && hover.hovered ? 10 : 0)
                        rotation: offset*12*root.reveal
                        scale: (offset === 0 ? (hover.hovered ? 1.025 : 1) : 0.90-Math.abs(offset)*0.055)*(0.82+0.18*root.reveal)
                        opacity: offset === 0 ? 1 : Math.abs(offset) === 1 ? 0.96 : 0.78
                        z: 10-Math.abs(offset)
                        Behavior on x { enabled: root.motion; NumberAnimation { duration: 480; easing.type: Easing.OutBack } }
                        Behavior on y { enabled: root.motion; NumberAnimation { duration: 480; easing.type: Easing.OutCubic } }
                        Behavior on rotation { enabled: root.motion; NumberAnimation { duration: 480; easing.type: Easing.OutBack } }
                        Behavior on scale { enabled: root.motion; NumberAnimation { duration: 480; easing.type: Easing.OutBack } }
                        Behavior on opacity { enabled: root.motion; NumberAnimation { duration: 300 } }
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
                font.pixelSize: root.browsing ? 30 : 21
                color: root.browsing ? "#f3e5c5" : root.colors.ink
                style: root.browsing ? Text.Outline : Text.Normal
                styleColor: "#aa171310"
                elide: Text.ElideRight
            }
            Text {
                Layout.fillWidth: true
                text: root.chosen.number + "  ·  " + root.chosen.role.toUpperCase()
                horizontalAlignment: Text.AlignHCenter
                font.family: root.colors.serif
                font.pixelSize: 11
                color: root.browsing ? "#dfcbaa" : root.colors.muted
                style: root.browsing ? Text.Outline : Text.Normal
                styleColor: "#aa171310"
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
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: false
                Layout.preferredWidth: Math.min(340,parent.width)
                Layout.maximumWidth: Math.min(340,parent.width)
                spacing: 12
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
            RowLayout {
                Layout.alignment: Qt.AlignHCenter
                Layout.fillWidth: false
                spacing: 14
                InkButton {
                    colors: root.colors
                    text: root.colors.night ? "☉" : "☾"
                    Accessible.name: root.colors.night ? "Light mode" : "Dark mode"
                    onClicked: root.themeRequested()
                }
                Text {
                    visible: root.browsing
                    text: (root.index+1) + " / " + C.cards.length + "   ·   Scroll or use arrow keys"
                    horizontalAlignment: Text.AlignHCenter
                    font.family: root.colors.serif
                    font.pixelSize: 10
                    color: "#dfcbaa"
                    style: Text.Outline
                    styleColor: "#aa171310"
                }
                InkButton { colors: root.colors; text: "×"; Accessible.name: "Close"; onClicked: root.closeRequested() }
            }
        }
    }
}

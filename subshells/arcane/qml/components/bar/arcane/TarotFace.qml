import QtQuick

Item {
    id: root
    required property var card
    required property var colors
    property bool selected: false
    property bool faceDown: false
    readonly property string artId: card.id
    readonly property bool faceReady: front.status === Image.Ready
    property bool hovered: false
    property bool motion: true
    Repeater {
        model: 7
        delegate: Rectangle {
            required property int index
            x: -4-index*2
            y: 8+index*2
            width: root.width+index*4
            height: root.height+index*3
            color: "#13000000"
            radius: 6+index*3
        }
    }
    Rectangle {
        anchors.fill: parent
        anchors.bottomMargin: 4
        anchors.rightMargin: 3
        color: "#eadbb9"
        radius: 3
        border.color: root.selected ? "#783f43" : "#94764b"
        border.width: root.selected ? 2 : 1
        Image {
            id: front
            anchors.fill: parent
            anchors.margins: 4
            source: Qt.resolvedUrl("art/" + root.artId + ".png")
            visible: !root.faceDown && status === Image.Ready
            fillMode: Image.PreserveAspectFit
            sourceSize.width: 330
            sourceSize.height: 540
        }
        Image {
            anchors.fill: parent
            anchors.margins: 4
            source: Qt.resolvedUrl("art/" + (root.faceDown ? "back" : root.artId) + ".svg")
            visible: root.faceDown || !root.faceReady
            fillMode: Image.PreserveAspectFit
            sourceSize.width: 330
            sourceSize.height: 540
        }
        Rectangle {
            anchors.fill: parent
            color: "#fff1cd"
            opacity: root.hovered ? 0.13 : 0
            Behavior on opacity { enabled: root.motion; NumberAnimation { duration: 180 } }
        }
    }
}

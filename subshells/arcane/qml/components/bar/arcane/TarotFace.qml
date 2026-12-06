import QtQuick

Item {
    id: root
    required property var card
    required property var colors
    property bool selected: false
    property bool faceDown: false
    readonly property string artId: faceDown ? "back" : card.id
    readonly property url fallbackArt: Qt.resolvedUrl("art/" + artId + ".svg")
    property bool hovered: false
    property bool motion: true
    Rectangle {
        anchors.fill: parent
        anchors.topMargin: 4
        anchors.leftMargin: 3
        color: "#27000000"
        radius: 3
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
            anchors.fill: parent
            anchors.margins: 4
            source: root.faceDown ? root.fallbackArt : Qt.resolvedUrl("art/" + root.artId + ".webp")
            onStatusChanged: if (status === Image.Error && source !== root.fallbackArt) source = root.fallbackArt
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

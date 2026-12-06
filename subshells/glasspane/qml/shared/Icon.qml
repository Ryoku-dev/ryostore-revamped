import QtQuick
import shell.services as R
Item {
    id: root
    property string appId: ""
    property string path: ""
    property color ink: "#606060"
    implicitWidth: 32
    implicitHeight: 32
    Image {
        id: art
        anchors.fill: parent
        source: root.path || R.Dock.iconFor(root.appId)
        fillMode: Image.PreserveAspectFit
        smooth: true
        visible: status===Image.Ready
    }
    Glyph { anchors.centerIn: parent; visible: !art.visible; text: "apps"; font.pixelSize: root.width*0.8; color: root.ink }
}

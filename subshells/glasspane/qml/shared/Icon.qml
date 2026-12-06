import QtQuick
import Quickshell
import shell.services as R
Item {
    id: root
    property string appId: ""
    property string path: ""
    property string themeName: ""
    property color ink: "#606060"
    property bool tray: false
    implicitWidth: 32
    implicitHeight: 32
    readonly property var entry: R.Dock.entryFor(appId)
    readonly property string preferred: R.Icons.path(themeName || entry?.icon || "",true)
    readonly property string fallback: R.Icons.appIcon(appId)
    readonly property string resolved: preferred || path || fallback || R.Dock.iconFor(appId) || ""
    Image {
        id: art
        anchors.fill: parent
        source: root.resolved
        sourceSize.width: Math.ceil(width*Screen.devicePixelRatio)
        sourceSize.height: Math.ceil(height*Screen.devicePixelRatio)
        fillMode: Image.PreserveAspectFit
        smooth: true
        mipmap: !root.tray
        visible: status===Image.Ready
    }
    Image {
        anchors.fill: parent
        visible: !art.visible
        source: Qt.resolvedUrl("icons/application.svg")
        sourceSize.width: Math.ceil(width*Screen.devicePixelRatio)
        sourceSize.height: Math.ceil(height*Screen.devicePixelRatio)
        fillMode: Image.PreserveAspectFit
        smooth: true
    }
}

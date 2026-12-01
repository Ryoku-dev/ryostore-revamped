// Shima is based on iNiR by snowarch and iNiR contributors, GPL-3.0-only.
// Ryoku adapter: iNiR's iRiS on-screen display (modules/iris/onScreenDisplay)
// as Ryoku's osd component. Ryoku makes one of these per output and kind; the
// iRiS OSD is one surface that follows its own audio, brightness and media
// feeds, so each instance only keeps it selected and RyokuRuntime hosts it.
// While Shima's bar or complete subshell runs, its panel set (or the Island)
// shows the OSD instead.
import QtQuick
import inir

Item {
    id: root

    property string kind: "volume"
    property var screen: null
    property real us: 1
    property bool shown: false
    property real value: 0
    property real maxValue: 1
    property bool muted: false
    property string icon: ""
    property url iconSource: ""
    property string label: ""

    // The iRiS surface places and reveals itself; Ryoku's host stays a point.
    readonly property string placement: "bottom"
    readonly property real reveal: 0
    implicitWidth: 1
    implicitHeight: 1

    Component.onCompleted: RyokuRuntime.acquire("osd")
    Component.onDestruction: RyokuRuntime.release("osd")
}

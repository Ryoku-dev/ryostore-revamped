import QtQuick
import "../../../"

// History-graph variant (upstream c50fb95). Upstream streamed the history from
// serpantinum-core; here the face samples SysData's host readings itself, and
// only while it is on screen, so a hidden graph costs nothing.
UsageFaceBase {
    id: root

    property real updatesPerMinute: 30
    readonly property int sampleInterval: Math.max(1, Math.min(10, Math.round(60 / Math.max(1, root.updatesPerMinute))))
    readonly property int historySize: 64

    // Set by each graph face: the line level (0..1) and the value the
    // average/peak chips summarise.
    property real sampleLevel: 0
    property real sampleValue: 0

    property var levels: []
    property var values: []
    // The headline moves with the line, not with every host sample.
    readonly property real lastValue: root.values.length > 0 ? root.values[root.values.length - 1] : root.sampleValue

    function push(list, value) {
        let next = list.length >= root.historySize ? list.slice(1) : list.slice();
        next.push(isNaN(value) ? 0 : Number(value));
        return next;
    }

    Timer {
        interval: root.sampleInterval * 1000
        repeat: true
        triggeredOnStart: true
        running: root.visible
        onTriggered: {
            root.levels = root.push(root.levels, root.sampleLevel);
            root.values = root.push(root.values, root.sampleValue);
        }
    }
}

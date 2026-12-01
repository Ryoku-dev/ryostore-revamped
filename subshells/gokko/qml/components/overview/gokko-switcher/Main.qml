import QtQuick
import gokko

// MacShell's window switcher as Ryoku's overview. Each press moves to the next
// app, as Tab does inside it; Return or a click switches, Escape cancels.
Item {
    id: switcher

    readonly property bool shown: !!Runtime.bar && Runtime.bar.swOpen

    function show(mon) {
        if (Runtime.bar && !switcher.shown)
            Runtime.bar.swNext(1);
    }

    function hide() {
        if (Runtime.bar && switcher.shown)
            Runtime.bar.swCancel();
    }

    function toggle(mon) {
        if (Runtime.bar)
            Runtime.bar.swNext(1);
    }

    function stateDump() {
        return JSON.stringify({
            "shown": switcher.shown,
            "index": Runtime.bar ? Runtime.bar.swIndex : -1
        });
    }

    width: 0
    height: 0
    Component.onCompleted: Runtime.switcherUsers++
    Component.onDestruction: {
        switcher.hide();
        Qt.callLater(function() {
            Runtime.switcherUsers--;
        });
    }
}

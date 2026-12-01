import QtQuick
import gokko

// MacShell's wallpaper picker. It browses MacShell's wallpaper folder; the
// chosen picture is applied by Ryogami (MacHost.setWallpaper).
Item {
    id: picker

    readonly property bool shown: !!Runtime.bar && Runtime.bar.wpOpen

    function show(mon) {
        if (Runtime.bar && !picker.shown)
            Runtime.bar.wpToggle();
    }

    function hide() {
        if (Runtime.bar)
            Runtime.bar.wpOpen = false;
    }

    function toggle(mon) {
        if (picker.shown)
            picker.hide();
        else
            picker.show(mon);
    }

    function stateDump() {
        return JSON.stringify({
            "shown": picker.shown,
            "folder": Runtime.bar ? Runtime.bar.wallpaperDir : ""
        });
    }

    width: 0
    height: 0
    Component.onCompleted: Runtime.wallpaperUsers++
    Component.onDestruction: {
        picker.hide();
        Qt.callLater(function() {
            Runtime.wallpaperUsers--;
        });
    }
}

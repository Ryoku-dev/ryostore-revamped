pragma Singleton

import QtQuick
import Quickshell
import Quickshell.Bluetooth
import shell.services as Ryoku

// The desktop-wide jobs MacShell used to do itself, handed to their Ryoku
// owners: session actions (no systemctl), the wallpaper (Ryogami), Night
// Shift, Keep Awake and Do Not Disturb (shared Ryoku state), forgetting a
// network (Ryoku's network service) or a device (BlueZ, as Ryoku's own
// Bluetooth menus do), updates (Hub) and screen recording (Ryoku's recorder,
// in place of MacBar's wf-recorder).
Singleton {
    // Ryoku's recorder holds every capture, wherever it was started; the clock
    // leaves pauses out.
    readonly property bool recording: Ryoku.Recorder.active
    readonly property int recordingSecs: Ryoku.Recorder.elapsedSec

    // a monitor name records that monitor, an empty one the whole desktop
    function startRecording(monitor) {
        Ryoku.Recorder.start(monitor ? ["--monitor", String(monitor)] : ["--fullscreen"]);
    }

    function stopRecording() {
        Ryoku.Recorder.stop();
    }

    // lock | suspend | logout | reboot | shutdown
    function session(action) {
        Ryoku.SessionActions.run(String(action));
    }

    function setWallpaper(path) {
        if (path)
            Quickshell.execDetached(["ryogami", "wallpaper", "set", String(path)]);
    }

    function nightLight(on, kelvin) {
        if (Ryoku.Nightlight.on !== (on === true))
            Ryoku.Nightlight.setEnabled(on === true, Number(kelvin) || Ryoku.Nightlight.temperature);
    }

    function keepAwake(on) {
        if (Ryoku.Flags.keepAwake !== (on === true))
            Ryoku.Flags.keepAwake = on === true;
    }

    function setDnd(on) {
        if (Ryoku.Flags.dnd !== (on === true))
            Ryoku.Flags.dnd = on === true;
    }

    function forgetWifi(ssid) {
        if (ssid)
            Ryoku.Network.forgetWifi(String(ssid));
    }

    function forgetDevice(address) {
        const wanted = String(address || "").toUpperCase();
        const devices = Bluetooth.devices.values;
        for (let i = 0; i < devices.length; i++) {
            if (String(devices[i].address).toUpperCase() === wanted) {
                devices[i].forget();
                return;
            }
        }
    }

    function openUpdates() {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "updates"]);
    }
}

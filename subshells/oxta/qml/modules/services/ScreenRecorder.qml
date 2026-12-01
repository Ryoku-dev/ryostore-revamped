pragma Singleton

import QtQuick
import Quickshell
import shell.services as Ryoku

/**
 * Ryoku adapter for Ambxst's ScreenRecorder. Upstream drove gpu-screen-recorder
 * through the ambxst daemon from its own record window. Ryoku Recorder owns
 * recording (and its saved notification); Ryoku Capture's overlay picks the
 * region to record. The state Ambxst's tools menu reads comes from Recorder.
 */
Singleton {
    id: root

    readonly property bool isRecording: Ryoku.Recorder.active
    readonly property string duration: Ryoku.Recorder.active ? Ryoku.Recorder.elapsedText : ""
    readonly property string lastError: Ryoku.Recorder.lastResult && !Ryoku.Recorder.lastResult.ok ? (Ryoku.Recorder.lastResult.reason || "") : ""
    readonly property string currentOutputFile: Ryoku.Recorder.lastResult ? (Ryoku.Recorder.lastResult.path || "") : ""
    readonly property bool canRecordDirectly: true
    readonly property string videosDir: (Quickshell.env("XDG_VIDEOS_DIR") || (Quickshell.env("HOME") + "/Videos")) + "/Recordings"

    // Kept for callers; Ryoku Recorder needs no warm-up.
    function initialize() {
    }

    // Open Ryoku's record target overlay (the tools menu's "record" button).
    function handOff() {
        Ryoku.Capture.recordTarget("region", []);
    }

    function toggleRecording() {
        if (Ryoku.Recorder.active)
            Ryoku.Recorder.stop();
        else
            root.handOff();
    }

    function openRecordingsFolder() {
        Quickshell.execDetached(["xdg-open", root.videosDir]);
    }
}

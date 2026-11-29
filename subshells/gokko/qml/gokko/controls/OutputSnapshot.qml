import QtQuick
import Quickshell.Io

// Capture in a separate Wayland client. Quickshell's output-transform query
// binds another wl_output that Qt can mistake for a QWaylandScreen on leave.
Item {
    id: snapshot

    property var captureSource: null
    readonly property bool hasContent: pixels.status === Image.Ready
    readonly property bool pending: capture.running || snapshot.waiting
    property bool waiting: false
    property var callbacks: []

    function captureFrame(after) {
        if (typeof after === "function")
            callbacks = callbacks.concat([after]);
        if (pending)
            return;
        if (!captureSource || !captureSource.name) {
            finish();
            return;
        }
        waiting = true;
        capture.command = ["sh", "-c", "timeout 2s grim -o \"$1\" -t png -l 1 - | base64 -w 0", "sh", String(captureSource.name)];
        capture.running = true;
    }

    function finish() {
        waiting = false;
        const ready = callbacks;
        callbacks = [];
        for (const callback of ready)
            Qt.callLater(callback);
    }

    Process {
        id: capture
        stdout: StdioCollector {
            onStreamFinished: {
                const data = text.trim();
                if (data !== "")
                    pixels.source = "data:image/png;base64," + data;
                if (data === "" || pixels.status === Image.Ready || pixels.status === Image.Error)
                    snapshot.finish();
            }
        }
        stderr: StdioCollector {
            onStreamFinished: if (text.trim() !== "") console.warn("Gokko output capture:", text.trim())
        }
    }

    Image {
        id: pixels
        anchors.fill: parent
        cache: false
        asynchronous: false
        fillMode: Image.Stretch
        onStatusChanged: if (status === Image.Ready || status === Image.Error) snapshot.finish()
    }
}

import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    // Wallpaper is reactive through the Ryoku.Session poster bridge.

    id: backend

    property string state: "idle"
    readonly property string sourcePath: decodeURIComponent(String(Qt.resolvedUrl("../shaders/liquidglass.frag")).replace(/^file:\/\//, ""))
    readonly property string outputPath: (Quickshell.env("XDG_CACHE_HOME") || Quickshell.env("HOME") + "/.cache") + "/gokko/liquidglass.frag.qsb"
    readonly property url shaderUrl: "file://" + outputPath

    function start() {
        if (state === "ready" || state === "building")
            return ;

        state = "building";
        qsbProc.running = true;
    }

    Process {
        id: qsbProc

        command: ["sh", "-c", "mkdir -p \"$(dirname \"$2\")\"; " + "for q in qsb qsb6 qsb-qt6 /usr/lib/qt6/bin/qsb /usr/lib64/qt6/bin/qsb /usr/lib/qt/bin/qsb; do " + "  if command -v \"$q\" >/dev/null 2>&1; then \"$q\" --qt6 -o \"$2\" \"$1\" && exit 0; fi; " + "done; " + "[ -f \"$1.qsb\" ] && cp \"$1.qsb\" \"$2\" && exit 0; " + "[ -f \"$HOME/.config/macdock/liquidglass.frag.qsb\" ] && cp \"$HOME/.config/macdock/liquidglass.frag.qsb\" \"$2\" && exit 0; " + "exit 1", "sh", backend.sourcePath, backend.outputPath]
        onExited: (code, status) => {
            return backend.state = (code === 0 ? "ready" : "failed");
        }

        stderr: StdioCollector {
            onStreamFinished: {
                if (text.trim() !== "") {
                    console.log("[macbar-glass] qsb:", text.trim());
                }
            }
        }

    }

}

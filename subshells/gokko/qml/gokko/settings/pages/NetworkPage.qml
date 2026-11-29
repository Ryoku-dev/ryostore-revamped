import gokko
import QtQuick
import shell.services as AuditTheme
import shell.barkit as HyperionShape
import QtQuick.Effects
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import "../../lib/I18n.js" as I18n
import "../../lib/Fonts.js" as Fonts
import gokko as MacParts

Column {
    id: netPane

    required property var controller
    required property var palette
    required property var navigation
    readonly property var root: controller
    readonly property var pal: palette
    readonly property var prefsWindow: navigation
    readonly property var macWm: controller.refMacWm
    property var devs: []

    spacing: 10
    Component.onCompleted: netProc.running = true

    Timer {
        interval: 4000
        repeat: true
        running: prefsWindow.visible
        onTriggered: {
            if (!netProc.running) {
                netProc.running = true;
            }
        }
    }

    Process {
        id: netProc

        command: ["sh", "-c", "nmcli -t -f DEVICE,TYPE,STATE,CONNECTION dev 2>/dev/null | grep -vE ':(loopback|wifi-p2p|bridge):' | while IFS=: read -r d t s c; do ip=$(ip -4 -o addr show \"$d\" 2>/dev/null | awk '{print $4}' | head -1); printf '%s\\t%s\\t%s\\t%s\\t%s\\n' \"$d\" \"$t\" \"$s\" \"$c\" \"$ip\"; done"]

        stdout: StdioCollector {
            onStreamFinished: {
                var out = [], l = text.split("\n");
                for (var i = 0; i < l.length; i++) {
                    var f = l[i].split("\t");
                    if (f.length >= 3 && f[0] !== "")
                        out.push({
                        "dev": f[0],
                        "type": f[1],
                        "state": f[2],
                        "con": f[3] || "",
                        "ip": f[4] || ""
                    });

                }
                netPane.devs = out;
            }
        }

    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        Repeater {
            model: netPane.devs

            delegate: SRow {
                required property var modelData
                readonly property bool up: modelData.state.indexOf("connected") === 0

                controller: prefsWindow.controller
                t: pal
                title: ({
                    "ethernet": I18n.tr("Ethernet"),
                    "wifi": I18n.tr("Wi-Fi"),
                    "tun": modelData.dev === "tailscale0" ? I18n.tr("Tailscale") : I18n.tr("VPN")
                })[modelData.type] || modelData.dev
                subtitle: (up ? I18n.tr("Connected") : I18n.tr("Not Connected")) + (modelData.con !== "" ? " · " + modelData.con : "") + (modelData.ip !== "" ? " · " + modelData.ip : "")

                HyperionShape.StyleRect {
                    width: 10
                    height: 10
                    radius: AuditTheme.Theme.designRadius(5, AuditTheme.Theme.cuts.small)
                    color: parent.up ? AuditTheme.Theme.primary : pal.text3
                }

            }

        }

    }

}

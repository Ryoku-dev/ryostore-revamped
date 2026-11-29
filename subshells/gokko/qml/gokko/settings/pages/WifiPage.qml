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
    id: wifiPane

    required property var controller
    required property var palette
    required property var navigation
    readonly property var root: controller
    readonly property var pal: palette
    readonly property var prefsWindow: navigation
    readonly property var macWm: controller.refMacWm
    property string ethInfo: ""
    property string confirmForgetUuid: ""
    readonly property var savedNets: root.bar ? root.bar.wifiSaved : []
    function liveNetFor(saved) {
        var nets = root.bar ? root.bar.wifiNets : [];
        for (var i = 0; i < nets.length; i++) {
            if (nets[i].ssid === saved.ssid)
                return nets[i];
        }
        return null;
    }
    function isSavedSsid(ssid) {
        for (var i = 0; i < savedNets.length; i++) {
            if (savedNets[i].ssid === ssid)
                return true;
        }
        return false;
    }
    readonly property var eth: {
        var f = ethInfo.split("\t");
        return f.length >= 2 ? {
            "dev": f[0],
            "up": f[1].indexOf("connected") === 0,
            "con": f[2] || "",
            "ip": f[3] || "",
            "speed": f[4] || ""
        } : null;
    }

    spacing: 10
    Component.onCompleted: {
        if (root.bar)
            root.bar.scanWifi();

        ethProc.running = true;
    }

    Timer {
        id: wifiConfirmReset
        interval: 4000
        onTriggered: wifiPane.confirmForgetUuid = ""
    }

    Timer {
        interval: 4000
        repeat: true
        running: prefsWindow.visible
        onTriggered: {
            if (!ethProc.running) {
                ethProc.running = true;
            }
        }
    }

    Process {
        id: ethProc

        command: ["sh", "-c", "nmcli -t -f DEVICE,TYPE,STATE,CONNECTION dev 2>/dev/null | awk -F: '$2==\"ethernet\"' | head -1 | while IFS=: read -r d t st c; do ip=$(ip -4 -o addr show \"$d\" 2>/dev/null | awk '{print $4}' | head -1); sp=$(cat /sys/class/net/$d/speed 2>/dev/null); printf '%s\t%s\t%s\t%s\t%s' \"$d\" \"$st\" \"$c\" \"$ip\" \"$sp\"; done"]

        stdout: StdioCollector {
            onStreamFinished: wifiPane.ethInfo = text.trim()
        }

    }

    // Ethernet first: it's what you're actually online through when it's plugged in
    SCard {
        controller: prefsWindow.controller
        t: pal
        visible: wifiPane.eth !== null

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Ethernet")
            subtitle: !wifiPane.eth ? "" : (wifiPane.eth.up ? I18n.tr("Connected") + (wifiPane.eth.ip !== "" ? " · " + wifiPane.eth.ip : "") + (parseInt(wifiPane.eth.speed) > 0 ? " · " + wifiPane.eth.speed + I18n.tr(" Mb/s") : "") : I18n.tr("Cable unplugged"))

            Row {
                spacing: 8

                MacParts.WGlyph {
                    width: 18
                    height: 18
                    kind: "ethernet"
                    color: pal.text
                    anchors.verticalCenter: parent.verticalCenter
                }

                HyperionShape.StyleRect {
                    width: 10
                    height: 10
                    radius: AuditTheme.Theme.designRadius(5, AuditTheme.Theme.cuts.small)
                    anchors.verticalCenter: parent.verticalCenter
                    color: wifiPane.eth && wifiPane.eth.up ? AuditTheme.Theme.primary : pal.text3
                }

            }

        }

    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Wi-Fi")
            subtitle: !root.bar ? "" : (!root.bar.wifiOn ? I18n.tr("Off") : (root.bar.wifiSsid !== "" ? I18n.tr("Connected to ") + root.bar.wifiSsid : I18n.tr("Not connected")))

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.wifiOn : false
                onToggled: (v) => {
                    if (root.bar && root.bar.wifiOn !== v)
                        root.bar.toggleWifi();

                }
            }

        }

    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        header: true
        text: I18n.tr("Nearby Networks")
        visible: root.bar && root.bar.wifiOn
    }

    SCard {
        controller: prefsWindow.controller
        t: pal
        visible: root.bar && root.bar.wifiOn

        Repeater {
            model: root.bar ? root.bar.wifiNets : []

            delegate: SRow {
                required property var modelData
                readonly property bool saved: modelData.saved || wifiPane.isSavedSsid(modelData.ssid)

                controller: prefsWindow.controller
                t: pal
                title: modelData.ssid + (modelData.inUse ? "  ✓" : "")
                subtitle: (modelData.secure ? I18n.tr("Secured") : I18n.tr("Open")) + (saved ? I18n.tr(" · Saved") : "") + " · " + modelData.signal + "%"

                SButton {
                    controller: prefsWindow.controller
                    t: pal
                    text: modelData.inUse ? I18n.tr("Connected") : (saved || !modelData.secure ? I18n.tr("Connect") : I18n.tr("Join…"))
                    enabled: !(root.bar && root.bar.wifiBusy !== "")
                    onClicked: {
                        if (modelData.inUse)
                            return ;

                        if (saved || !modelData.secure) {
                            root.bar.connectWifi(modelData.ssid, "");
                        } else {
                            prefsWindow.visible = false;
                            root.bar.wifiJoin ? root.bar.wifiJoin(modelData.ssid) : null;
                        }
                    }
                }

            }

        }

    }

    Row {
        spacing: 8

        SButton {
            controller: prefsWindow.controller
            t: pal
            text: I18n.tr("Scan Again")
            onClicked: {
                if (root.bar) {
                    root.bar.scanWifi();
                }
            }
        }

    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        color: pal.danger
        text: root.bar ? root.bar.wifiError : ""
        visible: root.bar && root.bar.wifiError !== ""
    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        header: true
        text: I18n.tr("Known Networks")
        visible: wifiPane.savedNets.length > 0
    }

    SCard {
        controller: prefsWindow.controller
        t: pal
        visible: wifiPane.savedNets.length > 0

        Repeater {
            model: wifiPane.savedNets

            delegate: SRow {
                required property var modelData
                readonly property var liveNet: wifiPane.liveNetFor(modelData)
                readonly property bool forgetting: root.bar && root.bar.wifiForgetBusy === modelData.uuid
                readonly property bool confirming: !forgetting && wifiPane.confirmForgetUuid === modelData.uuid

                controller: prefsWindow.controller
                t: pal
                title: modelData.name + (modelData.active ? "  ✓" : "")
                subtitle: forgetting ? I18n.tr("Forgetting\u2026")
                          : (confirming ? I18n.tr("Remove saved network and password?")
                             : ((modelData.ssid && modelData.ssid !== modelData.name ? modelData.ssid + " · " : "")
                                + (modelData.active ? I18n.tr("Connected")
                                   : (liveNet ? I18n.tr("In range · ") + liveNet.signal + "%" : I18n.tr("Out of range")))))

                Row {
                    spacing: 6

                    SButton {
                        controller: prefsWindow.controller
                        t: pal
                        visible: !confirming && modelData.active
                        text: I18n.tr("Disconnect")
                        onClicked: if (root.bar) root.bar.disconnectWifi(modelData.uuid)
                    }

                    SButton {
                        controller: prefsWindow.controller
                        t: pal
                        visible: !confirming && !modelData.active && liveNet !== null
                        text: I18n.tr("Connect")
                        enabled: !(root.bar && root.bar.wifiBusy !== "")
                        onClicked: if (root.bar) root.bar.connectSavedWifi(modelData.uuid, modelData.ssid || modelData.name)
                    }

                    SButton {
                        controller: prefsWindow.controller
                        t: pal
                        visible: !confirming
                        destructive: true
                        text: I18n.tr("Forget")
                        enabled: !(root.bar && root.bar.wifiForgetBusy !== "")
                        onClicked: {
                            wifiPane.confirmForgetUuid = modelData.uuid;
                            wifiConfirmReset.restart();
                        }
                    }

                    SButton {
                        controller: prefsWindow.controller
                        t: pal
                        visible: confirming
                        text: I18n.tr("Cancel")
                        onClicked: {
                            wifiPane.confirmForgetUuid = "";
                            wifiConfirmReset.stop();
                        }
                    }

                    SButton {
                        controller: prefsWindow.controller
                        t: pal
                        visible: confirming
                        filledDestructive: true
                        text: I18n.tr("Confirm")
                        enabled: !(root.bar && root.bar.wifiForgetBusy !== "")
                        onClicked: {
                            wifiPane.confirmForgetUuid = "";
                            wifiConfirmReset.stop();
                            if (root.bar)
                                root.bar.forgetWifi(modelData.uuid);
                        }
                    }

                }

            }

        }

    }

}

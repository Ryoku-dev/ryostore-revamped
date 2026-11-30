import gokko
import QtQuick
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
    id: btPane

    required property var controller
    required property var palette
    required property var navigation
    readonly property var root: controller
    readonly property var pal: palette
    readonly property var prefsWindow: navigation
    readonly property var macWm: controller.refMacWm
    readonly property var bar: root.bar
    property string confirmForgetMac: ""
    readonly property var allDevs: bar ? bar.btDevices : []
    readonly property var myDevs: allDevs.filter(function(d) {
        return d.paired || d.connected;
    })
    readonly property var nearby: allDevs.filter(function(d) {
        return !d.paired && !d.connected;
    })

    spacing: 10

    Timer {
        id: btConfirmReset
        interval: 4000
        onTriggered: btPane.confirmForgetMac = ""
    }

    Component.onCompleted: {
        if (bar) {
            bar.refreshBt();
            bar.scanBt();
        }
    }

    Timer {
        interval: 4000
        repeat: true
        running: prefsWindow.visible
        onTriggered: {
            if (btPane.bar) {
                btPane.bar.refreshBt();
            }
        }
    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Bluetooth")
            subtitle: root.bar && root.bar.btOn ? I18n.tr("This computer is discoverable as \"") + root.userName + "\"" : I18n.tr("Off")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.btOn : false
                onToggled: (v) => {
                    if (root.bar && root.bar.btOn !== v)
                        root.bar.toggleBt();

                }
            }

        }

    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        header: true
        text: I18n.tr("My Devices")
        visible: btPane.myDevs.length > 0
    }

    SCard {
        controller: prefsWindow.controller
        t: pal
        visible: btPane.myDevs.length > 0

        Repeater {
            model: btPane.myDevs

            delegate: SRow {
                required property var modelData
                readonly property bool busyThis: root.bar && root.bar.btBusy === modelData.mac
                readonly property bool confirming: !busyThis && btPane.confirmForgetMac === modelData.mac

                controller: prefsWindow.controller
                t: pal
                title: modelData.name
                subtitle: busyThis
                          ? (root.bar.btBusyAction === "forget" ? I18n.tr("Forgetting\u2026")
                             : (modelData.connected ? I18n.tr("Disconnecting\u2026") : I18n.tr("Connecting\u2026")))
                          : (confirming ? I18n.tr("Unpair and remove this device?")
                             : ((modelData.connected ? I18n.tr("Connected") : I18n.tr("Not Connected")) + (modelData.bat !== "" ? " \u00B7 " + modelData.bat + "%" : "")))

                Row {
                    spacing: 6

                    SButton {
                        controller: prefsWindow.controller
                        t: pal
                        visible: !confirming
                        text: modelData.connected ? I18n.tr("Disconnect") : I18n.tr("Connect")
                        enabled: !(root.bar && root.bar.btBusy !== "")
                        onClicked: {
                            if (root.bar)
                                root.bar.connectBt(modelData.mac, modelData.connected);
                        }
                    }

                    SButton {
                        controller: prefsWindow.controller
                        t: pal
                        visible: !confirming
                        destructive: true
                        text: I18n.tr("Forget")
                        enabled: !(root.bar && root.bar.btBusy !== "")
                        onClicked: {
                            btPane.confirmForgetMac = modelData.mac;
                            btConfirmReset.restart();
                        }
                    }

                    SButton {
                        controller: prefsWindow.controller
                        t: pal
                        visible: confirming
                        text: I18n.tr("Cancel")
                        onClicked: {
                            btPane.confirmForgetMac = "";
                            btConfirmReset.stop();
                        }
                    }

                    SButton {
                        controller: prefsWindow.controller
                        t: pal
                        visible: confirming
                        filledDestructive: true
                        text: I18n.tr("Confirm")
                        enabled: !(root.bar && root.bar.btBusy !== "")
                        onClicked: {
                            btPane.confirmForgetMac = "";
                            btConfirmReset.stop();
                            if (root.bar)
                                root.bar.forgetBt(modelData.mac);
                        }
                    }

                }

            }

        }

    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        header: true
        text: (root.bar && root.bar.btScanning) ? I18n.tr("Nearby Devices \u2014 searching\u2026") : I18n.tr("Nearby Devices")
        visible: root.bar && root.bar.btOn
    }

    SCard {
        controller: prefsWindow.controller
        t: pal
        visible: root.bar && root.bar.btOn

        Repeater {
            model: btPane.nearby

            delegate: SRow {
                required property var modelData

                controller: prefsWindow.controller
                t: pal
                title: modelData.name
                subtitle: root.bar && root.bar.btBusy === modelData.mac ? I18n.tr("Pairing\u2026") : I18n.tr("Not paired")

                SButton {
                    controller: prefsWindow.controller
                    t: pal
                    text: I18n.tr("Connect")
                    enabled: !(root.bar && root.bar.btBusy !== "")
                    onClicked: {
                        if (root.bar)
                            root.bar.connectBt(modelData.mac, false);

                    }
                }

            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            visible: btPane.nearby.length === 0
            title: root.bar && root.bar.btScanning ? I18n.tr("Searching for devices\u2026") : I18n.tr("No new devices found")
            subtitle: I18n.tr("Put the device in pairing mode, then scan again")

            SButton {
                controller: prefsWindow.controller
                t: pal
                text: I18n.tr("Scan Again")
                enabled: !(root.bar && root.bar.btScanning)
                onClicked: {
                    if (root.bar)
                        root.bar.scanBt();

                }
            }

        }

    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        text: root.bar ? root.bar.btError : ""
        visible: root.bar && root.bar.btError !== ""
    }

}

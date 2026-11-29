import gokko
import QtQuick
import shell.barkit as HyperionShape
import QtQuick.Effects
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import shell.services as Ryoku
import "../../lib/I18n.js" as I18n
import "../../lib/Fonts.js" as Fonts
import gokko as MacParts

Column {
    id: dispPane

    required property var controller
    required property var palette
    required property var navigation
    readonly property var root: controller
    readonly property var pal: palette
    readonly property var prefsWindow: navigation
    readonly property var macWm: controller.refMacWm
    property var mons: []

    spacing: 10
    Component.onCompleted: root.refreshMons()

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Brightness")

            SSlider {
                controller: prefsWindow.controller
                t: pal
                value: root.bar ? root.bar.brightness : 0.5
                onMoved: (v) => {
                    if (root.bar)
                        root.bar.setBrightness(v);

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Night Shift")
            subtitle: I18n.tr("Warmer colours to reduce blue light")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.nightOn : false
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.setNightLight(v);

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Colour Temperature")
            visible: root.bar && root.bar.nightOn

            SSlider {
                controller: prefsWindow.controller
                t: pal
                leftLabel: I18n.tr("Less Warm")
                rightLabel: I18n.tr("More Warm")
                value: root.bar ? 1 - (root.bar.nightTemp - 2500) / 3500 : 0.5
                onMoved: (v) => {
                    if (root.bar)
                        root.bar.setNightTemp(Math.round(2500 + (1 - v) * 3500));

                }
            }

        }

    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        header: true
        text: I18n.tr("Displays")
    }
    // keep / revert sheet (macOS: "Keep these display settings?")

    HyperionShape.StyleRect {
        visible: root.pendingOut !== ""
        width: parent.width
        height: 64
        radius: Ryoku.Theme.designRadius(10, Ryoku.Theme.cuts.small)
        color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.22)
        border.width: 1
        border.color: Qt.rgba(root.accent.r, root.accent.g, root.accent.b, 0.6)

        Text {
            x: 14
            anchors.verticalCenter: parent.verticalCenter
            width: parent.width - 220
            wrapMode: Text.WordWrap
            text: I18n.tr("Keep these display settings? Reverting in ") + root.revertLeft + " s."
            color: pal.text
            font.family: root.fontForWeight(Font.DemiBold, pal.fam)
            font.pixelSize: 13
            font.weight: Font.DemiBold
        }

        Row {
            anchors.right: parent.right
            anchors.rightMargin: 12
            anchors.verticalCenter: parent.verticalCenter
            spacing: 8

            SButton {
                controller: prefsWindow.controller
                t: pal
                text: I18n.tr("Revert")
                onClicked: root.revertMode()
            }

            SButton {
                controller: prefsWindow.controller
                t: pal
                text: I18n.tr("Keep Changes")
                onClicked: root.keepMode()
            }

        }

    }

    SCard {
        controller: prefsWindow.controller
        t: pal
        visible: root.monList.length > 1

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Main display")
            subtitle: I18n.tr("The Dock, the lock screen controls and new widgets go here")

            SSegmented {
                controller: prefsWindow.controller
                t: pal
                model: root.monList.map(function(m) {
                    return m.name;
                })
                segWidth: 96
                current: {
                    var p = root.monitorPrimary || root.monitor;
                    for (var i = 0; i < root.monList.length; i++) if (root.monList[i].name === p) {
                        return i;
                    }
                    return -1;
                }
                onPicked: (i) => {
                    return root.setPrimary(root.monList[i].name);
                }
            }

        }

    }

    Repeater {
        model: root.monList

        delegate: SCard {
            id: monCard

            required property var modelData
            // available modes → resolutions (largest first) and the refresh rates of the chosen one
            readonly property var modes: {
                var seen = {
                }, out = [];
                var am = modelData.availableModes || [];
                for (var i = 0; i < am.length; i++) {
                    var m = /^(\d+)x(\d+)@([\d.]+)Hz$/.exec(am[i]);
                    if (!m)
                        continue;

                    var k = m[1] + "x" + m[2] + "@" + parseFloat(m[3]).toFixed(2);
                    if (seen[k])
                        continue;

                    seen[k] = true;
                    out.push({
                        "w": parseInt(m[1]),
                        "h": parseInt(m[2]),
                        "hz": parseFloat(m[3])
                    });
                }
                return out;
            }
            readonly property var resolutions: {
                var seen = {
                }, out = [];
                for (var i = 0; i < modes.length; i++) {
                    var r = modes[i].w + "x" + modes[i].h;
                    if (!seen[r]) {
                        seen[r] = true;
                        out.push(modes[i]);
                    }
                }
                out.sort(function(a, b) {
                    return b.w * b.h - a.w * a.h;
                });
                var cur = modelData.width + "x" + modelData.height;
                if (!seen[cur])
                    out.unshift({
                    "w": modelData.width,
                    "h": modelData.height,
                    "hz": modelData.refreshRate,
                    "custom": true
                });

                return out;
            }
            property string selRes: modelData.width + "x" + modelData.height
            readonly property var rates: {
                var out = [];
                for (var i = 0; i < modes.length; i++) if (modes[i].w + "x" + modes[i].h === selRes && out.indexOf(Math.round(modes[i].hz)) < 0) {
                    out.push(Math.round(modes[i].hz));
                }
                out.sort(function(a, b) {
                    return b - a;
                });
                if (out.length === 0)
                    out.push(Math.round(modelData.refreshRate));

                return out;
            }

            function bestHz(res, hz) {
                var best = null;
                for (var i = 0; i < modes.length; i++) if (modes[i].w + "x" + modes[i].h === res && (best === null || Math.abs(modes[i].hz - hz) < Math.abs(best - hz))) {
                    best = modes[i].hz;
                }
                return best === null ? hz : best;
            }

            controller: prefsWindow.controller
            t: pal

            SRow {
                controller: prefsWindow.controller
                t: pal
                title: (modelData.description || modelData.name).replace(/\s*\(.*\)$/, "")
                subtitle: modelData.name + " · " + modelData.width + " × " + modelData.height + (modelData.refreshRate > 0 ? " @ " + Math.round(modelData.refreshRate) + " Hz" : "") + I18n.tr(" · Scale ") + modelData.scale
            }

            SRow {
                controller: prefsWindow.controller
                t: pal
                title: I18n.tr("Resolution")
                visible: root.modeControlSupported

                MacParts.SPopUp {
                    t: pal
                    model: monCard.resolutions.map(function(r) {
                        return r.w + " × " + r.h + (r.custom ? "  (current)" : "");
                    })
                    current: {
                        for (var i = 0; i < monCard.resolutions.length; i++) if (monCard.resolutions[i].w + "x" + monCard.resolutions[i].h === monCard.selRes) {
                            return i;
                        }
                        return 0;
                    }
                    onPicked: (i) => {
                        var r = monCard.resolutions[i];
                        if (r.custom)
                            return ;

                        monCard.selRes = r.w + "x" + r.h;
                        var hz = monCard.bestHz(monCard.selRes, monCard.modelData.refreshRate);
                        root.tryMode(monCard.modelData.name, monCard.selRes + "@" + hz.toFixed(2));
                    }
                }

            }

            SRow {
                controller: prefsWindow.controller
                t: pal
                title: I18n.tr("Refresh rate")
                visible: root.modeControlSupported

                MacParts.SPopUp {
                    t: pal
                    model: monCard.rates.map(function(h) {
                        return h + " Hz";
                    })
                    current: {
                        var c = Math.round(monCard.modelData.refreshRate), i = monCard.rates.indexOf(c);
                        return i < 0 ? 0 : i;
                    }
                    onPicked: (i) => {
                        var hz = monCard.bestHz(monCard.selRes, monCard.rates[i]);
                        root.tryMode(monCard.modelData.name, monCard.selRes + "@" + hz.toFixed(2));
                    }
                }

            }

        }

    }

}

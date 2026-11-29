import gokko
import QtQuick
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
    id: sndPane

    required property var controller
    required property var palette
    required property var navigation
    readonly property var root: controller
    readonly property var pal: palette
    readonly property var prefsWindow: navigation
    readonly property var macWm: controller.refMacWm
    readonly property var outs: Pipewire.nodes.values.filter(function(n) {
        return n.isSink && !n.isStream && n.audio;
    })
    readonly property var ins: Pipewire.nodes.values.filter(function(n) {
        return !n.isSink && !n.isStream && n.audio && (n.name || "").indexOf("monitor") < 0;
    })
    readonly property var src: Pipewire.defaultAudioSource

    spacing: 10

    PwObjectTracker {
        objects: [Pipewire.defaultAudioSink, Pipewire.defaultAudioSource]
    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Play user interface sound effects")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.uiSounds : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.uiSounds = v;

                }
            }

        }

    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        header: true
        text: I18n.tr("Output")
    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Output volume")

            SSlider {
                controller: prefsWindow.controller
                t: pal
                value: root.bar ? (root.bar.muted ? 0 : root.bar.volume) : 0
                onMoved: (v) => {
                    if (root.bar)
                        root.bar.setVolume(v);

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Mute")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.muted : false
                onToggled: (v) => {
                    if (root.bar && root.bar.muted !== v)
                        root.bar.toggleMute();

                }
            }

        }

        Repeater {
            model: sndPane.outs

            delegate: SRow {
                id: devRowSink

                required property var modelData
                readonly property bool cur: Pipewire.defaultAudioSink === modelData

                controller: prefsWindow.controller
                t: pal
                title: modelData.description || modelData.nickname || modelData.name
                subtitle: cur ? I18n.tr("Selected") : ""

                SButton {
                    controller: prefsWindow.controller
                    t: pal
                    text: devRowSink.cur ? I18n.tr("In Use") : I18n.tr("Use")
                    onClicked: Pipewire.preferredDefaultAudioSink = devRowSink.modelData
                }

            }

        }

    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        header: true
        text: I18n.tr("Input")
    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Input volume")

            SSlider {
                controller: prefsWindow.controller
                t: pal
                value: sndPane.src && sndPane.src.audio ? sndPane.src.audio.volume : 0
                onMoved: (v) => {
                    if (sndPane.src && sndPane.src.audio)
                        sndPane.src.audio.volume = v;

                }
            }

        }

        Repeater {
            model: sndPane.ins

            delegate: SRow {
                id: devRowSource

                required property var modelData
                readonly property bool cur: Pipewire.defaultAudioSource === modelData

                controller: prefsWindow.controller
                t: pal
                title: modelData.description || modelData.nickname || modelData.name
                subtitle: cur ? I18n.tr("Selected") : ""

                SButton {
                    controller: prefsWindow.controller
                    t: pal
                    text: devRowSource.cur ? I18n.tr("In Use") : I18n.tr("Use")
                    onClicked: Pipewire.preferredDefaultAudioSource = devRowSource.modelData
                }

            }

        }

    }

}

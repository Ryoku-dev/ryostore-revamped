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
    required property var controller
    required property var palette
    required property var navigation
    readonly property var root: controller
    readonly property var pal: palette
    readonly property var prefsWindow: navigation
    readonly property var macWm: controller.refMacWm

    spacing: 10

    SLabel {
        controller: prefsWindow.controller
        t: pal
        text: I18n.tr("Choose which controls appear in Control Center. You can also drag them around in Control Center → Edit Controls.")
    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        Repeater {
            model: root.bar ? root.bar.ccCatalog : []

            delegate: SRow {
                required property var modelData

                controller: prefsWindow.controller
                t: pal
                title: I18n.tr(modelData.label)

                SSwitch {
                    controller: prefsWindow.controller
                    t: pal
                    checked: root.bar ? root.bar.ccControls.indexOf(modelData.id) >= 0 : false
                    onToggled: (v) => {
                        if (!root.bar)
                            return ;

                        var cl = root.bar.ccControls.filter(function(x) {
                            return x !== modelData.id;
                        });
                        if (v)
                            cl.push(modelData.id);

                        root.bar.ccControls = cl;
                    }
                }

            }

        }

    }

}

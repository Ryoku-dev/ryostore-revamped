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
    id: appsCol

    required property var controller
    required property var palette
    required property var navigation
    readonly property var root: controller
    readonly property var pal: palette
    readonly property var prefsWindow: navigation
    readonly property var macWm: controller.refMacWm
    readonly property int pinCount: root.items.filter(function(i) {
        return i.kind === "app" && i.pinned && !i.special;
    }).length

    spacing: 10

    SLabel {
        controller: prefsWindow.controller
        t: pal
        header: true
        text: I18n.tr("Kept in Dock")
    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            visible: appsCol.pinCount === 0
            title: I18n.tr("No apps are kept in the Dock")
            subtitle: I18n.tr("Right-click a running app and choose Keep in Dock.")
        }

        Repeater {
            model: root.items

            delegate: SRow {
                id: appRow

                required property var modelData

                controller: prefsWindow.controller
                t: pal
                visible: modelData.kind === "app" && modelData.pinned === true && !modelData.special
                title: modelData.name || ""
                iconSource: modelData.icon ? root.iconSrc(modelData.icon) : ""

                SButton {
                    controller: prefsWindow.controller
                    t: pal
                    text: I18n.tr("Remove")
                    onClicked: root.togglePin(appRow.modelData)
                }

            }

        }

    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        text: I18n.tr("Drag icons in the Dock to reorder them. Pins are saved to ~/.config/macdock/pinned.json.")
    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Reset Dock Items")
            subtitle: I18n.tr("Go back to the default set of apps")

            SButton {
                controller: prefsWindow.controller
                t: pal
                text: I18n.tr("Reset")
                onClicked: root.resetPins()
            }

        }

    }

}

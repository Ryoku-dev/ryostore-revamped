import QtQuick
import Quickshell
import gokko

Column {
    id: page

    required property var controller
    required property var palette
    required property var navigation

    spacing: 10

    SCard {
        controller: page.controller
        t: page.palette

        SRow {
            controller: page.controller
            t: page.palette
            title: qsTr("Clipboard history")
            subtitle: qsTr("Read the history provided by cliphist")

            SSwitch {
                controller: page.controller
                t: page.palette
                checked: Preferences.get("clipHistory", true)
                onToggled: (v) => {
                    return Preferences.update({
                        "clipHistory": v
                    });
                }
            }

        }

        SRow {
            controller: page.controller
            t: page.palette
            title: qsTr("Paste after picking")
            subtitle: qsTr("Paste a clipboard entry or emoji into the focused app")

            SSwitch {
                controller: page.controller
                t: page.palette
                checked: Preferences.get("clipAutoPaste", true)
                onToggled: (v) => {
                    return Preferences.update({
                        "clipAutoPaste": v
                    });
                }
            }

        }

    }

    SButton {
        controller: page.controller
        t: page.palette
        text: qsTr("Choose the active launcher in Ryoku Settings")
        onClicked: Quickshell.execDetached(["ryoku-shell", "hub", "open", "launcher"])
    }

}

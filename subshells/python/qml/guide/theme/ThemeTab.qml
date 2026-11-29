import QtQuick
import QtQuick.Layouts
import Quickshell
import "../"
import "../../"
import "../../reusables"
import "../../reusables/guide"

GuideTab {
    id: tab
    ColumnLayout {
        anchors { left: parent.left; right: parent.right; top: parent.top; margins: 16 }
        SettingsBlob {
            Layout.fillWidth: true
            SettingsRow {
                rootObj: tab.rootObj
                title: qsTr("Desktop appearance")
                description: qsTr("Python follows the style, colours and light or dark mode chosen in Ryoku Settings.")
                ClickButton {
                    buttonText: qsTr("Open Appearance")
                    onClicked: Quickshell.execDetached(["ryoku-shell", "hub", "open", "style"])
                }
            }
        }
    }
}

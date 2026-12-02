import QtQuick
import QtQuick.Layouts
import Quickshell
import "../../"
import "../../reusables"
import "../../reusables/guide"

// Ryoku: the wallpaper preview, wallpaper folder and appearance (font, radius, blur)
// sections are Ryoku's and open from the "Desktop appearance" row; the colour themes
// list is upstream's (ThemePresetsSection), applying each theme through Ryoku.
ThemeTabState {
    id: themeTabRoot

    property real gridAvailableWidth: Math.max(0, settingsCol.width - rootObj.s(24))
    property real tileWidth: Math.max(rootObj.s(80), (gridAvailableWidth - 2 * rootObj.s(10)) / 3)

    Flickable {
        anchors.fill: parent
        anchors.topMargin: rootObj.s(8)
        anchors.leftMargin: rootObj.s(8)
        anchors.rightMargin: rootObj.s(8)
        anchors.bottomMargin: rootObj.s(4)
        contentHeight: settingsCol.implicitHeight
        contentWidth: width
        clip: true
        boundsBehavior: Flickable.StopAtBounds

        ColumnLayout {
            id: settingsCol
            width: parent.width
            spacing: rootObj.s(6)

            SettingsBlob {
                Layout.fillWidth: true
                SettingsRow {
                    rootObj: themeTabRoot.rootObj
                    title: qsTr("Desktop appearance")
                    description: qsTr("Wallpaper, fonts, colours and light or dark mode are chosen in Ryoku Settings.")
                    ClickButton {
                        buttonText: qsTr("Open Appearance")
                        onClicked: Quickshell.execDetached(["ryoku-shell", "hub", "open", "style"])
                    }
                }
            }

            ThemePresetsSection { tab: themeTabRoot }
        }
    }
}

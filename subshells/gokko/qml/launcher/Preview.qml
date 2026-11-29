import QtQuick
import shell.barkit as HyperionShape
import Ryoku.Ui.Singletons

Item {
    property var settings

    implicitWidth: 720
    implicitHeight: 250

    HyperionShape.StyleRect {
        width: parent.width - 96
        height: 56
        anchors.centerIn: parent
        radius: height / 2
        color: Tokens.paper
        border.color: Tokens.inkDim

        Text {
            anchors.centerIn: parent
            text: qsTr("Search apps, files, clipboard and emoji")
            color: Tokens.ink
        }

    }

}

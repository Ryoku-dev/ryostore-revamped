import QtQuick
import shell.barkit as Style
import "../../shared/common"
import "../../shared/common/widgets"

Item {
    id: root

    property string icon: ""
    property string label: ""
    property bool active: false
    property bool badge: false

    signal clicked()

    width: 40
    height: 40

    readonly property bool hot: area.containsMouse
    readonly property real press: area.pressed ? 2 : 0

    Style.StyleRect {
        x: Theme.shadowOffset - 1 - root.press
        y: Theme.shadowOffset - 1 - root.press
        width: root.width
        height: root.height
        radius: width / 2
        color: Theme.lineShadow
        antialiasing: true
    }

    Style.StyleRect {
        id: face
        x: root.press
        y: root.press
        width: root.width
        height: root.height
        radius: width / 2
        color: root.hot && !root.active ? Theme.pSurfaceHover : Theme.pSurface
        border.width: Theme.borderWidth
        border.color: Theme.line
        antialiasing: true

        Behavior on color { ColorAnimation { duration: 100 } }

        Style.StyleRect {
            anchors.fill: parent
            anchors.margins: 3
            radius: width / 2
            visible: root.active
            antialiasing: true
            gradient: Gradient {
                orientation: Gradient.Horizontal
                GradientStop { position: 0.0; color: Theme.accentCyan }
                GradientStop { position: 1.0; color: Theme.accentMint }
            }
        }

        MaterialIcon {
            anchors.centerIn: parent
            name: root.icon
            size: 24
            weight: 550
            color: root.active ? Theme.inkOnAccent : Theme.pInk
        }

        Style.StyleRect {
            visible: root.badge
            x: parent.width - 14
            y: -3
            width: 15
            height: 15
            radius: 7.5
            color: ScrapbookTheme.accentPink
            border.width: 3
            border.color: Theme.line
            antialiasing: true
        }
    }

    Style.StyleRect {
        anchors.horizontalCenter: parent.horizontalCenter
        y: root.height + 12
        width: tipText.implicitWidth + 22
        height: 26
        radius: 8
        color: root.active ? Theme.inkOnAccent : Theme.pInk
        opacity: root.hot && root.label !== "" ? 1 : 0
        visible: opacity > 0.01
        Behavior on opacity { NumberAnimation { duration: 120 } }

        Text {
            id: tipText
            anchors.centerIn: parent
            text: root.label
            color: Theme.colBg
            font.family: Theme.fontFamily
            font.styleName: Theme.fontStyleBold
            font.weight: Font.ExtraBold
            font.pixelSize: 12
        }
    }

    MouseArea {
        id: area
        anchors.fill: parent
        hoverEnabled: true
        cursorShape: Qt.PointingHandCursor
        onClicked: root.clicked()
    }
}

import QtQuick
import "../../../reusables"
import "../../../"

// Desktop Timer, Stopwatch and Pomodoro (upstream 32be84c). The faces share
// FocusTimer with the quick action, so a countdown started in one shows in the
// other. The desktop layer takes no keyboard, so the panels are pointer-driven.
Item {
    id: root
    anchors.fill: parent
    clip: true

    property real minWidth: 200
    property real minHeight: 120
    property real maxWidth: 800
    property real maxHeight: 700
    property real minAspect: 0.8
    property real maxAspect: 2.2
    property bool isRound: false

    // 0 timer, 1 stopwatch, 2 pomodoro
    property int fixedMode: 0

    readonly property real baseW: Scaler.s(360)
    readonly property real baseH: Scaler.s(280)

    Item {
        width: root.baseW
        height: root.baseH
        transformOrigin: Item.TopLeft
        scale: Math.min(parent.width / root.baseW, parent.height / root.baseH)
        x: (parent.width - width * scale) / 2
        y: (parent.height - height * scale) / 2

        Loader {
            anchors.fill: parent
            sourceComponent: root.fixedMode === 1 ? stopwatchPanel : (root.fixedMode === 2 ? pomodoroPanel : timerPanel)
        }
    }

    Component {
        id: timerPanel
        FocusTimerPanel {
            scaleFn: Scaler.s
            contentGap: Scaler.s(16)
            persistView: true
        }
    }

    Component {
        id: stopwatchPanel
        FocusStopwatchPanel {
            scaleFn: Scaler.s
            contentGap: Scaler.s(16)
        }
    }

    Component {
        id: pomodoroPanel
        FocusPomodoroPanel {
            scaleFn: Scaler.s
            contentGap: Scaler.s(16)
        }
    }
}

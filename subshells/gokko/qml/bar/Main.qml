import QtQuick
import gokko

Item {
    property var modelData

    width: 0
    height: 0
    Component.onCompleted: Runtime.barUsers++
    Component.onDestruction: Qt.callLater(function() {
        Runtime.barUsers--;
    })

    Loader {
        active: !!Runtime.bar

        sourceComponent: BarView {
            controller: Runtime.bar
        }

    }

}

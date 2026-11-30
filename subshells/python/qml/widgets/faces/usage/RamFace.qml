import QtQuick
import Quickshell
import "../../../reusables"
import "../../../"

UsageFaceBase {
    id: root

    readonly property real rawRam: isNaN(SysData.ramPercent) ? 0.0 : SysData.ramPercent / 100.0
    readonly property real ramUsedGb: isNaN(SysData.ramGb) ? 0.0 : SysData.ramGb
    property real ramFill: 0
    onRawRamChanged: ramFill = root.settle(ramFill, rawRam)
    Component.onCompleted: ramFill = rawRam
    Behavior on ramFill { enabled: root.visible; NumberAnimation { duration: 800; easing.type: Easing.OutQuint } }

    SystemUsageCard {
        anchors.fill: parent
        blurred: !root.ryokuBare
        bgOpacity: ThemeBackend.elementOpacity
        value: root.ramFill
        colorBase: root.ryokuBare ? "transparent" : ThemeBackend.surface0
        colorFill: Qt.lighter(ThemeBackend.mauve, 1.15)
        icon: String.fromCodePoint(0xF035C)
        title: I18n.t("quickactions.systemusage.ram")
        valueText: root.ramUsedGb.toFixed(1) + "G"
        isLive: root.visible
        compact: root.compactMode
        scaleFunc: Scaler.s
    }
}

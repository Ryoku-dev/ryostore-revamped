import QtQuick
import Quickshell
import "../../../reusables"
import "../../../"

UsageFaceGraphBase {
    id: root

    sampleValue: isNaN(SysData.ramGb) ? 0 : SysData.ramGb
    sampleLevel: isNaN(SysData.ramPercent) ? 0 : SysData.ramPercent / 100

    SystemUsageGraph {
        anchors.fill: parent
        blurred: !root.ryokuBare
        bgOpacity: ThemeBackend.elementOpacity
        colorBase: root.ryokuBare ? "transparent" : ThemeBackend.surface0
        history: root.levels
        statsSource: root.values
        formatValue: v => v.toFixed(1) + "G"
        lineColor: Qt.lighter(ThemeBackend.mauve, 1.15)
        valueText: root.lastValue.toFixed(1) + "G"
        title: I18n.t("quickactions.systemusage.ram")
        compact: root.compactMode
        scaleFunc: Scaler.s
    }
}

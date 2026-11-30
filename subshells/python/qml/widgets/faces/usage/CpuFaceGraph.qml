import QtQuick
import Quickshell
import "../../../reusables"
import "../../../"

UsageFaceGraphBase {
    id: root

    sampleValue: isNaN(SysData.cpu) ? 0 : SysData.cpu
    sampleLevel: root.sampleValue / 100

    SystemUsageGraph {
        anchors.fill: parent
        blurred: !root.ryokuBare
        bgOpacity: ThemeBackend.elementOpacity
        colorBase: root.ryokuBare ? "transparent" : ThemeBackend.surface0
        history: root.levels
        statsSource: root.values
        lineColor: Qt.lighter(ThemeBackend.mauve, 1.35)
        valueText: Math.round(root.lastValue) + "%"
        title: I18n.t("quickactions.systemusage.cpu")
        compact: root.compactMode
        scaleFunc: Scaler.s
    }
}

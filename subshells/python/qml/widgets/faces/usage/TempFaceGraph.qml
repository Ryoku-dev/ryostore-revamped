import QtQuick
import Quickshell
import "../../../reusables"
import "../../../"

UsageFaceGraphBase {
    id: root

    sampleValue: isNaN(SysData.temp) ? 0 : SysData.temp
    sampleLevel: Math.max(0, Math.min(1, root.sampleValue / 100))

    SystemUsageGraph {
        anchors.fill: parent
        blurred: !root.ryokuBare
        bgOpacity: ThemeBackend.elementOpacity
        colorBase: root.ryokuBare ? "transparent" : ThemeBackend.surface0
        history: root.levels
        statsSource: root.values
        formatValue: v => Math.round(v) + "°"
        lineColor: ThemeBackend.mauve
        valueText: Math.round(root.lastValue) + "°"
        title: I18n.t("quickactions.systemusage.temp")
        compact: root.compactMode
        scaleFunc: Scaler.s
    }
}

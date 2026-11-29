pragma Singleton
import QtQuick
import Quickshell
import shell.services as Host

Singleton {
    id: root
    readonly property int barCount: Host.AudioBars.bars
    readonly property var barLevels: Host.AudioBars.levels
    property int activeConsumers: 0

    function registerConsumer() { activeConsumers++; }
    function unregisterConsumer() { activeConsumers = Math.max(0, activeConsumers - 1); }
    onActiveConsumersChanged: Host.AudioBars.setActive(root, activeConsumers > 0)
    Component.onDestruction: Host.AudioBars.setActive(root, false)
}

pragma Singleton
import QtQuick
import Quickshell
import shell.services as Host

Singleton {
    id: root
    readonly property int cpu: Math.round(Host.Sysinfo.cpu * 100)
    readonly property int ramPercent: Math.round(Host.Sysinfo.mem * 100)
    readonly property real ramGb: Host.Sysinfo.memUsedGiB
    readonly property int temp: Math.round(Host.Sysinfo.tempC)
    readonly property real netRx: Host.StatsFeed.downBps
    readonly property real netTx: Host.StatsFeed.upBps
    readonly property real diskGb: Host.StatsFeed.diskUsedGiB
    readonly property real diskTotalGb: Host.StatsFeed.diskTotalGiB
    readonly property int diskPercent: diskTotalGb > 0 ? Math.round(diskGb / diskTotalGb * 100) : 0
    property int subscribers: 0
    property bool prewarming: false

    function subscribe() { subscribers++; }
    function unsubscribe() { subscribers = Math.max(0, subscribers - 1); }
    function prewarm() { prewarming = true; warmup.restart(); }
    function updateDemand() { Host.StatsFeed.setActive(root, subscribers > 0 || prewarming); }
    onSubscribersChanged: updateDemand()
    onPrewarmingChanged: updateDemand()
    Component.onDestruction: Host.StatsFeed.setActive(root, false)

    Timer {
        id: warmup
        interval: Host.StatsFeed.pollMs + 200
        onTriggered: root.prewarming = false
    }
}

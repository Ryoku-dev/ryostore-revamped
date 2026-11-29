pragma Singleton
import QtQuick
import Quickshell

Singleton {
    property int barUsers: 0
    property int launcherUsers: 0
    readonly property bool inUse: barUsers > 0 || launcherUsers > 0
}

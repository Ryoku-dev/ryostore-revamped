pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import Quickshell.Wayland
import "../../../shared" as S
Item {
    id: root
    property bool shown: false
    property string monitor: ""
    function show(mon) { monitor=mon || Quickshell.screens[0]?.name || ""; shown=true }
    function hide() { shown=false }
    function toggle(mon) { if(shown) hide(); else show(mon) }
    function stateDump() { return JSON.stringify({shown:shown,monitor:monitor}) }
    S.Preferences { id: settingsStore }
    S.Palette { id: scheme; appearance: settingsStore.value.appearance; accentChoice: settingsStore.value.accentChoice; translucent: settingsStore.value.translucent }
    Variants {
        model: Quickshell.screens
        PanelWindow {
            id: win
            required property var modelData
            screen: modelData
            visible: root.shown && root.monitor===modelData.name
            anchors { top: true; bottom: true; left: true; right: true }
            exclusionMode: ExclusionMode.Ignore
            color: "transparent"
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "glasspane-start"
            WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            MouseArea { anchors.fill: parent; onClicked: root.hide() }
            Loader {
                active: win.visible
                anchors.horizontalCenter: parent.horizontalCenter
                anchors.bottom: parent.bottom; anchors.bottomMargin: Math.max(40,settingsStore.value.taskbarHeight)+10
                width: Math.min(640,parent.width-20)
                height: Math.min(690,parent.height-80)
                sourceComponent: S.StartMenu { prefs: settingsStore; colors: scheme; output: root.monitor; onCloseRequested: root.hide() }
                onLoaded: item.focusSearch()
            }
        }
    }
}

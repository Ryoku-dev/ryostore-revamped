pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Ryoku.Ui.Singletons
import shell.services as R
import stage as Stage
import "../../../shared" as S

Item {
    id: root
    required property var modelData
    readonly property string output: modelData?.name || ""
    readonly property int barHeight: Math.max(40,Math.min(64,settingsStore.value.taskbarHeight))
    property string panel: ""
    property string targetApp: ""
    property real targetX: 0
    readonly property var taskApps: R.Dock.resolve(settingsStore.taskPins,R.Dock.clients)
    function open(name) { panel=panel===name ? "" : name }
    function close() { panel=""; targetApp="" }
    function launch(id) { const a=R.Dock.entryFor(id); if(a) settingsStore.launch(a) }
    function activate(id,x) {
        if(R.Dock.countFor(id)>1) { targetApp=id; targetX=x; open("windows") }
        else if(R.Dock.countFor(id)>0) R.Dock.activate(id)
        else launch(id)
    }
    IpcHandler {
        target: "glasspane-"+root.output
        function openPanel(name: string): void {
            if (["start","quick","calendar","workspaces","tray"].includes(name)) root.panel=name
        }
        function closePanel(): void { root.close() }
    }
    S.Preferences { id: settingsStore }
    S.Palette { id: scheme; appearance: settingsStore.value.appearance; accentChoice: settingsStore.value.accentChoice; translucent: settingsStore.value.translucent }
    PanelWindow {
        id: taskbar
        screen: root.modelData
        anchors { bottom: true; left: true; right: true }
        color: "transparent"
        implicitHeight: root.barHeight
        exclusiveZone: root.barHeight
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.namespace: "ryoku-bar"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        Rectangle {
            anchors.fill: parent
            color: scheme.bar
            Rectangle { width: parent.width; height: 1; color: scheme.border }
            SystemClock { id: clock; precision: SystemClock.Minutes }
            Row {
                id: right
                anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
                spacing: 3
                S.Tile { colors: scheme; glyph: "expand_less"; hint: "Hidden icons"; visible: settingsStore.value.showTray && R.Tray.items.length>0; selected: root.panel==="tray"; onClicked: root.open("tray") }
                S.Tile { colors: scheme; glyph: "notifications"; hint: "Notifications"; visible: R.Notifs.hasUnread; onClicked: root.open("calendar") }
                S.Tile {
                    colors: scheme
                    implicitWidth: R.Battery.present ? 84 : 66
                    hint: "Quick settings"; selected: root.panel==="quick"
                    contentItem: Row {
                        anchors.centerIn: parent; spacing: 6
                        S.Glyph { text: R.Network.kind==="wired" ? "lan" : R.Network.wifiRadio ? "wifi" : "wifi_off"; color: scheme.ink; font.pixelSize: 16 }
                        S.Glyph { text: R.Audio.sink?.audio?.muted ? "volume_off" : "volume_up"; color: scheme.ink; font.pixelSize: 17 }
                        S.Glyph { visible: R.Battery.present; text: R.Battery.charging ? "battery_charging_full" : "battery_full"; color: scheme.ink; font.pixelSize: 18 }
                    }
                    onClicked: root.open("quick")
                }
                S.Tile {
                    colors: scheme; implicitWidth: 82; implicitHeight: root.barHeight-8; hint: "Calendar and notifications"; selected: root.panel==="calendar"
                    contentItem: Column {
                        anchors.centerIn: parent; spacing: 1
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatTime(clock.date,"HH:mm"); color: scheme.ink; font.family: scheme.font; font.pixelSize: 11 }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDate(clock.date,"dd/MM/yyyy"); color: scheme.ink; font.family: scheme.font; font.pixelSize: 11 }
                    }
                    onClicked: root.open("calendar")
                }
            }
            Row {
                id: controls
                x: settingsStore.value.centered ? Math.max(5,Math.min((parent.width-width)/2,right.x-width-8)) : 6
                anchors.verticalCenter: parent.verticalCenter
                height: root.barHeight-8; spacing: 3
                S.Tile {
                    colors: scheme; implicitWidth: root.barHeight-5; implicitHeight: controls.height
                    hint: "Start"; selected: root.panel==="start"
                    contentItem: S.StartMark { anchors.centerIn: parent; width: 24; height: 24; color: scheme.accent }
                    onClicked: root.open("start")
                }
                S.Tile { colors: scheme; visible: settingsStore.value.showSearch; glyph: "search"; hint: "Search"; implicitWidth: 42; implicitHeight: controls.height; onClicked: root.open("start") }
                S.Tile { colors: scheme; visible: settingsStore.value.showWorkspaces; glyph: "space_dashboard"; hint: "Workspaces"; implicitWidth: 42; implicitHeight: controls.height; onClicked: root.open("workspaces") }
                Flickable {
                    id: apps
                    width: Math.max(0,Math.min(appRow.width,right.x-3*(root.barHeight+4)-24))
                    height: controls.height
                    contentWidth: appRow.width; contentHeight: height
                    clip: true; boundsBehavior: Flickable.StopAtBounds
                    Row {
                        id: appRow
                        height: apps.height; spacing: 3
                        Repeater {
                            model: root.taskApps
                            delegate: S.Tile {
                                id: app
                                required property string modelData
                                readonly property int count: R.Dock.countFor(modelData)
                                colors: scheme
                                implicitWidth: root.barHeight-5; implicitHeight: apps.height
                                selected: R.Dock.activeClass===modelData
                                hint: R.Dock.entryFor(modelData)?.name || modelData
                                contentItem: Item {
                                    S.Icon { anchors.centerIn: parent; appId: app.modelData; width: Math.round(root.barHeight*0.52); height: width; ink: scheme.muted }
                                }
                                Rectangle { anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter; anchors.bottomMargin: 2; width: app.selected ? 17 : app.count>1 ? 11 : 6; height: 3; radius: 2; color: app.selected ? scheme.accent : scheme.muted; visible: app.count>0 }
                                onClicked: root.activate(modelData,mapToItem(taskbar.contentItem,width/2,0).x)
                                TapHandler { acceptedButtons: Qt.RightButton; onTapped: { root.targetApp=app.modelData; root.targetX=app.mapToItem(taskbar.contentItem,app.width/2,0).x; root.open("context") } }
                            }
                        }
                    }
                }
            }
        }
        Component.onCompleted: { R.Shells.activeBarEdge="bottom"; Stage.GlobalStates.setBarInset(root.output,"glasspane","bottom",exclusiveZone) }
        onExclusiveZoneChanged: Stage.GlobalStates.setBarInset(root.output,"glasspane","bottom",exclusiveZone)
        Component.onDestruction: Stage.GlobalStates.setBarInset(root.output,"glasspane","",0)
    }
    PanelWindow {
        id: overlay
        screen: root.modelData
        visible: root.panel!==""
        anchors { top: true; bottom: true; left: true; right: true }
        exclusionMode: ExclusionMode.Ignore
        color: "transparent"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "glasspane-panel"
        WlrLayershell.keyboardFocus: visible ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
        Item {
            anchors.fill: parent; focus: overlay.visible
            Keys.onEscapePressed: root.close()
            MouseArea { anchors.fill: parent; onClicked: root.close() }
            Loader {
                id: content
                active: overlay.visible
                width: Math.min(parent.width-20,root.panel==="start" ? 640 : root.panel==="workspaces" ? 420 : root.panel==="context" || root.panel==="windows" ? 280 : 360)
                height: Math.min(parent.height-root.barHeight-24,item ? item.implicitHeight : 0)
                x: root.panel==="start" ? (settingsStore.value.centered ? (parent.width-width)/2 : 10) : root.panel==="workspaces" ? (parent.width-width)/2 : root.panel==="context" || root.panel==="windows" ? Math.max(10,Math.min(parent.width-width-10,root.targetX-width/2)) : parent.width-width-12
                y: parent.height-root.barHeight-height-10
                sourceComponent: ({start:startMenu,quick:quick,calendar:calendar,context:context,windows:windows,workspaces:workspaces,tray:tray})[root.panel] || null
                onLoaded: if(root.panel==="start") item.focusSearch()
                onSourceComponentChanged: if(active && settingsStore.value.animations && !R.Perf.reduceMotion) appear.restart()
                NumberAnimation { id: appear; target: content; property: "opacity"; from: 0.3; to: 1; duration: 130 }
            }
            Component { id: startMenu; S.StartMenu { prefs: settingsStore; colors: scheme; output: root.output; onCloseRequested: root.close() } }
            Component { id: quick; S.QuickPanel { colors: scheme; output: root.output; onCloseRequested: root.close() } }
            Component { id: calendar; S.CalendarPanel { colors: scheme } }
            Component {
                id: context
                Rectangle {
                    implicitHeight: actions.implicitHeight+12; color: scheme.panel; radius: 7; border.color: scheme.border
                    MouseArea { anchors.fill: parent }
                    Column {
                        id: actions; anchors.fill: parent; anchors.margins: 6
                        S.Tile { colors: scheme; width: parent.width; text: R.Dock.entryFor(root.targetApp)?.name || root.targetApp; glyph: "open_in_new"; onClicked: { root.launch(root.targetApp); root.close() } }
                        S.Tile { colors: scheme; width: parent.width; text: settingsStore.taskPins.includes(root.targetApp) ? "Unpin from taskbar" : "Pin to taskbar"; glyph: "push_pin"; onClicked: { settingsStore.togglePin(root.targetApp,true); root.close() } }
                        S.Tile { colors: scheme; width: parent.width; visible: settingsStore.taskPins.includes(root.targetApp); text: "Move left"; glyph: "arrow_back"; onClicked: settingsStore.movePin(root.targetApp,-1) }
                        S.Tile { colors: scheme; width: parent.width; visible: settingsStore.taskPins.includes(root.targetApp); text: "Move right"; glyph: "arrow_forward"; onClicked: settingsStore.movePin(root.targetApp,1) }
                        S.Tile { colors: scheme; width: parent.width; visible: R.Dock.countFor(root.targetApp)>0; text: "Close windows"; glyph: "close"; onClicked: { R.Dock.closeAll(root.targetApp); root.close() } }
                    }
                }
            }
            Component {
                id: windows
                Rectangle {
                    implicitHeight: Math.min(360,windowList.count*43+14); color: scheme.panel; radius: 7; border.color: scheme.border
                    MouseArea { anchors.fill: parent }
                    ListView {
                        id: windowList; anchors.fill: parent; anchors.margins: 7; clip: true
                        model: Wm.windows.filter(w=>R.Dock.sameApp(R.Dock.classOf(w),root.targetApp))
                        delegate: S.Tile { required property var modelData; colors: scheme; width: windowList.width; height: 43; text: String(modelData.title || root.targetApp).slice(0,31); glyph: "web_asset"; onClicked: { Wm.focusWindow(modelData.id); root.close() } }
                    }
                }
            }
            Component {
                id: workspaces
                Rectangle {
                    implicitHeight: Math.min(360,wsList.count*43+50); color: scheme.panel; radius: 8; border.color: scheme.border
                    MouseArea { anchors.fill: parent }
                    Text { x: 16; y: 12; text: "Desktops"; color: scheme.ink; font.pixelSize: 15; font.weight: Font.DemiBold }
                    ListView {
                        id: wsList; anchors.fill: parent; anchors.margins: 8; anchors.topMargin: 40; clip: true
                        model: Wm.workspaces.filter(w=>!w.special && w.output===root.output)
                        delegate: S.Tile { required property var modelData; colors: scheme; width: wsList.width; height: 43; text: "Desktop "+modelData.name; glyph: "desktop_windows"; selected: Wm.focusedWorkspace?.name===modelData.name; onClicked: { Wm.focusWorkspace(String(modelData.name)); root.close() } }
                    }
                }
            }
            Component {
                id: tray
                Rectangle {
                    implicitHeight: Math.max(56,Math.ceil(R.Tray.items.length/6)*46+16); color: scheme.panel; radius: 8; border.color: scheme.border
                    MouseArea { anchors.fill: parent }
                    Grid {
                        anchors.centerIn: parent; columns: 6; spacing: 5
                        Repeater {
                            model: R.Tray.items
                            delegate: S.Tile {
                                id: t; required property var modelData
                                colors: scheme; width: 42; height: 42; hint: modelData.title || modelData.id || "Tray item"
                                contentItem: S.Icon { anchors.centerIn: parent; width: 23; height: 23; path: t.modelData.iconPath ? "file://"+t.modelData.iconPath : R.Icons.path(t.modelData.iconName,true) }
                                onClicked: { R.Tray.activate(modelData.service,0,0); root.close() }
                                TapHandler { acceptedButtons: Qt.RightButton; onTapped: R.Tray.contextMenu(t.modelData.service,0,0) }
                            }
                        }
                    }
                }
            }
        }
    }
}

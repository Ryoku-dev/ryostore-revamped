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
    property string settingsTopic: ""
    property string targetApp: ""
    property real targetX: 0
    readonly property real trayX: right.x+trayButton.x+trayButton.width/2
    property string hoverApp: ""
    property real hoverX: 0
    property string previewApp: ""
    readonly property var localWorkspaces: Wm.workspaces.filter(w=>!w.special && w.output===root.output)
    readonly property var usedWorkspaces: localWorkspaces.filter(w=>w.occupied || w.active)
    readonly property var currentWorkspace: localWorkspaces.find(w=>w.active)
    readonly property var previewWindows: Wm.windows.filter(w=>previewApp && R.Dock.sameApp(R.Dock.classOf(w),previewApp)).slice(0,6)
    function startHover(id,x) {
        if (!settingsStore.value.hoverPreviews || panel || !R.Dock.countFor(id)) return
        hoverApp=id; hoverX=x; hidePreview.stop(); showPreview.restart()
    }
    function stopHover(id) {
        if (hoverApp===id) { hoverApp=""; showPreview.stop(); hidePreview.restart() }
    }
    Timer { id: showPreview; interval: 480; onTriggered: if(root.hoverApp && !root.panel) root.previewApp=root.hoverApp }
    Timer { id: hidePreview; interval: 360; onTriggered: if(!root.hoverApp && !previewHover.hovered) root.previewApp="" }
    onPanelChanged: { previewApp=""; hoverApp=""; showPreview.stop(); hidePreview.stop() }
    readonly property var taskApps: R.Dock.resolve(settingsStore.taskPins,R.Dock.clients)
    function open(name) { settingsTopic=""; panel=panel===name ? "" : name }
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
            if(name.startsWith("settings:")) { root.settingsTopic=name.slice(9); root.panel="settings" }
            else if (["start","search","settings","shortcuts","quick","calendar","workspaces","tray"].includes(name)) { root.settingsTopic=""; root.panel=name }
        }
        function closePanel(): void { root.close() }
        function stateDump(): string { return JSON.stringify({panel:root.panel,visible:overlay.visible,loaded:!!content.item,box:[content.x,content.y,content.width,content.height],workspaces:root.usedWorkspaces.length,appearance:settingsStore.value.appearance,taskApps:root.taskApps,preview:root.previewApp,query:content.item?.query || "",rows:content.item?.rows?.length || 0,settingsPage:content.item?.page ?? -1,distro:content.item?.distro || ""}) }
    }
    S.Preferences { id: settingsStore }
    S.Palette { id: scheme; appearance: settingsStore.value.appearance; accentChoice: settingsStore.value.accentChoice; translucent: settingsStore.value.translucent; frosted: settingsStore.value.frosted; tintStrength: settingsStore.value.tintStrength }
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
            color: "transparent"
            S.BarMaterial { anchors.fill: parent; colors: scheme }
            SystemClock { id: clock; precision: SystemClock.Minutes }
            Row {
                id: left
                anchors.left: parent.left; anchors.leftMargin: 10; anchors.verticalCenter: parent.verticalCenter
                spacing: 4
                S.Tile {
                    colors: scheme; compact: true; visible: settingsStore.value.showCounter
                    width: 116; height: root.barHeight-8; hint: "Active and occupied workspaces"
                    selected: root.panel==="workspaces"
                    contentItem: Item { Row {
                        anchors.centerIn: parent; spacing: 7
                        S.SystemIcon { name: "workspaces"; dark: scheme.dark; width: 16; height: 16; anchors.verticalCenter: parent.verticalCenter }
                        Text { text: "Desktop "+(root.currentWorkspace?.index || root.currentWorkspace?.name || "1")+" · "+Math.max(1,root.usedWorkspaces.length); font.family: scheme.font; font.pixelSize: 11; color: scheme.ink; anchors.verticalCenter: parent.verticalCenter }
                    } }
                    onClicked: root.open("workspaces")
                }
                S.Tile {
                    colors: scheme; compact: true; width: 36; height: root.barHeight-8; hint: "Glasspane Settings"
                    selected: root.panel==="settings"
                    contentItem: Item { S.SystemIcon { anchors.centerIn: parent; name: "settings"; dark: scheme.dark; width: 16; height: 16 } }
                    onClicked: root.open("settings")
                }
            }
            Row {
                id: right
                anchors.right: parent.right; anchors.rightMargin: 8; anchors.verticalCenter: parent.verticalCenter
                spacing: 2
                S.Tile {
                    id: trayButton
                    colors: scheme; compact: true; width: 28; height: root.barHeight-8
                    hint: "Show hidden icons"; visible: settingsStore.value.showTray && R.Tray.items.length>0; selected: root.panel==="tray"
                    contentItem: Item { S.SystemIcon { anchors.centerIn: parent; name: "chevron"; dark: scheme.dark; width: 16; height: 16; rotation: root.panel==="tray" ? 180 : 0 } }
                    onClicked: { root.targetX=root.trayX; root.open("tray") }
                }
                S.Tile {
                    colors: scheme; compact: true; width: 32; height: root.barHeight-8; visible: settingsStore.value.showKeyboard; hint: "Keyboard shortcuts"; selected: root.panel==="shortcuts"
                    contentItem: Item { S.SystemIcon { anchors.centerIn: parent; name: "keyboard"; dark: scheme.dark; width: 16; height: 16 } }
                    onClicked: root.open("shortcuts")
                }
                S.Tile {
                    id: connectionButton
                    colors: scheme; compact: true; width: R.Battery.present ? 78 : 56; height: root.barHeight-8; visible: settingsStore.value.showConnectivity
                    hint: "Quick settings"; selected: root.panel==="quick"
                    contentItem: Item { Row {
                        anchors.centerIn: parent; spacing: 6
                        S.SystemIcon { name: R.Network.kind==="ethernet" || R.Network.kind==="wired" ? "ethernet" : R.Network.kind==="wifi" ? "wifi-"+Math.ceil(Math.max(0,Math.min(1,R.Network.level))*3) : "offline"; dark: scheme.dark; width: 16; height: 16; anchors.verticalCenter: parent.verticalCenter }
                        S.SystemIcon { name: R.Audio.sink?.audio?.muted ? "muted" : "volume"; dark: scheme.dark; width: 16; height: 16; anchors.verticalCenter: parent.verticalCenter }
                        S.SystemIcon { visible: R.Battery.present; name: R.Battery.charging ? "charging" : "battery-"+Math.max(0,Math.min(4,Math.ceil(R.Battery.pct/25))); dark: scheme.dark; width: 16; height: 16 }
                    } }
                    onClicked: root.open("quick")
                }
                S.Tile {
                    colors: scheme; compact: true; width: 80; height: root.barHeight-8; visible: settingsStore.value.showClock; hint: "Calendar and notifications"; selected: root.panel==="calendar"
                    contentItem: Item { Column {
                        anchors.centerIn: parent; spacing: 1
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatTime(clock.date,"HH:mm"); color: scheme.ink; font.family: scheme.font; font.pixelSize: 11 }
                        Text { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDate(clock.date,"dd/MM/yyyy"); color: scheme.ink; font.family: scheme.font; font.pixelSize: 11 }
                    } }
                    onClicked: root.open("calendar")
                }
                S.Tile {
                    colors: scheme; compact: true; width: 24; height: root.barHeight-8; hint: "Notifications"; visible: R.Notifs.hasUnread
                    contentItem: Item { S.SystemIcon { anchors.centerIn: parent; name: "bell"; dark: scheme.dark; width: 16; height: 16 } }
                    onClicked: root.open("calendar")
                }
            }
            Row {
                id: controls
                x: settingsStore.value.centered ? Math.max(left.x+left.width+10,Math.min((parent.width-width)/2,right.x-width-8)) : left.x+left.width+10
                anchors.verticalCenter: parent.verticalCenter
                height: root.barHeight-8; spacing: 2
                S.Tile {
                    id: startButton
                    colors: scheme; implicitWidth: root.barHeight-4; implicitHeight: controls.height
                    hint: "Start"; selected: root.panel==="start"
                    contentItem: Item { S.StartMark { anchors.centerIn: parent; width: 24; height: 24; color: scheme.accent } }
                    onClicked: root.open("start")
                }
                S.Tile {
                    id: searchButton
                    colors: scheme; visible: settingsStore.value.showSearch; hint: "Search"; implicitWidth: 104; implicitHeight: controls.height
                    selected: root.panel==="search"
                    background: Rectangle { anchors.centerIn: parent; width: parent.width-6; height: 32; radius: 16; color: searchButton.hovered || searchButton.selected ? scheme.hover : Qt.alpha(scheme.field,0.65); border.color: scheme.border }
                    contentItem: Item {
                        Row {
                            anchors.centerIn: parent; spacing: 7
                            S.SystemIcon { name: "search"; dark: scheme.dark; width: 16; height: 16; anchors.verticalCenter: parent.verticalCenter }
                            Text { text: "Search"; font.pixelSize: 12; font.family: scheme.font; color: scheme.muted; anchors.verticalCenter: parent.verticalCenter }
                        }
                    }
                    onClicked: root.open("search")
                }
                S.Tile {
                    colors: scheme; visible: settingsStore.value.showWorkspaces; hint: "Task view"; implicitWidth: 46; implicitHeight: controls.height
                    contentItem: Item { S.SystemIcon { anchors.centerIn: parent; name: "workspaces"; dark: scheme.dark; width: 21; height: 21 } }
                    onClicked: root.open("workspaces")
                }
                Flickable {
                    id: apps
                    width: Math.max(0,Math.min(appRow.width,right.x-left.width-startButton.width-(searchButton.visible ? searchButton.width : 0)-(settingsStore.value.showWorkspaces ? 46 : 0)-32))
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
                                    S.Icon { anchors.centerIn: parent; appId: app.modelData; width: Math.min(root.barHeight-16,settingsStore.value.iconSize); height: width; ink: scheme.muted }
                                }
                                Rectangle { anchors.bottom: parent.bottom; anchors.horizontalCenter: parent.horizontalCenter; anchors.bottomMargin: 2; width: app.selected ? 16 : app.count>1 ? 10 : 6; height: 3; radius: 2; color: app.selected ? scheme.accent : scheme.muted; visible: app.count>0; Behavior on width { enabled: settingsStore.value.animations && !R.Perf.reduceMotion; NumberAnimation { duration: 130 } } }
                                onHoveredChanged: {
                                    if(hovered) root.startHover(modelData,controls.x+apps.x+appRow.x+x-apps.contentX+width/2)
                                    else root.stopHover(modelData)
                                }
                                onClicked: { root.previewApp=""; root.activate(modelData,controls.x+apps.x+appRow.x+x-apps.contentX+width/2) }
                                TapHandler { acceptedButtons: Qt.RightButton; onTapped: { root.targetApp=app.modelData; root.targetX=controls.x+apps.x+appRow.x+app.x-apps.contentX+app.width/2; root.open("context") } }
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
                width: Math.min(parent.width-20,root.panel==="start" ? 640 : root.panel==="search" ? 580 : root.panel==="settings" ? 1040 : root.panel==="shortcuts" ? 620 : root.panel==="workspaces" ? 350 : root.panel==="tray" ? (item ? item.implicitWidth : 196) : root.panel==="context" || root.panel==="windows" ? 280 : 360)
                height: Math.min(parent.height-root.barHeight-24,item ? item.implicitHeight : 0)
                x: root.panel==="settings" ? (parent.width-width)/2 : root.panel==="start" || root.panel==="search" ? Math.max(10,Math.min(parent.width-width-10,settingsStore.value.centered ? (parent.width-width)/2 : left.width+10)) : root.panel==="workspaces" ? 10 : root.panel==="tray" ? Math.max(10,Math.min(parent.width-width-10,root.trayX-width/2)) : root.panel==="context" || root.panel==="windows" ? Math.max(10,Math.min(parent.width-width-10,root.targetX-width/2)) : parent.width-width-12
                y: root.panel==="settings" ? Math.max(10,(parent.height-root.barHeight-height)/2) : parent.height-root.barHeight-height-8
                sourceComponent: ({start:startMenu,search:searchMenu,settings:settingsPanel,shortcuts:shortcutsPanel,quick:quick,calendar:calendar,context:context,windows:windows,workspaces:workspaces,tray:tray})[root.panel] || null
                onLoaded: if(root.panel==="start" || root.panel==="search") item.focusSearch()
                onStatusChanged: {
                    if(status===Loader.Ready && settingsStore.value.animations && !R.Perf.reduceMotion) appear.restart()
                    else opacity=1
                }
                NumberAnimation { id: appear; target: content; property: "opacity"; from: 0.8; to: 1; duration: 120; easing.type: Easing.OutCubic }
            }
            Component { id: startMenu; S.StartMenu { prefs: settingsStore; colors: scheme; output: root.output; onCloseRequested: root.close(); onSettingsRequested: root.panel="settings" } }
            Component { id: searchMenu; S.SearchPanel { prefs: settingsStore; colors: scheme; onCloseRequested: root.close(); onSettingsRequested: root.panel="settings"; onTopicRequested: id=> { root.settingsTopic=id; root.panel="settings" } } }
            Component { id: settingsPanel; S.SettingsPanel { prefs: settingsStore; colors: scheme; initialTopic: root.settingsTopic; onCloseRequested: root.close(); onShortcutsRequested: root.panel="shortcuts" } }
            Component { id: shortcutsPanel; S.ShortcutsPanel { colors: scheme; output: root.output; onCloseRequested: root.close() } }
            Component { id: quick; S.QuickPanel { colors: scheme; prefs: settingsStore; output: root.output; onCloseRequested: root.close(); onSettingsRequested: root.panel="settings" } }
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
                        model: root.localWorkspaces
                        delegate: S.Tile { required property var modelData; colors: scheme; width: wsList.width; height: 43; text: "Desktop "+modelData.name; glyph: "desktop_windows"; selected: modelData.active; onClicked: { Wm.focusWorkspace(String(modelData.id)); root.close() } }
                    }
                }
            }
            Component { id: tray; S.TrayPanel { colors: scheme; onCloseRequested: root.close() } }
        }
    }
    PanelWindow {
        id: previewWindow
        screen: root.modelData
        visible: root.previewApp!=="" && root.previewWindows.length>0 && root.panel===""
        color: "transparent"
        anchors { bottom: true; left: true }
        margins.bottom: root.barHeight+6
        margins.left: Math.max(5,Math.min((root.modelData?.width || 1920)-implicitWidth-5,root.hoverX-implicitWidth/2))
        implicitWidth: Math.min((root.modelData?.width || 1920)-10,root.previewWindows.length*184+12)
        implicitHeight: 150
        exclusionMode: ExclusionMode.Ignore
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.namespace: "glasspane-preview"
        WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
        Rectangle {
            anchors.fill: parent; radius: 7; color: scheme.panel; border.color: scheme.border
            HoverHandler { id: previewHover; onHoveredChanged: if(hovered) hidePreview.stop(); else if(!root.hoverApp) hidePreview.restart() }
            ListView {
                id: previews
                anchors.fill: parent; anchors.margins: 6; orientation: ListView.Horizontal; clip: true; spacing: 4
                model: previewWindow.visible ? root.previewWindows : []
                delegate: Button {
                    id: win
                    required property var modelData
                    width: 180; height: previews.height; hoverEnabled: true
                    background: Rectangle { radius: 4; color: win.hovered ? scheme.hover : scheme.field }
                    contentItem: Item {
                        S.Icon { x: 5; y: 3; width: 16; height: 16; appId: root.previewApp }
                        Text { x: 26; y: 4; width: parent.width-55; text: win.modelData.title || root.previewApp; color: scheme.ink; font.pixelSize: 11; elide: Text.ElideRight }
                        Rectangle {
                            anchors.left: parent.left; anchors.right: parent.right; anchors.bottom: parent.bottom; anchors.top: parent.top; anchors.topMargin: 25
                            color: scheme.panel; radius: 3; clip: true
                            S.Icon { anchors.centerIn: parent; width: 38; height: 38; appId: root.previewApp }
                            ScreencopyView { anchors.fill: parent; captureSource: win.modelData.toplevel || null; live: false; visible: captureSource!==null }
                        }
                        S.Tile { anchors.right: parent.right; anchors.top: parent.top; width: 23; height: 23; colors: scheme; compact: true; glyph: "close"; hint: "Close window"; onClicked: Wm.closeWindow(win.modelData.id) }
                    }
                    onClicked: { Wm.focusWindow(modelData.id); root.previewApp=""; root.hoverApp="" }
                }
            }
        }
    }
}

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell
import shell.services as R

Rectangle {
    id: root
    required property var colors
    required property var prefs
    signal closeRequested()
    signal shortcutsRequested()
    property int page: 0
    readonly property var pages: [{name:"Personalisation",icon:"palette"},{name:"Taskbar",icon:"dock_to_bottom"},{name:"Start menu",icon:"apps"},{name:"Help",icon:"help_outline"}]
    implicitWidth: 900; implicitHeight: 610
    color: colors.panel; radius: 9; border.color: colors.border; clip: true
    MouseArea { anchors.fill: parent }
    component Heading: Text {
        color: root.colors.ink
        font.family: root.colors.font
        font.pixelSize: 14
        font.weight: Font.DemiBold
        Layout.fillWidth: true
    }
    component SettingRow: Rectangle {
        id: card
        property string title: ""
        property string description: ""
        property string glyph: "settings"
        default property alias controls: controlSlot.data
        Layout.fillWidth: true
        implicitHeight: 70
        radius: 6; color: root.colors.field; border.color: root.colors.border
        RowLayout {
            anchors.fill: parent; anchors.margins: 14; spacing: 12
            Glyph { text: card.glyph; font.pixelSize: 23; color: root.colors.ink }
            ColumnLayout {
                Layout.fillWidth: true; spacing: 3
                Text { Layout.fillWidth: true; text: card.title; font.pixelSize: 13; color: root.colors.ink; elide: Text.ElideRight }
                Text { Layout.fillWidth: true; text: card.description; font.pixelSize: 11; color: root.colors.muted; elide: Text.ElideRight; visible: !!text }
            }
            RowLayout { id: controlSlot; spacing: 5 }
        }
    }
    component ToggleRow: SettingRow {
        id: toggle
        required property string setting
        Switch {
            id: sw
            checked: !!root.prefs.value[toggle.setting]
            onToggled: root.prefs.set(toggle.setting,checked)
            indicator: Rectangle {
                implicitWidth: 39; implicitHeight: 20
                x: sw.leftPadding; y: (sw.height-height)/2
                radius: 10; color: sw.checked ? root.colors.accent : root.colors.panel
                border.color: sw.checked ? root.colors.accent : root.colors.muted
                Rectangle { x: sw.checked ? parent.width-width-3 : 3; anchors.verticalCenter: parent.verticalCenter; width: 13; height: 13; radius: 7; color: sw.checked ? root.colors.accentText : root.colors.muted }
            }
        }
    }
    component Choice: Tile {
        colors: root.colors
        implicitHeight: 32
    }
    ColumnLayout {
        anchors.fill: parent; spacing: 0
        RowLayout {
            Layout.fillWidth: true; Layout.preferredHeight: 44; Layout.leftMargin: 16; Layout.rightMargin: 8
            Glyph { text: "settings"; font.pixelSize: 17; color: root.colors.muted }
            Text { Layout.fillWidth: true; text: "Glasspane Settings"; color: root.colors.ink; font.pixelSize: 12 }
            Tile { colors: root.colors; glyph: "close"; hint: "Close settings"; onClicked: root.closeRequested() }
        }
        RowLayout {
            Layout.fillWidth: true; Layout.fillHeight: true; spacing: 0
            Rectangle {
                Layout.preferredWidth: Math.min(224,root.width*0.27); Layout.fillHeight: true; color: root.colors.panel
                ColumnLayout {
                    anchors.fill: parent; anchors.margins: 12; spacing: 7
                    RowLayout {
                        Layout.fillWidth: true; Layout.bottomMargin: 20
                        Rectangle { width: 42; height: 42; radius: 21; color: root.colors.hover; Glyph { anchors.centerIn: parent; text: "person"; font.pixelSize: 26; color: root.colors.muted } }
                        ColumnLayout {
                            Layout.fillWidth: true
                            Text { Layout.fillWidth: true; text: R.Session.user; color: root.colors.ink; font.pixelSize: 15; font.weight: Font.DemiBold; elide: Text.ElideRight }
                            Text { text: "Local account"; color: root.colors.muted; font.pixelSize: 11 }
                        }
                    }
                    Repeater {
                        model: root.pages
                        delegate: Button {
                            id: nav
                            required property var modelData
                            required property int index
                            Layout.fillWidth: true; Layout.preferredHeight: 42; hoverEnabled: true
                            background: Rectangle {
                                radius: 5; color: root.page===nav.index || nav.hovered ? root.colors.hover : "transparent"
                                Rectangle { anchors.left: parent.left; anchors.verticalCenter: parent.verticalCenter; height: 19; width: 3; radius: 2; color: root.colors.accent; visible: root.page===nav.index }
                            }
                            contentItem: Row {
                                spacing: 10
                                Glyph { text: nav.modelData.icon; color: root.colors.ink; font.pixelSize: 19; anchors.verticalCenter: parent.verticalCenter }
                                Text { text: nav.modelData.name; color: root.colors.ink; font.pixelSize: 12; anchors.verticalCenter: parent.verticalCenter }
                            }
                            onClicked: { root.page=index; scroll.contentY=0 }
                        }
                    }
                    Item { Layout.fillHeight: true }
                    Text { text: "Glasspane · Ryoku"; color: root.colors.muted; font.pixelSize: 11 }
                }
            }
            Flickable {
                id: scroll
                Layout.fillWidth: true; Layout.fillHeight: true
                contentWidth: width; contentHeight: body.implicitHeight+40; clip: true
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                ColumnLayout {
                    id: body
                    x: 18; y: 12; width: scroll.width-38; spacing: 9
                    Text { Layout.fillWidth: true; text: root.pages[root.page].name; font.pixelSize: 29; font.weight: Font.DemiBold; color: root.colors.ink; Layout.bottomMargin: 12 }
                    Loader {
                        Layout.fillWidth: true
                        sourceComponent: [appearance,taskbar,start,help][root.page]
                    }
                }
            }
        }
    }
    Component {
        id: appearance
        ColumnLayout {
            spacing: 9
            Heading { text: "Choose your mode" }
            RowLayout {
                Layout.fillWidth: true; spacing: 12
                Repeater {
                    model: [{id:"light",name:"Light",bg:"#f2f5fa",ink:"#202020"},{id:"dark",name:"Dark",bg:"#242424",ink:"#f5f5f5"},{id:"system",name:"System",bg:"#7796b7",ink:"#ffffff"}]
                    delegate: Button {
                        id: preview
                        required property var modelData
                        Layout.fillWidth: true; Layout.preferredWidth: 1; Layout.minimumWidth: 0; Layout.preferredHeight: 112; hoverEnabled: true
                        background: Rectangle { color: root.colors.field; radius: 6; border.color: root.prefs.value.appearance===preview.modelData.id ? root.colors.accent : root.colors.border; border.width: root.prefs.value.appearance===preview.modelData.id ? 2 : 1 }
                        contentItem: Column {
                            spacing: 8
                            Rectangle {
                                width: parent.width; height: 72; radius: 4; color: preview.modelData.bg
                                Rectangle { x: 8; y: 8; width: parent.width*0.62; height: 45; radius: 3; color: Qt.alpha(preview.modelData.ink,0.14); Rectangle { x: 6; y: 7; width: parent.width*0.6; height: 4; radius: 2; color: Qt.alpha(preview.modelData.ink,0.5) } }
                                Rectangle { anchors.bottom: parent.bottom; width: parent.width; height: 13; color: Qt.alpha(preview.modelData.ink,0.18); Row { anchors.centerIn: parent; spacing: 3; Repeater { model: 4; delegate: Rectangle { width: 5; height: 5; radius: 1; color: "#398bd1" } } } }
                            }
                            Text { anchors.horizontalCenter: parent.horizontalCenter; text: preview.modelData.name; font.pixelSize: 12; color: root.colors.ink }
                        }
                        onClicked: root.prefs.set("appearance",modelData.id)
                    }
                }
            }
            ToggleRow { title: "Transparency effects"; description: "Let the desktop show through the taskbar"; glyph: "opacity"; setting: "translucent" }
            SettingRow {
                title: "Accent colour"; description: "Choose Glasspane blue or follow Ryoku"; glyph: "palette"
                Choice { text: "Blue"; selected: root.prefs.value.accentChoice==="blue"; onClicked: root.prefs.set("accentChoice","blue") }
                Choice { text: "System"; selected: root.prefs.value.accentChoice==="system"; onClicked: root.prefs.set("accentChoice","system") }
            }
            ToggleRow { title: "Animation effects"; description: "Animate panel opening and window indicators"; glyph: "animation"; setting: "animations" }
        }
    }
    Component {
        id: taskbar
        ColumnLayout {
            spacing: 9
            SettingRow {
                title: "Taskbar alignment"; glyph: "align_horizontal_center"
                Choice { text: "Left"; selected: !root.prefs.value.centered; onClicked: root.prefs.set("centered",false) }
                Choice { text: "Centre"; selected: root.prefs.value.centered; onClicked: root.prefs.set("centered",true) }
            }
            SettingRow {
                title: "Taskbar size"; glyph: "height"
                Slider { Layout.preferredWidth: 100; from: 40; to: 64; stepSize: 2; value: root.prefs.value.taskbarHeight; onMoved: root.prefs.set("taskbarHeight",Math.round(value)) }
                Text { text: root.prefs.value.taskbarHeight+" px"; color: root.colors.muted; font.pixelSize: 11 }
            }
            SettingRow {
                title: "Application icon size"; glyph: "photo_size_select_small"
                Slider { Layout.preferredWidth: 100; from: 20; to: 32; stepSize: 2; value: root.prefs.value.iconSize; onMoved: root.prefs.set("iconSize",Math.round(value)) }
                Text { text: root.prefs.value.iconSize+" px"; color: root.colors.muted; font.pixelSize: 11 }
            }
            ToggleRow { title: "Workspace counter"; description: "See occupied and active desktops"; glyph: "desktop_windows"; setting: "showCounter" }
            ToggleRow { title: "Search"; glyph: "search"; setting: "showSearch" }
            ToggleRow { title: "Task view"; glyph: "space_dashboard"; setting: "showWorkspaces" }
            ToggleRow { title: "Hidden tray icons"; glyph: "expand_less"; setting: "showTray" }
            ToggleRow { title: "Window hover previews"; glyph: "web_asset"; setting: "hoverPreviews" }
        }
    }
    Component {
        id: start
        ColumnLayout {
            spacing: 9
            ToggleRow { title: "Recommended apps"; description: "Show recently opened applications"; glyph: "history"; setting: "showRecommended" }
            Heading { text: "Pinned applications" }
            Repeater {
                model: root.prefs.apps
                delegate: SettingRow {
                    id: pin
                    required property var modelData
                    title: modelData.name; description: "Application"; glyph: ""
                    implicitHeight: 56
                    Icon { appId: pin.modelData.id; Layout.preferredWidth: 25; Layout.preferredHeight: 25 }
                    Choice { text: "Start"; selected: root.prefs.startPins.includes(R.Dock.canonicalId(pin.modelData.id)); onClicked: root.prefs.togglePin(pin.modelData.id,false) }
                    Choice { text: "Taskbar"; selected: root.prefs.taskPins.includes(R.Dock.canonicalId(pin.modelData.id)); onClicked: root.prefs.togglePin(pin.modelData.id,true) }
                }
            }
        }
    }
    Component {
        id: help
        ColumnLayout {
            spacing: 9
            SettingRow { title: "Keyboard shortcuts"; description: "Learn the shortcuts actually configured on this system"; glyph: "keyboard"; Choice { text: "Open"; onClicked: root.shortcutsRequested() } }
            Heading { text: "Getting around" }
            Text { Layout.fillWidth: true; text: "Ryoku still uses a tiling window manager. New windows are arranged automatically. Use the workspace counter to switch desktops, and click an application on the taskbar to focus it. Right-click a taskbar icon to pin, rearrange or close its windows."; wrapMode: Text.WordWrap; color: root.colors.ink; font.pixelSize: 13 }
            SettingRow { title: "Ryoku Settings"; description: "Configure the rest of your Linux desktop"; glyph: "settings"; Choice { text: "Open"; onClicked: { root.closeRequested(); Quickshell.execDetached(["ryoku-shell","hub","open"]) } } }
            Heading { text: "About Glasspane" }
            Text { Layout.fillWidth: true; text: "Designed and maintained by aethctl. A familiar interface for Ryoku, not a replacement for your window manager."; wrapMode: Text.WordWrap; color: root.colors.muted; font.pixelSize: 12 }
        }
    }
}

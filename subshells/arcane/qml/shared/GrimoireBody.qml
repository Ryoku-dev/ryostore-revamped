pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import Quickshell

Rectangle {
    id: root
    required property var colors
    property bool preview: false
    property string query: ""
    property string chapter: "All"
    property var pinned: []
    property var recent: []
    signal closeRequested()
    signal pinRequested(string id)
    signal launchRequested(var app)
    readonly property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay)
    readonly property var chapters: ["All","Pinned","Recent","Internet","Development","Games","Multimedia","Graphics","Office","System"]
    readonly property var entries: {
        const q = query.trim().toLowerCase()
        let rows = apps.filter(a => {
            const id = String(a.id)
            const cats = Array.from(a.categories || [])
            const match = !q || (String(a.name)+" "+String(a.genericName || "")+" "+id).toLowerCase().includes(q)
            return match && (chapter === "All" || (chapter === "Pinned" ? pinned.includes(id) :
                chapter === "Recent" ? recent.includes(id) : cats.includes(chapter) || (chapter === "Games" && cats.includes("Game")) || (chapter === "Multimedia" && cats.includes("AudioVideo"))))
        })
        return rows.sort((a,b) => chapter === "Recent" ? recent.indexOf(String(a.id))-recent.indexOf(String(b.id)) : String(a.name).localeCompare(String(b.name)))
    }
    function focusSearch() { search.forceActiveFocus() }
    function launch(app) { if (app && !preview) launchRequested(app) }
    onEntriesChanged: if (list) list.currentIndex = entries.length ? 0 : -1
    color: colors.paper
    border.color: colors.rule
    border.width: 1
    Rectangle { anchors.fill: parent; anchors.margins: 5; color: "transparent"; border.color: root.colors.rule; opacity: 0.6 }
    MouseArea { anchors.fill: parent }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 10
        RowLayout {
            Layout.fillWidth: true
            ColumnLayout {
                spacing: 2
                Text { text: "A R C A N E   ·   I"; color: root.colors.red; font.family: root.colors.serif; font.pixelSize: 10; font.bold: true }
                Text { text: "The Grimoire"; color: root.colors.ink; font.family: root.colors.serif; font.pixelSize: 27 }
            }
            Item { Layout.fillWidth: true }
            Button {
                text: "×"
                onClicked: root.closeRequested()
                contentItem: Text { text: "×"; color: root.colors.ink; font.pixelSize: 20; horizontalAlignment: Text.AlignHCenter }
                background: Rectangle { color: "transparent"; border.color: root.colors.rule }
            }
        }
        TextField {
            id: search
            Layout.fillWidth: true
            implicitHeight: 43
            text: root.query
            placeholderText: "Seek an application…"
            placeholderTextColor: root.colors.muted
            color: root.colors.ink
            font.family: root.colors.serif
            font.pixelSize: 15
            selectByMouse: true
            background: Rectangle { color: root.colors.pale; border.color: root.colors.rule }
            onTextEdited: root.query = text
            Keys.onDownPressed: if (list.count) list.currentIndex = Math.min(list.count-1,list.currentIndex+1)
            Keys.onUpPressed: if (list.count) list.currentIndex = Math.max(0,list.currentIndex-1)
            Keys.onReturnPressed: root.launch(root.entries[list.currentIndex])
            Keys.onEscapePressed: root.closeRequested()
        }
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            ListView {
                id: chapters
                Layout.preferredWidth: Math.min(130,root.width*0.25)
                Layout.fillHeight: true
                clip: true
                model: root.chapters
                spacing: 3
                delegate: Rectangle {
                    required property string modelData
                    width: chapters.width
                    height: 31
                    color: root.chapter === modelData ? root.colors.red : "transparent"
                    Text {
                        anchors.fill: parent; anchors.leftMargin: 7
                        verticalAlignment: Text.AlignVCenter
                        text: modelData
                        font.family: root.colors.serif
                        color: root.chapter === modelData ? root.colors.onAccent : root.colors.ink
                        elide: Text.ElideRight
                        font.pixelSize: 12
                    }
                    TapHandler { onTapped: { root.chapter = modelData; root.focusSearch() } }
                }
            }
            Rectangle { Layout.fillHeight: true; width: 1; color: root.colors.rule }
            ListView {
                id: list
                Layout.fillWidth: true
                Layout.fillHeight: true
                model: root.entries
                clip: true
                spacing: 2
                onCurrentIndexChanged: if (currentIndex >= 0) positionViewAtIndex(currentIndex,ListView.Contain)
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                delegate: Rectangle {
                    id: row
                    required property var modelData
                    required property int index
                    width: list.width-10
                    height: 43
                    color: list.currentIndex === index ? root.colors.shadow : "transparent"
                    border.color: list.currentIndex === index ? root.colors.rule : "transparent"
                    RowLayout {
                        anchors.fill: parent; anchors.margins: 6
                        Image {
                            Layout.preferredWidth: 26; Layout.preferredHeight: 26
                            source: Quickshell.iconPath(row.modelData.icon || "application-x-executable", true)
                            fillMode: Image.PreserveAspectFit
                        }
                        Text {
                            Layout.fillWidth: true
                            text: row.modelData.name
                            font.family: root.colors.serif
                            font.pixelSize: 13
                            elide: Text.ElideRight
                            color: root.colors.ink
                        }
                        Button {
                            text: root.pinned.includes(String(row.modelData.id)) ? "★" : "☆"
                            enabled: !root.preview
                            implicitWidth: 30; implicitHeight: 28
                            contentItem: Text { text: parent.text; color: root.colors.red; horizontalAlignment: Text.AlignHCenter; verticalAlignment: Text.AlignVCenter; font.pixelSize: 16 }
                            background: Rectangle { color: "transparent" }
                            onClicked: root.pinRequested(String(row.modelData.id))
                        }
                    }
                    TapHandler { onTapped: { list.currentIndex = row.index; root.launch(row.modelData) } }
                }
                Text {
                    anchors.centerIn: parent
                    visible: list.count === 0
                    text: "No entries in this chapter."
                    color: root.colors.muted
                    font.family: root.colors.serif
                }
            }
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: root.colors.rule }
        Text { Layout.fillWidth: true; text: root.entries.length + " entries   ·   ↑ ↓ select   ·   Enter opens"; color: root.colors.muted; font.family: root.colors.serif; font.pixelSize: 11 }
    }
}

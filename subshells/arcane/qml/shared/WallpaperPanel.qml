pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io

Paper {
    id: root
    required property string output
    property bool preview: false
    property string selectedPath: ""
    property url selectedUrl: ""
    property string directory: ""
    property string statusText: ""
    signal closeRequested()
    readonly property int wallpaperCount: library.count
    readonly property int visibleThumbnails: grid.contentItem.children.length
    function resolveDir(value) {
        value = typeof value === "string" ? value : ""
        const home = Quickshell.env("HOME")
        return value.startsWith("~/") ? home + value.slice(1) : value.startsWith("/") ? value : home + "/Pictures/Wallpapers"
    }
    Component.onCompleted: { if (preview) directory = resolveDir(""); else locate.running = true }
    Process {
        id: locate
        command: ["ryogami","settings","get","paths.wallpaper"]
        stdout: StdioCollector {}
        onExited: code => {
            try { root.directory = root.resolveDir(code === 0 ? JSON.parse(stdout.text) : "") }
            catch (_) { root.directory = root.resolveDir("") }
        }
    }
    Process {
        id: apply
        command: ["ryogami","wallpaper","set"].concat(root.output ? ["--screen",root.output] : []).concat([root.selectedPath])
        stderr: StdioCollector {}
        onExited: code => root.statusText = code === 0 ? "Wallpaper applied" : "Ryogami could not apply wallpaper"
    }
    FolderListModel {
        id: library
        folder: root.directory ? "file://" + root.directory : ""
        nameFilters: ["*.png","*.jpg","*.jpeg","*.webp","*.avif"]
        showDirs: false
        showDotAndDotDot: false
        sortField: FolderListModel.Name
    }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 20
        spacing: 12
        RowLayout {
            Layout.fillWidth: true
            Text { Layout.fillWidth: true; text: "Arcane Wallpapers"; font.family: root.colors.serif; font.pixelSize: 23; color: root.colors.ink }
            InkButton { colors: root.colors; ornamental: true; text: "×"; onClicked: root.closeRequested() }
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: root.colors.rule }
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 14
            Rectangle {
                Layout.preferredWidth: Math.min(260,root.width*0.39)
                Layout.fillHeight: true
                color: root.colors.shadow
                border.color: root.colors.rule
                Image { anchors.fill: parent; anchors.margins: 5; source: root.selectedUrl; fillMode: Image.PreserveAspectFit; asynchronous: true; sourceSize.width: 600 }
                Text { anchors.centerIn: parent; visible: !root.selectedPath; text: library.count ? "Choose a wallpaper" : "No wallpapers found"; color: root.colors.ink; font.family: root.colors.serif }
            }
            GridView {
                id: grid
                Layout.fillWidth: true
                Layout.fillHeight: true
                clip: true
                model: library
                cellWidth: Math.max(70,width/3)
                cellHeight: 94
                delegate: Item {
                    required property url fileUrl
                    required property string filePath
                    width: grid.cellWidth; height: grid.cellHeight
                    Rectangle {
                        anchors.fill: parent; anchors.margins: 4
                        color: root.colors.shadow
                        border.color: root.selectedPath === filePath ? root.colors.red : root.colors.rule
                        border.width: root.selectedPath === filePath ? 2 : 1
                        Image { anchors.fill: parent; anchors.margins: 3; source: fileUrl; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize.width: 160; sourceSize.height: 100 }
                        TapHandler { onTapped: { root.selectedPath = filePath; root.selectedUrl = fileUrl; root.statusText = "" } }
                    }
                }
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
            }
        }
        Text { visible: root.statusText !== ""; text: root.statusText; color: root.colors.ink; font.family: root.colors.serif }
        RowLayout {
            Layout.fillWidth: true
            InkButton { colors: root.colors; ornamental: true; text: "Open Ryogami"; enabled: !root.preview; onClicked: { Quickshell.execDetached(["ryogami","wallpaper","ui","builtin"]); root.closeRequested() } }
            Item { Layout.fillWidth: true }
            InkButton { colors: root.colors; ornamental: true; marked: true; text: "Apply"; enabled: !root.preview && !!root.selectedPath && !apply.running; onClicked: apply.running = true }
        }
    }
}

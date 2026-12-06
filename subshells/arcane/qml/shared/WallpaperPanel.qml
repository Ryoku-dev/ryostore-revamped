pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import QtQuick.Shapes
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io

Item {
    id: root
    required property var colors
    required property string output
    property bool preview: false
    property string selectedPath: ""
    property url selectedUrl: ""
    property string selectedName: ""
    property string directory: resolveDir("")
    property string statusText: ""
    readonly property var monitor: Quickshell.screens.find(s => s.name === output)
    readonly property real aspect: monitor && monitor.height > 0 ? monitor.width/monitor.height : 16/9
    readonly property int wallpaperCount: library.count
    readonly property int visibleThumbnails: grid.contentItem.children.length
    readonly property real galleryWidth: grid.width
    readonly property real previewAspect: previewFrame.width/Math.max(1,previewFrame.height)
    signal closeRequested()

    function resolveDir(value) {
        value = typeof value === "string" ? value : ""
        const home=Quickshell.env("HOME")
        return value.startsWith("~/") ? home+value.slice(1) : value.startsWith("/") ? value : home+"/Pictures/Wallpapers"
    }
    function select(index) {
        if (index<0 || index>=library.count) return
        selectedPath=library.get(index,"filePath")
        selectedUrl=library.get(index,"fileUrl")
        selectedName=library.get(index,"fileName")
        grid.currentIndex=index
        statusText=""
    }
    Component.onCompleted: if (preview) directory=resolveDir(""); else locate.running=true

    Process {
        id: locate
        command: ["ryogami","settings","get","paths.wallpaper"]
        stdout: StdioCollector {}
        onExited: code => {
            try { root.selectedPath=""; root.selectedUrl=""; root.selectedName=""; root.directory=root.resolveDir(code===0 ? JSON.parse(stdout.text) : ""); if(library.status===FolderListModel.Ready && library.count>0) root.select(0) }
            catch (_) { root.directory=root.resolveDir("") }
        }
    }
    Process {
        id: apply
        command: ["ryogami","wallpaper","set"].concat(root.output ? ["--screen",root.output] : []).concat([root.selectedPath])
        stdout: StdioCollector {}
        stderr: StdioCollector {}
        onExited: code => root.statusText=code===0 ? "Wallpaper applied" : "Ryogami could not apply wallpaper"
    }
    FolderListModel {
        id: library
        folder: root.directory ? "file://"+root.directory : ""
        nameFilters: ["*.png","*.jpg","*.jpeg","*.webp","*.avif"]
        showDirs: false
        showDotAndDotDot: false
        sortField: FolderListModel.Name
        onStatusChanged: if (status===FolderListModel.Ready && count>0 && !root.selectedPath) root.select(0)
        onCountChanged: if (status===FolderListModel.Ready && count>0 && !root.selectedPath) root.select(0)
    }
    Shape {
        anchors.fill: parent
        ShapePath {
            strokeWidth: 1.5
            strokeColor: root.colors.rule
            fillColor: root.colors.paper
            startX: 16; startY: 1
            PathLine { x: root.width-16; y: 1 }
            PathLine { x: root.width-1; y: 16 }
            PathLine { x: root.width-1; y: root.height-16 }
            PathLine { x: root.width-16; y: root.height-1 }
            PathLine { x: 16; y: root.height-1 }
            PathLine { x: 1; y: root.height-16 }
            PathLine { x: 1; y: 16 }
            PathLine { x: 16; y: 1 }
        }
    }
    MouseArea { anchors.fill: parent }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 24
        spacing: 14
        RowLayout {
            Layout.fillWidth: true
            Text {
                Layout.fillWidth: true
                text: "Arcane Wallpapers"
                font.family: root.colors.serif
                font.pixelSize: 27
                color: root.colors.ink
            }
            Text {
                text: root.output+"   ·   "+library.count+" images"
                color: root.colors.muted
                font.family: root.colors.serif
                font.pixelSize: 13
            }
            InkButton { colors: root.colors; ornamental: true; text: "×"; Accessible.name: "Close wallpapers"; onClicked: root.closeRequested() }
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: root.colors.rule }
        RowLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 22
            ColumnLayout {
                Layout.fillWidth: false
                Layout.preferredWidth: Math.max(0,(root.width-100)*0.59)
                Layout.maximumWidth: Math.max(0,(root.width-100)*0.59)
                Layout.minimumWidth: 0
                Layout.fillHeight: true
                spacing: 10
                Item {
                    id: previewArea
                    Layout.fillWidth: true
                    Layout.fillHeight: true
                    Layout.minimumHeight: 0
                    Rectangle {
                        id: previewFrame
                        anchors.centerIn: parent
                        width: Math.min(parent.width,parent.height*root.aspect)
                        height: width/root.aspect
                        color: root.colors.shadow
                        border.color: root.colors.rule
                        border.width: 1
                        Image {
                            anchors.fill: parent
                            anchors.margins: 4
                            source: root.selectedUrl
                            fillMode: Image.PreserveAspectFit
                            asynchronous: true
                            sourceSize.width: 1280
                        }
                        Text {
                            anchors.centerIn: parent
                            visible: !root.selectedPath
                            text: library.count ? "Choose a wallpaper" : "No wallpapers found"
                            color: root.colors.ink
                            font.family: root.colors.serif
                        }
                    }
                }
                Text {
                    Layout.fillWidth: true
                    text: root.selectedName
                    elide: Text.ElideMiddle
                    color: root.colors.ink
                    font.family: root.colors.serif
                    font.pixelSize: 14
                }
                Text {
                    Layout.fillWidth: true
                    text: root.monitor ? root.monitor.width+" × "+root.monitor.height+"  ·  "+root.output : root.output
                    color: root.colors.muted
                    font.family: root.colors.serif
                    font.pixelSize: 12
                }
            }
            Rectangle { Layout.fillHeight: true; width: 1; color: root.colors.rule; opacity: 0.55 }
            GridView {
                id: grid
                Layout.preferredWidth: Math.max(0,(root.width-100)*0.41)
                Layout.fillWidth: true
                Layout.fillHeight: true
                Layout.minimumWidth: 0
                clip: true
                model: library
                cellWidth: Math.max(1,(width-10)/2)
                cellHeight: Math.max(60,cellWidth*9/16+25)
                currentIndex: -1
                boundsBehavior: Flickable.StopAtBounds
                ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
                delegate: Item {
                    required property int index
                    required property url fileUrl
                    required property string filePath
                    required property string fileName
                    width: grid.cellWidth
                    height: grid.cellHeight
                    Rectangle {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.top: parent.top
                        anchors.margins: 4
                        height: width*9/16
                        color: root.colors.shadow
                        border.color: root.selectedPath===filePath ? root.colors.red : root.colors.rule
                        border.width: root.selectedPath===filePath ? 2 : 1
                        Image {
                            anchors.fill: parent
                            anchors.margins: 3
                            source: fileUrl
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            sourceSize.width: 360
                            sourceSize.height: 203
                        }
                    }
                    Text {
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.bottom: parent.bottom
                        anchors.margins: 5
                        text: fileName
                        elide: Text.ElideMiddle
                        color: root.selectedPath===filePath ? root.colors.red : root.colors.muted
                        font.family: root.colors.serif
                        font.pixelSize: 11
                    }
                    TapHandler { onTapped: root.select(index) }
                }
            }
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: root.colors.rule }
        RowLayout {
            Layout.fillWidth: true
            InkButton { colors: root.colors; ornamental: true; text: "Ryogami settings"; enabled: !root.preview; onClicked: { Quickshell.execDetached(["ryogami","wallpaper","settings"]); root.closeRequested() } }
            Text { Layout.fillWidth: true; text: root.statusText; elide: Text.ElideRight; color: root.colors.ink; font.family: root.colors.serif }
            InkButton { colors: root.colors; ornamental: true; marked: true; text: apply.running ? "Applying…" : "Apply wallpaper"; enabled: !root.preview && !!root.selectedPath && !apply.running; onClicked: apply.running=true }
        }
    }
}

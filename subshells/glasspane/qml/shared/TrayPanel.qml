pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Controls
import Quickshell
import shell.services as R
Rectangle {
    id: root
    required property var colors
    signal closeRequested()
    property string service: ""
    property var expanded: ({})
    readonly property var item: R.Tray.items.find(t=>t.service===service)
    readonly property var entries: flatten(item?.menu,0)
    readonly property int columns: Math.min(5,Math.max(1,R.Tray.items.length))
    implicitWidth: service ? 250 : columns*34+12
    implicitHeight: service ? Math.min(340,menuList.count*32+42) : Math.ceil(R.Tray.items.length/columns)*34+12
    radius: 7
    color: colors.panel
    border.color: colors.border
    clip: true
    function flatten(node,depth) {
        const rows=[]
        for (const child of node?.children || []) {
            if(child.visible===false) continue
            const nested=child.children && child.children.length>0
            rows.push({node:child,depth:depth,nested:nested})
            if(nested && expanded[child.id]) rows.push(...flatten(child,depth+1))
        }
        return rows
    }
    function openMenu(it) {
        if(!it.menu) { R.Tray.contextMenu(it.service,0,0); return }
        service=it.service
        expanded=({})
        R.Tray.aboutToShow(service)
    }
    onItemChanged: if(service && !item) service=""
    MouseArea { anchors.fill: parent }
    Grid {
        visible: !root.service
        anchors.centerIn: parent
        columns: root.columns
        spacing: 0
        Repeater {
            model: R.Tray.items
            delegate: Tile {
                id: cell
                required property var modelData
                colors: root.colors
                width: 34; height: 34
                hint: modelData.title || modelData.id || "Tray application"
                contentItem: Item {
                    Icon {
                        anchors.centerIn: parent
                        width: 16; height: 16
                        tray: true
                        themeName: cell.modelData.status==="NeedsAttention" && cell.modelData.iconPath ? "" : cell.modelData.iconName || ""
                        path: cell.modelData.iconPath ? (cell.modelData.iconPath.startsWith("/") ? "file://"+cell.modelData.iconPath : cell.modelData.iconPath) : ""
                    }
                }
                onClicked: { R.Tray.activate(modelData.service,0,0); root.closeRequested() }
                TapHandler { acceptedButtons: Qt.RightButton; onTapped: root.openMenu(cell.modelData) }
            }
        }
    }
    Tile { visible: !!root.service; x: 6; y: 3; colors: root.colors; text: "Back"; glyph: "arrow_back"; onClicked: root.service="" }
    ListView {
        id: menuList
        visible: !!root.service
        anchors.fill: parent; anchors.margins: 6; anchors.topMargin: 36
        model: root.entries
        clip: true
        delegate: Tile {
            required property var modelData
            colors: root.colors; width: menuList.width; height: 32
            enabled: modelData.node.enabled!==false && modelData.node.type!=="separator"
            text: modelData.node.type==="separator" ? "" : String(modelData.node.label || "").replace(/_([^_])/g,"$1")
            glyph: modelData.nested ? "chevron_right" : ""
            onClicked: {
                if(modelData.nested) { const next=Object.assign({},root.expanded); next[modelData.node.id]=!next[modelData.node.id]; root.expanded=next; R.Tray.aboutToShow(root.service) }
                else { R.Tray.menuEvent(root.service,modelData.node.id); root.closeRequested() }
            }
        }
    }
}

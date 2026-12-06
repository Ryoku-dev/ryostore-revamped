pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "Cards.js" as C

Item {
    id: root
    required property var colors
    required property var prefs
    property bool preview: false
    property string page: "appearance"
    readonly property var order: C.normalizeOrder(prefs.moduleOrder)
    readonly property int moduleRows: page === "modules" && body.item ? body.item.rowCount : 0
    readonly property real bodyHeight: scroll.height
    signal changed()
    signal closeRequested()
    signal wallpapersRequested()
    function set(key,value) { prefs[key]=value; changed() }
    function enabledModule(id) {
        if (id === "media") return prefs.showMedia
        if (id === "weather") return prefs.showWeather
        return !Array.from(prefs.hiddenModules || []).includes(id)
    }
    function toggleModule(id) {
        if (id === "media") set("showMedia",!prefs.showMedia)
        else if (id === "weather") set("showWeather",!prefs.showWeather)
        else {
            let hidden=Array.from(prefs.hiddenModules || [])
            set("hiddenModules",hidden.includes(id) ? hidden.filter(x=>x!==id) : hidden.concat(id))
        }
    }
    function place(id,position) { set("modulePositions",C.positionModule(prefs.modulePositions,id,position)) }
    function move(index,delta) { set("moduleOrder",C.moveModule(order,index,delta)) }
    function resetModules() {
        prefs.moduleOrder=C.moduleIds.slice()
        prefs.hiddenModules=[]
        prefs.modulePositions=({})
        prefs.showMedia=true
        prefs.showWeather=true
        changed()
    }

    SettingsFrame { anchors.fill: parent; colors: root.colors }
    MouseArea { anchors.fill: parent }

    component Label: Text {
        color: root.colors.ink
        font.family: root.colors.serif
        font.pixelSize: 14
        Layout.fillWidth: true
        elide: Text.ElideRight
        Layout.minimumWidth: 80
    }
    component Segment: InkButton {
        colors: root.colors
        pill: true
        property bool tab: false
        implicitHeight: 31
        Layout.fillWidth: tab
        Layout.minimumWidth: tab ? 60 : 76
        Layout.preferredWidth: tab ? 1 : Math.max(76,contentItem.implicitWidth+20)
        Layout.maximumWidth: tab ? Infinity : 110
    }
    component Toggle: Switch {
        id: control
        implicitWidth: 50
        implicitHeight: 30
        padding: 0
        indicator: Rectangle {
            x: 1; y: (control.height-height)/2
            width: 48; height: 23; radius: 12
            color: control.checked ? root.colors.red : root.colors.shadow
            border.color: root.colors.rule
            Rectangle {
                x: control.checked ? parent.width-width-3 : 3
                anchors.verticalCenter: parent.verticalCenter
                width: 17; height: 17; radius: 9
                color: control.checked ? root.colors.onAccent : root.colors.muted
                Behavior on x { enabled: root.prefs.motion; NumberAnimation { duration: 140 } }
            }
        }
        contentItem: Item {}
    }
    component Rule: Rectangle {
        Layout.fillWidth: true
        height: 1
        color: root.colors.rule
        opacity: 0.42
    }
    ColumnLayout {
        anchors.fill: parent
        anchors.leftMargin: 34
        anchors.rightMargin: 34
        anchors.topMargin: 44
        anchors.bottomMargin: 40
        spacing: 10
        RowLayout {
            Layout.fillWidth: true
            Label { text: "Arcane Settings"; font.pixelSize: 25 }
            InkButton { colors: root.colors; ornamental: true; text: "×"; Accessible.name: "Close settings"; onClicked: root.closeRequested() }
        }
        RowLayout {
            Layout.fillWidth: true
            Segment { tab: true; text: "Appearance"; marked: root.page==="appearance"; onClicked: root.page="appearance" }
            Segment { tab: true; text: "Modules"; marked: root.page==="modules"; onClicked: root.page="modules" }
        }
        Rule {}
        Flickable {
            id: scroll
            Layout.fillWidth: true
            Layout.fillHeight: true
            Layout.minimumHeight: 0
            clip: true
            contentWidth: width
            contentHeight: body.item ? body.item.implicitHeight+4 : 0
            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.VerticalFlick
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
            Loader {
                id: body
                width: Math.max(0,scroll.width-10)
                sourceComponent: root.page==="modules" ? modulesPage : appearancePage
                onLoaded: scroll.contentY=0
            }
        }
        InkButton {
            visible: root.page==="modules"
            Layout.fillWidth: true
            colors: root.colors
            ornamental: true
            text: "Reset modules"
            onClicked: root.resetModules()
        }
    }
    Component {
        id: appearancePage
        ColumnLayout {
            spacing: 12
            RowLayout {
                Layout.fillWidth: true
                Label { text: "Theme" }
                Segment { text: "Light"; marked: !root.prefs.darkPaper; onClicked: root.set("darkPaper",false) }
                Segment { text: "Dark"; marked: root.prefs.darkPaper; onClicked: root.set("darkPaper",true) }
            }
            Rule {}
            RowLayout {
                Layout.fillWidth: true
                Label { text: "Bar style" }
                Segment { text: "Framed"; marked: root.prefs.barStyle==="framed"; onClicked: root.set("barStyle","framed") }
                Segment { text: "Pills"; marked: root.prefs.barStyle==="pills"; onClicked: root.set("barStyle","pills") }
            }
            Rule {}
            RowLayout {
                Layout.fillWidth: true
                Label { text: "Arrangement" }
                Segment { text: "Spread"; marked: root.prefs.barLayout==="spread"; onClicked: root.set("barLayout","spread") }
                Segment { text: "Fit"; marked: root.prefs.barLayout==="fit"; onClicked: root.set("barLayout","fit") }
            }
            RowLayout {
                Layout.fillWidth: true
                visible: root.prefs.barLayout==="fit"
                Label { text: "Alignment" }
                Repeater {
                    model: ["left","center","right"]
                    delegate: Segment {
                        required property string modelData
                        text: modelData==="center" ? "Centre" : modelData.charAt(0).toUpperCase()+modelData.slice(1)
                        marked: root.prefs.fitAlignment===modelData
                        onClicked: root.set("fitAlignment",modelData)
                    }
                }
            }
            Rule {}
            RowLayout {
                Layout.fillWidth: true
                Label { text: "Deck depth" }
                Repeater {
                    model: ["shallow","balanced","deep"]
                    delegate: Segment {
                        required property string modelData
                        text: modelData.charAt(0).toUpperCase()+modelData.slice(1)
                        marked: root.prefs.deckDepth===modelData
                        onClicked: root.set("deckDepth",modelData)
                    }
                }
            }
            Rule {}
            RowLayout {
                Layout.fillWidth: true
                Label { text: "Card animations" }
                Toggle { checked: root.prefs.motion; Accessible.name: "Card animations"; onToggled: root.set("motion",checked) }
            }
            Rule {}
            InkButton { Layout.fillWidth: true; colors: root.colors; ornamental: true; text: "Wallpapers  ·  Ryogami"; onClicked: root.wallpapersRequested() }
        }
    }
    Component {
        id: modulesPage
        ColumnLayout {
            spacing: 3
            readonly property int rowCount: rows.count
            Text {
                Layout.fillWidth: true
                visible: root.prefs.barLayout==="fit"
                text: "Positions are used in Spread mode. Fit uses the selected alignment."
                wrapMode: Text.WordWrap
                color: root.colors.muted
                font.family: root.colors.serif
                font.pixelSize: 11
            }
            RowLayout {
                Layout.fillWidth: true
                Label { text: "Module"; color: root.colors.muted; font.pixelSize: 11 }
                Text { Layout.preferredWidth: 132; horizontalAlignment: Text.AlignHCenter; text: "LEFT  ·  CENTRE  ·  RIGHT"; color: root.colors.muted; font.pixelSize: 10; font.family: root.colors.serif }
                Text { Layout.preferredWidth: 76; horizontalAlignment: Text.AlignHCenter; text: "ORDER"; color: root.colors.muted; font.pixelSize: 10 }
                Text { Layout.preferredWidth: 50; horizontalAlignment: Text.AlignHCenter; text: "ON"; color: root.colors.muted; font.pixelSize: 10 }
            }
            Repeater {
                id: rows
                model: root.order
                delegate: RowLayout {
                    id: moduleRow
                    required property string modelData
                    required property int index
                    Layout.fillWidth: true
                    Layout.preferredHeight: 34
                    spacing: 6
                    Label { text: C.moduleNames[modelData] }
                    Row {
                        spacing: 3
                        Repeater {
                            model: ["left","center","right"]
                            delegate: InkButton {
                                required property string modelData
                                colors: root.colors
                                pill: true
                                width: 42; height: 30
                                text: modelData === "left" ? "L" : modelData === "center" ? "C" : "R"
                                marked: C.modulePosition(moduleRow.modelData,root.prefs.modulePositions)===modelData
                                Accessible.name: "Place "+C.moduleNames[moduleRow.modelData]+" "+modelData
                                onClicked: root.place(moduleRow.modelData,modelData)
                            }
                        }
                    }
                    InkButton { colors: root.colors; text: "↑"; implicitWidth: 32; enabled: index>0; Accessible.name: "Move up"; onClicked: root.move(index,-1) }
                    InkButton { colors: root.colors; text: "↓"; implicitWidth: 32; enabled: index<rows.count-1; Accessible.name: "Move down"; onClicked: root.move(index,1) }
                    Toggle { checked: root.enabledModule(modelData); Accessible.name: C.moduleNames[modelData]; onToggled: root.toggleModule(modelData) }
                }
            }
        }
    }
}

pragma ComponentBehavior: Bound
import QtQuick
import QtQuick.Layouts
import QtQuick.Controls
import "Cards.js" as C

Paper {
    id: root
    required property var prefs
    property bool preview: false
    property string page: "appearance"
    signal changed()
    signal closeRequested()
    signal wallpapersRequested()
    function set(key,value) { prefs[key]=value; changed() }
    function enabledModule(id) {
        if (id === "media") return prefs.showMedia
        if (id === "weather") return prefs.showWeather
        return !prefs.hiddenModules.includes(id)
    }
    function toggleModule(id) {
        if (id === "media") set("showMedia",!prefs.showMedia)
        else if (id === "weather") set("showWeather",!prefs.showWeather)
        else {
            let hidden = Array.from(prefs.hiddenModules)
            set("hiddenModules",hidden.includes(id) ? hidden.filter(x=>x!==id) : hidden.concat(id))
        }
    }
    component Choice: InkButton {
        colors: root.colors
        ornamental: true
        Layout.fillWidth: true
    }
    component Label: Text {
        color: root.colors.ink
        font.family: root.colors.serif
        font.pixelSize: 14
        Layout.fillWidth: true
    }
    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 22
        spacing: 10
        RowLayout {
            Layout.fillWidth: true
            Label { text: "Arcane Settings"; font.pixelSize: 24 }
            InkButton { colors: root.colors; ornamental: true; text: "×"; onClicked: root.closeRequested() }
        }
        RowLayout {
            Layout.fillWidth: true
            Choice { text: "Appearance"; marked: root.page==="appearance"; onClicked: root.page="appearance" }
            Choice { text: "Modules"; marked: root.page==="modules"; onClicked: root.page="modules" }
        }
        Rectangle { Layout.fillWidth: true; height: 1; color: root.colors.rule }
        ScrollView {
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            contentWidth: availableWidth
            ScrollBar.horizontal.policy: ScrollBar.AlwaysOff
            ColumnLayout {
                width: parent.width
                spacing: 12
                visible: root.page==="appearance"
                Label { text: "Bar style" }
                RowLayout {
                    Layout.fillWidth: true
                    Choice { text: "Framed"; marked: root.prefs.barStyle==="framed"; onClicked: root.set("barStyle","framed") }
                    Choice { text: "Pills"; marked: root.prefs.barStyle==="pills"; onClicked: root.set("barStyle","pills") }
                }
                Label { text: "Arrangement" }
                RowLayout {
                    Layout.fillWidth: true
                    Choice { text: "Spread"; marked: root.prefs.barLayout==="spread"; onClicked: root.set("barLayout","spread") }
                    Choice { text: "Fit"; marked: root.prefs.barLayout==="fit"; onClicked: root.set("barLayout","fit") }
                }
                RowLayout {
                    visible: root.prefs.barLayout==="fit"
                    Layout.fillWidth: true
                    Repeater {
                        model: ["left","center","right"]
                        delegate: Choice {
                            required property string modelData
                            text: modelData==="center" ? "Centre" : modelData.charAt(0).toUpperCase()+modelData.slice(1)
                            marked: root.prefs.fitAlignment===modelData
                            onClicked: root.set("fitAlignment",modelData)
                        }
                    }
                }
                Repeater {
                    model: [{label:"Nocturne",key:"darkPaper"},{label:"Card animations",key:"motion"}]
                    delegate: RowLayout {
                        required property var modelData
                        Layout.fillWidth: true
                        Label { text: modelData.label }
                        InkButton {
                            colors: root.colors; ornamental: true
                            marked: !!root.prefs[modelData.key]
                            text: marked ? "On" : "Off"
                            onClicked: root.set(modelData.key,!root.prefs[modelData.key])
                        }
                    }
                }
                Choice { text: "Wallpapers  ·  Ryogami"; onClicked: root.wallpapersRequested() }
            }
        }
        ListView {
            id: moduleList
            visible: root.page==="modules"
            Layout.fillWidth: true
            Layout.fillHeight: true
            clip: true
            model: C.normalizeOrder(root.prefs.moduleOrder)
            spacing: 4
            ScrollBar.vertical: ScrollBar { policy: ScrollBar.AsNeeded }
            delegate: RowLayout {
                required property string modelData
                required property int index
                width: moduleList.width-10
                height: 38
                Label { text: C.moduleNames[modelData] }
                InkButton { colors: root.colors; text: "↑"; enabled: index>0; Accessible.name: "Move up"; onClicked: root.set("moduleOrder",C.moveModule(root.prefs.moduleOrder,index,-1)) }
                InkButton { colors: root.colors; text: "↓"; enabled: index<moduleList.count-1; Accessible.name: "Move down"; onClicked: root.set("moduleOrder",C.moveModule(root.prefs.moduleOrder,index,1)) }
                InkButton { colors: root.colors; ornamental: true; marked: root.enabledModule(modelData); text: marked ? "On" : "Off"; onClicked: root.toggleModule(modelData) }
            }
        }
        Choice {
            visible: root.page==="modules"
            text: "Reset module order and visibility"
            onClicked: { root.prefs.moduleOrder=C.moduleIds.slice(); root.prefs.hiddenModules=[]; root.prefs.showMedia=true; root.prefs.showWeather=true; root.changed() }
        }
    }
}

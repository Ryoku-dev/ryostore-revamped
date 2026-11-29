import gokko
import QtQuick
import shell.barkit as HyperionShape
import QtQuick.Effects
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import shell.services as Ryoku
import "../../lib/I18n.js" as I18n
import "../../lib/Fonts.js" as Fonts
import gokko as MacParts

Column {
    id: wgPane

    required property var controller
    required property var palette
    required property var navigation
    readonly property var root: controller
    readonly property var pal: palette
    readonly property var prefsWindow: navigation
    readonly property var macWm: controller.refMacWm
    readonly property var wdg: root.hub ? root.hub.widgets : null
    readonly property int total: (wdg && wdg.rev >= 0) ? wdg.widgetCount : 0
    readonly property bool editing: wdg ? wdg.editing : false

    function removeAll() {
        if (!wdg)
            return ;

        var ids = [];
        for (var i = 0; i < wdg.model.count; i++) ids.push(wdg.model.get(i).wid)
        for (var k = 0; k < ids.length; k++) wdg.removeWidget(ids[k])
    }

    function removeOne(type) {
        if (!wdg)
            return ;

        for (var i = wdg.model.count - 1; i >= 0; i--) if (wdg.model.get(i).wtype === type) {
            wdg.removeWidget(wdg.model.get(i).wid);
            return ;
        }
    }

    spacing: 10

    // ── Layout ──
    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Arrange widgets")
            subtitle: wgPane.editing ? I18n.tr("Editing is on: drag a widget to move it, use the \u2212 badge to remove it, then click Stop Editing.") : I18n.tr("Drag a widget to move it (it snaps to the grid). Use the \u2212 badge on a widget to remove it.")

            SButton {
                controller: prefsWindow.controller
                t: pal
                text: wgPane.editing ? I18n.tr("Stop Editing") : I18n.tr("Edit on Desktop")
                onClicked: {
                    if (wgPane.wdg)
                        wgPane.wdg.editing = !wgPane.wdg.editing;

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Widget size")
            subtitle: I18n.tr("Makes every desktop widget smaller or larger (") + Math.round((wgPane.wdg ? wgPane.wdg.widgetScale : 1) * 100) + "%)"

            SSlider {
                controller: prefsWindow.controller
                t: pal
                from: 0.6
                to: 1.5
                stepSize: 0.05
                value: wgPane.wdg ? wgPane.wdg.widgetScale : 1
                leftLabel: I18n.tr("Small")
                rightLabel: I18n.tr("Large")
                onMoved: (v) => {
                    if (wgPane.wdg)
                        wgPane.wdg.widgetScale = Math.round(v * 100) / 100;

                }
            }

        }

    }

    // ── Add ──
    // One tidy block per widget: name + hint on top, then   Style · Size · Add   on one line that wraps on a narrow window.
    SLabel {
        controller: prefsWindow.controller
        t: pal
        header: true
        text: I18n.tr("Add a Widget")
    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        Repeater {
            model: [{
                "type": "weather",
                "name": I18n.tr("Weather"),
                "hint": I18n.tr("Current conditions, hourly and daily forecast"),
                "styles": [["liquid", I18n.tr("Liquid Glass")], ["normal", I18n.tr("Normal")]]
            }, {
                "type": "calendar",
                "name": I18n.tr("Calendar"),
                "hint": I18n.tr("Today's date and the month"),
                "styles": [["liquid", I18n.tr("Liquid Glass")], ["normal", I18n.tr("Normal")]]
            }, {
                "type": "clock",
                "name": I18n.tr("Clock"),
                "hint": I18n.tr("Analog clock face"),
                "styles": [["liquid", I18n.tr("Liquid Glass")], ["normal", I18n.tr("Normal")]]
            }, {
                "type": "player",
                "name": I18n.tr("Player"),
                "hint": I18n.tr("Now Playing with controls and lyrics"),
                "styles": [["liquid", I18n.tr("Liquid Glass")], ["normal", I18n.tr("Normal")]]
            }, {
                "type": "image",
                "name": I18n.tr("Image"),
                "hint": I18n.tr("Your own picture (you choose the file)"),
                "styles": [["normal", I18n.tr("Photo")]]
            }]

            delegate: Item {
                id: addRow

                required property var modelData
                required property int index
                property int styleIdx: 0
                property int sizeIdx: 1
                readonly property var sizeKeys: ["small", "medium", "large"]
                readonly property int onDesktop: (wgPane.wdg && wgPane.wdg.rev >= 0) ? wgPane.wdg.count(modelData.type) : 0

                width: parent ? parent.width : 0
                height: 12 + head.height + 10 + ctl.height + 14

                Rectangle {
                    visible: addRow.index > 0
                    x: 14
                    width: parent.width - 14
                    height: 1
                    color: pal.sep
                }

                // name, hint and how many are already on the desktop
                Item {
                    id: head

                    x: 14
                    y: 12
                    width: parent.width - 28
                    height: Math.max(nameCol.height, badge.height)

                    Column {
                        id: nameCol

                        width: parent.width - badge.width - 12
                        spacing: 2

                        Text {
                            width: parent.width
                            text: addRow.modelData.name
                            elide: Text.ElideRight
                            color: pal.text
                            font.family: root.fontForWeight(Font.DemiBold, pal.fam)
                            font.pixelSize: 13
                            font.weight: Font.DemiBold
                        }

                        Text {
                            width: parent.width
                            text: addRow.modelData.hint
                            wrapMode: Text.WordWrap
                            color: pal.text2
                            font.family: root.fontForWeight(Font.Normal, pal.fam)
                            font.pixelSize: 12
                        }

                    }

                    Row {
                        id: badge

                        anchors.right: parent.right
                        anchors.top: parent.top
                        spacing: 8
                        visible: addRow.onDesktop > 0

                        Text {
                            anchors.verticalCenter: parent.verticalCenter
                            text: addRow.onDesktop + I18n.tr(" on desktop")
                            color: pal.text2
                            font.family: root.fontForWeight(Font.Normal, pal.fam)
                            font.pixelSize: 12
                        }

                        SButton {
                            controller: prefsWindow.controller
                            t: pal
                            text: "\u2212"
                            onClicked: wgPane.removeOne(addRow.modelData.type)
                        }

                    }

                }

                // style · size · add
                Flow {
                    id: ctl

                    x: 14
                    y: 12 + head.height + 10
                    width: parent.width - 28
                    spacing: 10

                    SSegmented {
                        controller: prefsWindow.controller
                        t: pal
                        visible: addRow.modelData.styles.length > 1
                        model: addRow.modelData.styles.map(function(s) {
                            return s[1];
                        })
                        segWidth: 88
                        current: addRow.styleIdx
                        onPicked: (i) => {
                            return addRow.styleIdx = i;
                        }
                    }

                    SSegmented {
                        controller: prefsWindow.controller
                        t: pal
                        model: [I18n.tr("Small"), I18n.tr("Medium"), I18n.tr("Large")]
                        segWidth: 64
                        current: addRow.sizeIdx
                        onPicked: (i) => {
                            return addRow.sizeIdx = i;
                        }
                    }

                    SButton {
                        controller: prefsWindow.controller
                        t: pal
                        text: "+ " + I18n.tr("Add")
                        onClicked: {
                            if (!wgPane.wdg)
                                return ;

                            var sz = addRow.sizeKeys[addRow.sizeIdx];
                            if (addRow.modelData.type === "image")
                                wgPane.wdg.pickImage("", sz);
                            else
                                wgPane.wdg.addWidget(addRow.modelData.type, addRow.modelData.styles[addRow.styleIdx][0], sz);
                        }
                    }

                }

            }

        }

    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        visible: wgPane.wdg && wgPane.wdg.pickError !== ""
        text: wgPane.wdg ? wgPane.wdg.pickError : ""
        color: pal.danger
    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        text: I18n.tr("Image widgets open a file picker (needs zenity, kdialog or yad). To change a picture later, use Edit on Desktop and press Choose Image on the widget.")
    }

    // ── On the desktop now ──
    SLabel {
        controller: prefsWindow.controller
        t: pal
        header: true
        text: I18n.tr("On Your Desktop")
    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            visible: wgPane.total === 0
            title: I18n.tr("No widgets yet")
            subtitle: I18n.tr("Add one above and it appears on the desktop.")
        }

        Repeater {
            model: wgPane.wdg ? wgPane.wdg.model : null

            delegate: SRow {
                id: placedRow

                required property string wid
                required property string wtype
                required property string wstyle
                required property string wsize

                controller: prefsWindow.controller
                t: pal
                title: (wgPane.wdg ? (wgPane.wdg.typeNames[wtype] || wtype) : wtype)
                subtitle: (wgPane.wdg ? (wgPane.wdg.sizeNames[wsize] || wsize) : wsize) + "  \u00B7  " + (wgPane.wdg ? (wgPane.wdg.styleNames[wstyle] || wstyle) : wstyle)

                SButton {
                    controller: prefsWindow.controller
                    t: pal
                    text: I18n.tr("Remove")
                    onClicked: {
                        if (wgPane.wdg)
                            wgPane.wdg.removeWidget(placedRow.wid);

                    }
                }

            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            visible: wgPane.total > 1
            title: I18n.tr("Remove all widgets")

            SButton {
                controller: prefsWindow.controller
                t: pal
                text: I18n.tr("Remove All")
                onClicked: wgPane.removeAll()
            }

        }

    }

    // ── Weather ──
    SLabel {
        controller: prefsWindow.controller
        t: pal
        header: true
        text: I18n.tr("Weather")
    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Temperature unit")
            subtitle: I18n.tr("Used by the Weather widget")

            SSegmented {
                controller: prefsWindow.controller
                t: pal
                model: ["\u00B0C", "\u00B0F"]
                segWidth: 56
                current: wgPane.wdg && wgPane.wdg.tempUnit === "F" ? 1 : 0
                onPicked: (i) => {
                    if (wgPane.wdg)
                        wgPane.wdg.tempUnit = (i === 1 ? "F" : "C");

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Location")
            subtitle: I18n.tr("Automatic uses your IP address; or type a city name")

            SSegmented {
                controller: prefsWindow.controller
                t: pal
                model: ["Automatic", "City"]
                segWidth: 80
                current: wgPane.wdg && wgPane.wdg.locMode === "city" ? 1 : 0
                onPicked: (i) => {
                    if (wgPane.wdg)
                        wgPane.wdg.locMode = (i === 1 ? "city" : "auto");

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            visible: wgPane.wdg && wgPane.wdg.locMode === "city"
            title: I18n.tr("City")
            subtitle: I18n.tr("For example: Riyadh, Dubai, London")

            HyperionShape.StyleRect {
                width: 210
                height: 26
                radius: Ryoku.Theme.designRadius(6, Ryoku.Theme.cuts.small)
                color: pal.ctrl
                border.width: 1
                border.color: pal.cardBorder

                TextInput {
                    anchors.fill: parent
                    anchors.leftMargin: 8
                    anchors.rightMargin: 8
                    verticalAlignment: TextInput.AlignVCenter
                    clip: true
                    selectByMouse: true
                    color: pal.text
                    selectionColor: pal.accent
                    font.family: root.fontForWeight(Font.Normal, pal.fam)
                    font.pixelSize: 12
                    text: wgPane.wdg ? wgPane.wdg.cityName : ""
                    onEditingFinished: {
                        if (wgPane.wdg)
                            wgPane.wdg.cityName = text;

                    }
                }

            }

        }

    }

}

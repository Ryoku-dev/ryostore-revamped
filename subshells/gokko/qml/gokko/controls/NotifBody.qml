import gokko
import QtQuick
import shell.services as AuditTheme
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.UPower
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import Quickshell.Services.Notifications
import shell.barkit as BarKit
import "../lib/EmojiData.js" as EmojiData
import "../lib/I18n.js" as I18n
import "../lib/Fonts.js" as Fonts
import gokko as MacParts

Item {
    property var controller
    readonly property var root: controller

    id: nb
    required property var t
    property string app: ""
    property string summary: ""
    property string body: ""
    property string icon: ""
    property int urgency: 1
    property real stamp: 0
    property real nowMs: 0
    property bool showClose: false
    property bool showTime: false
    signal closeClicked()
    width: parent ? parent.width : 340
    height: Math.max(74, textCol.height + 30)

    readonly property string agoText: {
        var m = Math.floor((nb.nowMs - nb.stamp) / 60000);
        return m < 1 ? "now" : (m < 60 ? m + "m ago" : (m < 1440 ? Math.floor(m / 60) + "h ago" : Math.floor(m / 1440) + "d ago"));
    }

    Item {
        x: 14; y: 15; width: 44; height: 44
        BarKit.StyleRect {
            anchors.fill: parent; radius: AuditTheme.Theme.designRadius(10, AuditTheme.Theme.cuts.small)
            visible: nimg.status !== Image.Ready
            color: nb.t.accent
            Glyph { controller: nb.controller; anchors.centerIn: parent; width: 24; height: 24; kind: "bell"; color: AuditTheme.Theme.onPrimary }
        }
        Image {
            id: nimg
            anchors.fill: parent
            visible: status === Image.Ready
            source: nb.icon
            sourceSize.width: 96; sourceSize.height: 96
            fillMode: Image.PreserveAspectFit
            asynchronous: true; smooth: true
        }
    }
    Column {
        id: textCol
        // a notification updated in place (same id, new text): blur out, refocus on the new wording
        property real refocus: 0
        layer.enabled: refocus > 0.001
        layer.effect: MultiEffect { blurEnabled: true; blurMax: 32; blur: textCol.refocus; autoPaddingEnabled: true }
        opacity: 1 - 0.5 * refocus
        NumberAnimation { id: refocusAnim; target: textCol; property: "refocus"; from: 1; to: 0; duration: 460; easing.type: Easing.OutQuint }
        Connections {
            target: nb
            function onSummaryChanged() { refocusAnim.restart(); }
            function onBodyChanged() { refocusAnim.restart(); }
        }
        x: 70; y: 14
        width: parent.width - 70 - 44
        spacing: 1
        Text {
            width: parent.width
            text: nb.urgency === 2 ? I18n.tr("TIME SENSITIVE") : nb.app
            horizontalAlignment: /[\u0590-\u08ff]/.test(text) ? Text.AlignRight : Text.AlignLeft
            visible: text !== ""
            color: nb.urgency === 2 ? nb.t.fg2 : nb.t.fg
            font.family: root.fontForWeight(Font.DemiBold, nb.t.fam); font.pixelSize: nb.urgency === 2 ? 12 : 14
            font.weight: Font.DemiBold
            font.letterSpacing: nb.urgency === 2 ? 0.4 : 0
            elide: Text.ElideRight
        }
        Text {
            width: parent.width
            text: nb.summary
            horizontalAlignment: /[\u0590-\u08ff]/.test(text) ? Text.AlignRight : Text.AlignLeft
            visible: text !== ""
            color: nb.t.fg
            font.family: root.fontForWeight(Font.Bold, nb.t.fam); font.pixelSize: 14; font.weight: Font.Bold
            wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight
        }
        Text {
            width: parent.width
            text: nb.body
            horizontalAlignment: /[\u0590-\u08ff]/.test(text) ? Text.AlignRight : Text.AlignLeft
            visible: text !== ""
            color: nb.t.fg
            font.family: root.fontForWeight(Font.Normal, nb.t.fam); font.pixelSize: 13
            wrapMode: Text.Wrap; maximumLineCount: 3; elide: Text.ElideRight
        }
    }
    Text {
        visible: nb.showTime && !nb.showClose
        anchors.right: parent.right; anchors.rightMargin: 14
        y: 15
        text: nb.agoText
        color: nb.t.fg2
        font.family: root.fontForWeight(Font.Normal, nb.t.fam); font.pixelSize: 12
    }
    BarKit.StyleRect {
        id: xbtn
        visible: nb.showClose
        anchors.right: parent.right; anchors.rightMargin: 10
        y: 10
        width: 22; height: 22; radius: AuditTheme.Theme.designRadius(11, AuditTheme.Theme.cuts.small)
        color: xma.containsMouse ? nb.t.btnHover : nb.t.btnOff
        Glyph { controller: nb.controller; anchors.centerIn: parent; width: 12; height: 12; kind: "close"; color: nb.t.fg }
        MouseArea { id: xma; anchors.fill: parent; hoverEnabled: true; onClicked: nb.closeClicked() }
    }
}

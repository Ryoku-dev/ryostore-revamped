pragma Singleton
import QtQuick
import QtQuick.Dialogs
import Quickshell
import "../services"

Singleton {
    id: root
    readonly property string avatar: SettingsService.get("phone.avatar", "")
    readonly property string banner: SettingsService.get("phone.banner", "")
    readonly property bool loaded: SettingsService.loaded
    readonly property bool busy: picker.visible
    readonly property string avatarPath: root.pathFor(root.avatar)
    readonly property string bannerPath: root.pathFor(root.banner)
    property string picking: ""

    function pathFor(url) {
        return url.indexOf("file://") === 0 ? decodeURIComponent(url.slice(7)) : "";
    }
    function urlFor(path) {
        return path ? "file://" + encodeURI(path).replace(/#/g, "%23").replace(/\?/g, "%3F") : "";
    }
    function assign(kind, path) {
        if (kind === "avatar" || kind === "banner") SettingsService.set("phone." + kind, root.urlFor(path));
    }
    function pick(kind, window) {
        if ((kind !== "avatar" && kind !== "banner") || !window) return;
        root.picking = kind;
        picker.parentWindow = window;
        picker.open();
    }
    function clear(kind) { root.assign(kind, ""); }
    function close() {
        if (picker.visible) picker.close();
        picker.parentWindow = null;
    }

    FileDialog {
        id: picker
        title: root.picking === "avatar" ? qsTr("Choose a phone avatar") : qsTr("Choose a phone banner")
        nameFilters: [qsTr("Images (*.png *.jpg *.jpeg *.webp *.gif *.avif *.bmp)")]
        onAccepted: SettingsService.set("phone." + root.picking, selectedFile.toString())
    }
}

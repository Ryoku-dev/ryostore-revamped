pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import "../modules/common"

// Upstream presets rewrite the whole shell config, wallpaper and colours
// through scripts that are not shipped here: in Ryoku the wallpaper and the
// palette are not the item's to set. The models list the item's own preset
// folders (empty unless the user puts files there) and every action is a
// no-op, so the presets page shows empty lists rather than failing.
Singleton {
    id: root

    property alias folderModel: presetsFolderModel
    property alias onlineFolderModel: onlinePresetsFolderModel
    property alias importedFolderModel: importedPresetsFolderModel

    signal renamed(string oldName, string newName)

    FolderListModel {
        id: presetsFolderModel
        folder: Qt.resolvedUrl(Directories.userPresetsPath)
        showDirs: false
        nameFilters: ["*.json"]
    }

    FolderListModel {
        id: onlinePresetsFolderModel
        folder: Qt.resolvedUrl(`${Directories.cache}/presets`)
        showDirs: false
        nameFilters: ["*.json"]
    }

    FolderListModel {
        id: importedPresetsFolderModel
        folder: Qt.resolvedUrl(`${Directories.cache}/presets_imported`)
        showDirs: false
        nameFilters: ["*.json"]
    }

    function previewImage(data) {
        const background = data?.background
        const raw = background?.wallpaperPath ?? ""
        if (/\.(mp4|webm|mkv|avi|mov)$/i.test(raw)) return background?.thumbnailPath ?? ""
        if (background?.collage?.enable) {
            try {
                let node = JSON.parse(background.collage.tree)
                while (node.t !== "leaf") node = node.a
                if (node.img) return node.img
            } catch (e) {}
        }
        return raw
    }

    function refresh() {
        const current = presetsFolderModel.folder
        presetsFolderModel.folder = ""
        presetsFolderModel.folder = current
    }

    function refreshOnline() {
        const current = onlinePresetsFolderModel.folder
        onlinePresetsFolderModel.folder = ""
        onlinePresetsFolderModel.folder = current
    }

    function refreshImported() {
        const current = importedPresetsFolderModel.folder
        importedPresetsFolderModel.folder = ""
        importedPresetsFolderModel.folder = current
    }

    property var sharedNames: []
    property var ownedCache: ({})
    readonly property string sharedFilePath: `${Directories.shellConfig}/shared_presets.json`

    function isPublished(name) {
        return root.sharedNames.includes(name) || root.ownedCache[name] === true
    }

    function rememberShared(name) {
    }

    function forgetShared(name) {
    }

    function checkOwnership(name) {
    }

    function unpublish(name) {
    }

    property bool setupOffered: false
    property int setupWaitTicks: 0
    property string setupPresetName: ""

    function startShare(name) {
    }

    function dragFallback(name) {
    }

    function startGithubSetup(name) {
    }

    function save(rawInput) {
    }

    function apply(name) {
    }

    function applyOnline(name) {
    }

    function remove(name) {
    }

    function rename(name, newName) {
    }

    function removeOnline(name) {
    }

    function removeImported(name) {
    }

    function applyImported(name) {
    }

    function overwrite(name) {
    }

    function exportZip(name) {
    }

    function install(name, source) {
    }

    property bool uploadGuideOpen: false
    property string uploadGuideName: ""

    function publish(name) {
    }

    function confirmUploadGuide() {
        root.uploadGuideOpen = false
    }

    function cancelUploadGuide() {
        root.uploadGuideOpen = false
    }

    function pickPreview(name) {
    }

    function importZip(path) {
    }
}

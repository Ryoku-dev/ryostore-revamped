pragma Singleton

import QtQuick
import Qt.labs.folderlistmodel
import Quickshell
import Quickshell.Io
import ".."
import "../modules/common"
import "../modules/common/functions"

// The named schemes the item ships, listed for its settings pages. Applying a
// scheme is Ryoku's job: its colour-scheme library already carries these same
// schemes, so every change opens Hub > Style instead of regenerating colours.
Singleton {
    id: root

    readonly property url schemesFolder: Qt.resolvedUrl("../../../data/end4pc/schemes/")
    // Scheme cards load their palette from `${userDir}/<id>.json`, so userDir
    // points at the shipped folder and every scheme is listed as "user".
    readonly property string userDir: FileUtils.trimFileProtocol(root.schemesFolder.toString()).replace(/\/+$/, "")
    property var schemes: ({})
    readonly property var schemeIds: Object.keys(root.schemes)

    readonly property string current: Config.options?.appearance?.palette?.namedScheme ?? ""
    readonly property var currentData: root.schemes[root.current] ?? null

    function schemeOptions() {
        const options = [{ displayName: "Material", value: "" }]
        for (const id of root.schemeIds)
            options.push({ displayName: root.schemes[id].name, value: id })
        return options
    }

    function materialPreview() {
        const colors = Appearance.colors
        return [
            { value: "primary", color: colors.colPrimary, displayName: "Primary" },
            { value: "secondary", color: colors.colSecondary, displayName: "Secondary" },
            { value: "tertiary", color: colors.colTertiary, displayName: "Tertiary" },
            { value: "primaryContainer", color: colors.colPrimaryContainer, displayName: "Primary container" },
            { value: "secondaryContainer", color: colors.colSecondaryContainer, displayName: "Secondary container" },
            { value: "tertiaryContainer", color: colors.colTertiaryContainer, displayName: "Tertiary container" },
            { value: "error", color: colors.colError, displayName: "Error" }
        ]
    }

    function accentOptions() {
        const data = root.currentData
        if (!data) return root.materialPreview()
        const accents = data.accents[Appearance.m3colors.darkmode ? "dark" : "light"]
        return Object.keys(accents).map(name => ({
            value: name,
            color: accents[name],
            displayName: name.charAt(0).toUpperCase() + name.slice(1)
        }))
    }

    function currentAccent(slot) {
        const data = root.currentData
        if (!data) return slot === "primary" ? "primary" : "secondary"
        const chosen = Config.options.appearance.palette[slot === "primary" ? "namedSchemePrimary" : "namedSchemeSecondary"]
        const accents = data.accents[Appearance.m3colors.darkmode ? "dark" : "light"]
        return chosen in accents ? chosen : data.defaults[slot]
    }

    function openStyle() {
        GlobalStates.settingsOpen = false
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "style"])
    }

    function setScheme(id, closeSettings = true) {
        root.openStyle()
    }

    function setAccent(slot, name, closeSettings = true) {
        root.openStyle()
    }

    function addScheme() {
        root.openStyle()
    }

    function openFolder() {
        root.openStyle()
    }

    function reload() {
        root.schemes = ({})
        schemeFiles.folder = ""
        schemeFiles.folder = root.schemesFolder
    }

    // Same checks as upstream's scheme validator, minus the hex details.
    function validScheme(data) {
        if (!data || typeof data.name !== "string" || typeof data.defaults !== "object" || data.defaults === null)
            return false
        for (const mode of ["dark", "light"]) {
            const block = data[mode]
            if (!block || typeof block.accents !== "object" || block.accents === null || Object.keys(block.accents).length === 0)
                return false
        }
        return true
    }

    function storeScheme(id, text) {
        let data = null
        try {
            data = JSON.parse(text)
        } catch (e) {
            console.warn("[ColorSchemes] could not parse scheme", id, e)
            return
        }
        if (!root.validScheme(data)) return
        const next = Object.assign({}, root.schemes)
        next[id] = {
            name: data.name,
            source: "user",
            defaults: data.defaults,
            accents: { dark: data.dark.accents, light: data.light.accents }
        }
        root.schemes = next
    }

    function dropScheme(id) {
        if (!(id in root.schemes)) return
        const next = Object.assign({}, root.schemes)
        delete next[id]
        root.schemes = next
    }

    FolderListModel {
        id: schemeFiles
        folder: root.schemesFolder
        showDirs: false
        nameFilters: ["*.json"]
    }

    Instantiator {
        model: schemeFiles
        delegate: FileView {
            id: schemeFile
            required property string fileName
            required property string filePath
            readonly property string schemeId: fileName.replace(/\.json$/, "")
            path: schemeId.startsWith("_") ? "" : filePath
            printErrors: false
            onLoaded: root.storeScheme(schemeFile.schemeId, schemeFile.text())
            Component.onDestruction: root.dropScheme(schemeFile.schemeId)
        }
    }
}

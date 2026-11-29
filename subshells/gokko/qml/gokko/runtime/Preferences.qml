pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Scope {
    id: prefs

    property var document: ({
    })
    property bool ready: false
    property bool writable: true
    readonly property string directory: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/macbar"

    function get(key, fallback) {
        return document[key] === undefined ? fallback : document[key];
    }

    function update(values) {
        if (!ready || !writable)
            return ;

        const next = Object.assign({
        }, document, values);
        if (JSON.stringify(next) === JSON.stringify(document))
            return ;

        document = next;
        file.setText(JSON.stringify(next, null, 2));
    }

    Component.onCompleted: Quickshell.execDetached(["mkdir", "-p", prefs.directory])

    FileView {
        id: inherited

        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME") + "/.config") + "/macdock/settings.json"
        printErrors: false
        onLoaded: {
            try {
                const data = JSON.parse(text()), initial = {
                };
                for (const key of ["darkMode", "appearanceMode", "accent", "fontFamily", "glassOpacity", "glassRim", "glassGrain", "glassLiquid", "glassBlur", "wallpaperPath"]) if (data[key] !== undefined) {
                    initial[key] = data[key];
                }
                if (data.dockStyle)
                    initial.barStyle = data.dockStyle === "liquid" ? "liquid" : "blur";

                prefs.document = initial;
            } catch (error) {
                console.warn("[gokko-settings] Invalid inherited settings:", error);
            }
            file.path = prefs.directory + "/settings.json";
        }
        onLoadFailed: file.path = prefs.directory + "/settings.json"
    }

    FileView {
        id: file

        path: ""
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            try {
                const data = JSON.parse(text());
                if (!data || typeof data !== "object" || Array.isArray(data))
                    throw new Error("Expected an object");

                prefs.document = data;
                prefs.writable = true;
            } catch (error) {
                prefs.writable = false;
                console.warn("[gokko-settings] Keeping invalid settings untouched:", error);
            }
            prefs.ready = true;
        }
        onLoadFailed: prefs.ready = true
    }

}

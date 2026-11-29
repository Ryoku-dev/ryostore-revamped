import QtQuick
import shell.services as Ryoku
import Quickshell
import gokko

Scope {
    id: appearance

    property var hub: null
    readonly property bool nativeBackdrop: !!(hub && hub.nativeBackdrop)
    readonly property bool captureQuiet: !!(hub && hub.captureQuiet)
    readonly property bool captureHeld: !!(hub && hub.glassHold)
    readonly property var monData: hub ? hub.monData : []
    readonly property var glassClients: hub ? hub.glassClients : []
    readonly property bool gaming: false
    readonly property var screenCovered: ({
    })
    readonly property bool glassRealtime: false
    readonly property string glassVideo: ""
    readonly property string fontFamily: Preferences.get("fontFamily", "Open Runde")
    readonly property string boldFontFamily: hub ? hub.boldFontFamily : "Open Runde Semibold"
    readonly property bool panelDarkMode: Ryoku.Theme.dark
    readonly property bool darkMode: Ryoku.Theme.dark
    readonly property color accent: Ryoku.Theme.primary
    readonly property real glassOpacity: Preferences.get("glassOpacity", 0.42)
    readonly property real glassRim: Preferences.get("glassRim", 0.45)
    readonly property real glassGrain: Preferences.get("glassGrain", 0.015)
    readonly property real glassLiquid: Preferences.get("glassLiquid", 1)
    readonly property real glassBlur: Preferences.get("glassBlur", 5)
    readonly property bool glassDebug: Preferences.get("glassDebug", false)
    readonly property int barHeight: Preferences.get("barHeight", 28)
    readonly property color menuBorderColor: Ryoku.Theme.outlineVariant
    readonly property string glassState: hub ? hub.glass.state : "idle"
    readonly property url glassShaderUrl: hub ? hub.glass.shaderUrl : ""
    readonly property bool liquidActive: Preferences.get("barStyle", "liquid") === "liquid" && glassState === "ready"
    property int popCount: 0

    signal barRelayout()

    function fontForWeight(weight, family) {
        return weight >= Font.DemiBold && family === "Open Runde" ? boldFontFamily : family;
    }

    function glassFailed() {
        if (hub)
            hub.glass.state = "failed";

    }

    function wallpaperFor(screenName) {
        return hub ? hub.hostWallpaper : "";
    }

    function fileUrl(path) {
        return path && path[0] === "/" ? "file://" + encodeURI(path).replace(/#/g, "%23").replace(/\?/g, "%3F") : "";
    }

    onBarHeightChanged: barRelayout()
    Component.onCompleted: {
        if (hub) {
            hub.glass.start();
        }
    }

    Binding {
        target: appearance.hub
        property: "launcherWantsGeo"
        when: !!appearance.hub
        value: appearance.popCount > 0 && appearance.liquidActive && !appearance.nativeBackdrop
    }

}

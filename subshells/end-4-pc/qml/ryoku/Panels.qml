pragma Singleton
pragma ComponentBehavior: Bound

import QtQuick
import Quickshell
import Ryoku.Ui.Singletons
import shell.services as Ryoku
import "../end4pc"
import "../end4pc/modules/common"

// One instance of each upstream panel, however many Ryoku hosts ask for it.
// The bar entry, the full-desktop extras and every component wrapper acquire
// the panels they show and release them when Ryoku unloads them, so a panel
// lives exactly while one of its owners is selected. Panels load by URL: the
// dock alone never compiles the settings window.
//
// It is also the route bridge. Upstream panels open each other by flipping
// GlobalStates flags (the bar's search button sets overviewOpen). When the
// panel behind a flag is not loaded here, the part is someone else's (Ryoku's
// own, or another item's), so the flag is handed to Ryoku's route for that kind
// instead of opening nothing.
Singleton {
    id: root

    readonly property string base: "../end4pc/modules/ii/"
    property var counts: ({})
    // The loaded overview scope, for the clipboard wrapper's prefix call.
    readonly property var overview: overviewPanel.item
    // Set while a wrapper writes a flag itself, so the bridge lets it through.
    property bool writing: false

    function acquire(name) {
        const next = Object.assign({}, root.counts);
        next[name] = (next[name] ?? 0) + 1;
        root.counts = next;
    }
    function release(name) {
        const next = Object.assign({}, root.counts);
        next[name] = Math.max(0, (next[name] ?? 0) - 1);
        root.counts = next;
    }
    function loaded(name) {
        return (root.counts[name] ?? 0) > 0;
    }
    // A wrapper's own write of a GlobalStates flag.
    function set(flag, value) {
        root.writing = true;
        GlobalStates[flag] = value;
        root.writing = false;
    }

    component Panel: LazyLoader {
        required property string name
        property string file: ""
        property bool extraCondition: true
        // A LazyLoader compiles its source (the panel's whole import tree) as
        // soon as it has one, so the URL is set only while the panel is wanted:
        // with every URL set up front, the first part to touch Panels compiled
        // all sixteen panels on the spot. Active follows the URL, since a
        // source set after activation would not load.
        readonly property bool wanted: Config.ready && root.loaded(name) && extraCondition
        source: wanted ? Qt.resolvedUrl(root.base + file) : ""
        active: wanted && source != ""
    }

    Panel { name: "bar"; file: "bar/Bar.qml"; extraCondition: !Config.options.bar.vertical }
    Panel { name: "bar"; file: "verticalBar/VerticalBar.qml"; extraCondition: Config.options.bar.vertical }
    Panel { name: "dock"; file: "dock/Dock.qml" }
    Panel { id: overviewPanel; name: "overview"; file: "overview/Overview.qml" }
    Panel { name: "session"; file: "sessionScreen/SessionScreen.qml" }
    Panel { name: "wallpaperSelector"; file: "wallpaperSelector/WallpaperSelector.qml" }
    Panel { name: "polkit"; file: "polkit/Polkit.qml" }
    Panel { name: "extras"; file: "sidebarLeft/SidebarLeft.qml" }
    Panel { name: "extras"; file: "mediaControls/MediaControls.qml" }
    Panel { name: "extras"; file: "onScreenKeyboard/OnScreenKeyboard.qml" }
    Panel { name: "extras"; file: "overlay/Overlay.qml" }
    Panel { name: "extras"; file: "screenCorners/ScreenCorners.qml" }
    Panel { name: "extras"; file: "settings/Settings.qml" }
    Panel { name: "extras"; file: "desktopMenu/DesktopMenu.qml" }
    Panel { name: "extras"; file: "dropover/DropShelfPanel.qml"; extraCondition: GlobalStates.dropShelfOpen }
    Panel { name: "extras"; file: "frame/ScreenFrame.qml" }

    // flag -> [panel that answers it, Ryoku route used otherwise]
    readonly property var routes: ({
        "overviewOpen": ["overview", "launcher"],
        "sessionOpen": ["session", "power"],
        "wallpaperSelectorOpen": ["wallpaperSelector", "wallpaper-picker"],
        "sidebarRightOpen": ["sidebar", "sidebar-left"],
        "sidebarLeftOpen": ["extras", "ask"],
        "settingsOpen": ["extras", "hub:subshell-settings"],
        "regionSelectorOpen": ["", "screenshot"],
        "screenTranslatorOpen": ["", "screenshot"],
        "mediaControlsOpen": ["extras", ""],
        "overlayOpen": ["extras", ""],
        "oskOpen": ["extras", ""],
        "equalizerOpen": ["", ""]
    })

    function bridge(flag) {
        if (root.writing || GlobalStates[flag] !== true)
            return;
        const route = root.routes[flag];
        if (route[0] !== "" && root.loaded(route[0]))
            return;
        root.set(flag, false);
        if (route[1].startsWith("hub:"))
            Bus.run("hub open " + route[1].slice(4));
        else if (route[1] !== "")
            Ryoku.ShellState.requestSurfaceActive(route[1], Wm.focusedOutput);
    }

    Connections {
        target: GlobalStates
        function onOverviewOpenChanged() { root.bridge("overviewOpen"); }
        function onSessionOpenChanged() { root.bridge("sessionOpen"); }
        function onWallpaperSelectorOpenChanged() { root.bridge("wallpaperSelectorOpen"); }
        function onSidebarRightOpenChanged() { root.bridge("sidebarRightOpen"); }
        function onSidebarLeftOpenChanged() { root.bridge("sidebarLeftOpen"); }
        function onSettingsOpenChanged() { root.bridge("settingsOpen"); }
        function onRegionSelectorOpenChanged() { root.bridge("regionSelectorOpen"); }
        function onScreenTranslatorOpenChanged() { root.bridge("screenTranslatorOpen"); }
        function onMediaControlsOpenChanged() { root.bridge("mediaControlsOpen"); }
        function onOverlayOpenChanged() { root.bridge("overlayOpen"); }
        function onOskOpenChanged() { root.bridge("oskOpen"); }
        function onEqualizerOpenChanged() { root.bridge("equalizerOpen"); }
        // Locking is Ryoku's lock process; the item's lock surface draws inside it.
        function onScreenLockedChanged() {
            if (root.writing || !GlobalStates.screenLocked)
                return;
            root.set("screenLocked", false);
            Bus.run("lock");
        }
    }
}

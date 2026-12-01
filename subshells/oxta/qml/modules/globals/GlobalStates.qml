pragma Singleton
pragma ComponentBehavior: Bound
import QtQuick
import Quickshell
import shell.services as Ryoku
import Ryoku.Ui.Singletons as RyokuUi
import "../services"
import "../../config"

// Ryoku adapter for Ambxst's GlobalStates. The public state is upstream's;
// what it drove through the ambxst daemon now hands off to Ryoku:
// - tiling layouts are the focused workspace's layout through Wm;
// - the avatar picker opens Hub (Ryoku owns ~/.face.icon) instead of zenity;
// - the screenshot, recording and mirror tool flags start Ryoku Capture,
//   Recorder and Camera rather than Ambxst's own windows;
// - the assistant opens Ryoku Ask;
// - theme, shell and compositor edit snapshots are bookkeeping only, because
//   Hub writes each setting as it changes.
Singleton {
    id: root

    property var wallpaperManager: OxtaWallpapers
    property string avatarCacheBuster: ""

    // Broadcast to every BarContent instance: flip the pinned state.
    signal barPinToggled()

    function pickUserAvatar() {
        RyokuUi.Bus.run("hub open");
    }

    // ═══════════════════════════════════════════════════════════════
    // COMPOSITOR LAYOUT STATE (the focused workspace's layout, via Wm)
    // ═══════════════════════════════════════════════════════════════
    readonly property string compositorLayout: AxctlService.focusedWorkspace ? AxctlService.focusedWorkspace.layout : ""
    readonly property bool compositorLayoutReady: RyokuUi.Wm.ready
    readonly property var fallbackLayouts: ["dwindle", "master", "scrolling", "monocle"]
    // Only providers that switch tiling layouts per workspace offer a choice.
    readonly property var availableLayouts: RyokuUi.Wm.caps.tiledLayout === true
        ? root.fallbackLayouts
        : (root.compositorLayout ? [root.compositorLayout] : [])
    readonly property string mangoDefaultLayout: ""
    readonly property var mangoWorkspaceLayouts: ({})
    readonly property bool mangoLayoutStateReady: false

    function setCompositorLayout(layout) {
        if (!availableLayouts.includes(layout))
            return;
        const workspace = AxctlService.focusedWorkspace;
        if (!workspace) {
            console.warn("GlobalStates: no focused workspace for layout", layout);
            return;
        }
        RyokuUi.Wm.setWorkspaceLayout(workspace.identity, layout);
    }

    function cycleCompositorLayout() {
        if (availableLayouts.length === 0)
            return;
        const currentIndex = availableLayouts.indexOf(compositorLayout);
        setCompositorLayout(availableLayouts[(currentIndex + 1) % availableLayouts.length]);
    }

    // Persistent launcher state across monitors
    property string launcherSearchText: ""
    property int launcherSelectedIndex: -1
    property int launcherCurrentTab: 0

    function clearLauncherState() {
        launcherSearchText = "";
        launcherSelectedIndex = -1;
    }

    // Persistent dashboard state across monitors  
    property int dashboardCurrentTab: 0
    
    // Widgets tab internal state (for prefix-based tabs)
    // 0=launcher, 1=clipboard, 2=emoji, 3=tmux, 4=wallpapers
    property int widgetsTabCurrentIndex: 0

    // Persistent wallpaper navigation state
    property int wallpaperSelectedIndex: -1

    // Bumped to re-align video wallpapers across screens (seek to 0)
    property int videoSyncTick: 0

    // Per-screen Wallpaper instances (screen name -> instance)
    property var screenWallpapers: ({})

    function wallpaperForScreen(name) {
        return (screenWallpapers && screenWallpapers[name]) || wallpaperManager || null;
    }

    function clearWallpaperState() {
        wallpaperSelectedIndex = -1;
    }

    function getNotchOpen(screenName) {
        let visibilities = Visibilities.getForScreen(screenName);
        return visibilities.launcher || visibilities.dashboard || visibilities.overview || visibilities.presets;
    }

    function getActiveLauncher() {
        let active = Visibilities.getForActive();
        return active ? active.launcher : false;
    }

    function getActiveDashboard() {
        let active = Visibilities.getForActive();
        return active ? active.dashboard : false;
    }

    function getActiveOverview() {
        let active = Visibilities.getForActive();
        return active ? active.overview : false;
    }

    function getActivePresets() {
        let active = Visibilities.getForActive();
        return active ? active.presets : false;
    }

    function getActiveNotchOpen() {
        let active = Visibilities.getForActive();
        return active ? (active.launcher || active.dashboard || active.overview) : false;
    }

    // Legacy properties for backward compatibility - use active screen
    readonly property bool notchOpen: getActiveNotchOpen()
    readonly property bool overviewOpen: getActiveOverview()
    readonly property bool presetsOpen: getActivePresets()
    readonly property bool launcherOpen: getActiveLauncher()
    readonly property bool dashboardOpen: getActiveDashboard()

    // Lockscreen state
    property bool lockscreenVisible: false

    // OSD state
    property bool osdVisible: false
    property string osdIndicator: "volume" // volume, mic, brightness

    // Screenshot Tool state
    property bool screenshotToolVisible: false
    // property string screenshotToolMode: "normal" // DEPRECATED
    property string screenshotCaptureMode: "region" // region, window, screen
    
    // Global selection state for synchronization
    property int screenshotSelectionX: 0
    property int screenshotSelectionY: 0
    property int screenshotSelectionW: 0
    property int screenshotSelectionH: 0

    // Screen Record Tool state
    property bool screenRecordToolVisible: false

    // Mirror Tool state
    property bool mirrorWindowVisible: false

    // Settings Window state
    property bool settingsWindowVisible: false
    property int settingsTargetWorkspaceId: 0
    property string settingsTargetScreenName: ""


    // ═══════════════════════════════════════════════════════════════
    // TOOLS: Ryoku Capture, Recorder and Camera own the windows
    // ═══════════════════════════════════════════════════════════════
    onScreenshotToolVisibleChanged: {
        if (!screenshotToolVisible)
            return;
        Screenshot.handOff(screenshotCaptureMode);
        screenshotToolVisible = false;
    }

    onScreenRecordToolVisibleChanged: {
        if (!screenRecordToolVisible)
            return;
        ScreenRecorder.handOff();
        screenRecordToolVisible = false;
    }

    onMirrorWindowVisibleChanged: {
        if (mirrorWindowVisible !== Ryoku.Camera.active)
            Ryoku.Camera.toggle();
    }

    property Connections cameraWatcher: Connections {
        target: Ryoku.Camera
        function onActiveChanged() { root.mirrorWindowVisible = Ryoku.Camera.active; }
    }

    // Settings open in Hub.
    onSettingsWindowVisibleChanged: {
        if (!settingsWindowVisible)
            return;
        RyokuUi.Bus.run("hub open");
        settingsWindowVisible = false;
    }

    // Edit snapshots: Hub writes each setting as it changes, so there is
    // nothing to apply or roll back; the flags keep upstream's API.
    property bool themeHasChanges: false
    property var themeSnapshot: null
    function markThemeChanged() { themeHasChanges = true; }
    function applyThemeChanges() { themeHasChanges = false; themeSnapshot = null; }
    function discardThemeChanges() { themeHasChanges = false; themeSnapshot = null; }

    property bool shellHasChanges: false
    property var shellSnapshot: null
    function markShellChanged() { shellHasChanges = true; }
    function applyShellChanges() { shellHasChanges = false; shellSnapshot = null; }
    function discardShellChanges() { shellHasChanges = false; shellSnapshot = null; }

    property bool compositorHasChanges: false
    property var compositorSnapshot: null
    function markCompositorChanged() { compositorHasChanges = true; }
    function applyCompositorChanges() { compositorHasChanges = false; compositorSnapshot = null; }
    function discardCompositorChanges() { compositorHasChanges = false; compositorSnapshot = null; }

    // ═══════════════════════════════════════════════════════════════
    // ASSISTANT: Ryoku Ask
    // ═══════════════════════════════════════════════════════════════
    readonly property bool assistantVisible: false
    readonly property bool assistantPinned: false
    readonly property int assistantWidth: 400
    readonly property string assistantPosition: "right"
    readonly property string assistantScreenName: ""

    signal assistantFocusRequested(bool wasAlreadyOpen)

    function toggleAssistant() {
        Ryoku.ShellState.requestSurfaceActive("ask", AxctlService.focusedMonitor ? AxctlService.focusedMonitor.name : "");
    }

    function hideAssistant() {
        Ryoku.ShellState.closeSurface("ask", AxctlService.focusedMonitor ? AxctlService.focusedMonitor.name : "");
    }

    property int settingsCurrentTab: 0
}

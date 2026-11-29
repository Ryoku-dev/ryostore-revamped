import gokko
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.UPower
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import Quickshell.Services.Notifications
import shell.services as Shell
import shell.barkit as BarKit
import "../lib/EmojiData.js" as EmojiData
import "../lib/I18n.js" as I18n
import "../lib/Fonts.js" as Fonts
import gokko as MacParts

Scope {
    MacParts.WmBridge { id: macWm }

    id: root
    readonly property var refWifiAfter: wifiAfter
    readonly property var refPanelPal: panelPal
    readonly property var refPal: pal
    readonly property var refNotifToasts: notifToasts
    readonly property var refNotifHist: notifHist
    readonly property var refMacWm: macWm
    readonly property var refClock: clock
    readonly property var refCcPal: ccPal
    readonly property var refBpal: bpal

    // shared helpers from shell.qml (window geometry poller, wallpaper lookup)
    property var hub: null
    // The bar normally gets the native-backdrop capability through MacRoot's shared hub. The launcher runs independently,
    // so fall back to its own WM provider when no hub is supplied (notably for Niri's output screencopy).
    readonly property bool nativeBackdrop: root.hub ? !!root.hub.nativeBackdrop : macWm.provider === "niri"
    // true while a screen recording / screen share runs: the glass's live window captures sit out (see shell.qml: hub.captureQuiet)
    readonly property bool captureQuiet: hub ? hub.captureQuiet : recording
    // windows opening / closing: the glass's live captures pause (it keeps its last frame; the source stays attached) - see shell.qml: hub.glassHold
    readonly property bool captureHeld: hub ? hub.glassHold : false

    // ───────────── CONFIG (all persisted to settings.json) ─────────────
    // launcherOnly is true only when this component is hosted by the separate RyoStore app launcher.
    // That instance reuses the Spotlight UI/shaders and Gokko's settings, without displaying a second bar.
    readonly property bool barActive: !!(hub && hub.barActive)
    readonly property bool launcherOnly: !barActive
    // every part of the shell can be switched off on its own (the installer's feature picker writes these too)
    property bool barEnabled: true           // the menu bar strip itself
    property bool spotlightEnabled: true     // persisted for compatibility; the embedded panel is no longer shown in Gokko's bar
    property bool ccEnabled: true            // Control Center
    property string ccStyle: "tiles"         // tiles = every control its own glass | macos = one frosted panel behind them
    property bool notificationsEnabled: true // banners + Notification Center (off = no D-Bus daemon at all, so mako/dunst can take over)
    property bool clockAppEnabled: true      // the Clock app (alarms and timers still ring while it is on)
    readonly property bool barLayerNeeded: barEnabled || ccEnabled || notificationsEnabled
    property bool darkMode: true             // the resolved look (true = dark); follows appearanceMode
    property string appearanceMode: "dark"   // light | dark | auto (auto = light by day, dark by night)
    readonly property bool panelDarkMode: darkMode   // Spotlight and the top bar menus follow the one Light / Dark / Auto setting
    property color accent: "#0A84FF"
    // The UI font is Open Runde (bundled in assets/fonts, loaded by shell.qml). Settings that still say Inter move over to it.
    property string fontFamily: "Open Runde"
    readonly property string boldFontFamily: hub && hub.boldFontFamily ? hub.boldFontFamily : "Open Runde Semibold"
    // Open Runde: bold text uses its Semibold face; another selected font keeps its own family (and real bold weight)
    function fontForWeight(weight, regularFamily) { return (Number(weight) >= Font.DemiBold && regularFamily === "Open Runde") ? boldFontFamily : regularFamily; }
    onFontFamilyChanged: if (fontFamily.indexOf("Inter") === 0) fontFamily = "Open Runde"
    property int barHeight: 28
    // The bar changed size: tiled windows move, so everything that captures the wallpaper / apps behind the bar and its popovers
    // (window geometry, the live backdrop, the screen snapshot, the measured tone behind panels) is refreshed once Hyprland has settled.
    signal barRelayout()
    onBarHeightChanged: { if (settingsReady) barRelayoutT.restart(); }
    Timer {
        id: barRelayoutT; interval: 180
        property int pass: 0
        onTriggered: {
            if (root.hub && root.hub.kickGeo) root.hub.kickGeo();
            root.barRelayout();
            pass++;
            if (pass < 2) restart(); else pass = 0;      // a second pass ~0.5 s later, after the windows finished re-tiling
        }
    }
    property string barLogoMode: hub ? "auto" : "arch"       // "arch", "apple", or "custom"
    property string barCustomLogoPath: ""     // absolute path, ~/path, or file URL for the custom menu-bar logo
    // Distro identity comes from os-release, not a hard-coded Arch glyph.
    property string distroId: "linux"
    FileView {
        path: "/etc/os-release"
        blockLoading: true
        printErrors: false
        onLoaded: {
            const match = text().match(/(?:^|\n)ID=\"?([^\"\n]+)\"?/);
            if (match) root.distroId = match[1].trim().toLowerCase();
        }
    }
    readonly property string effectiveLogoMode: barLogoMode === "auto" ? "distro" : barLogoMode
    // NixOS "auto" uses the bundled nixos-logo-*.svg (like the apple logo) instead of the icon-theme snowflake.
    readonly property bool useNixosLogo: effectiveLogoMode === "distro" && distroId === "nixos"
    readonly property string distroIcon: distroId === "nixos" ? "nix-snowflake"
        : distroId === "fedora" ? "fedora-logo-icon"
        : distroId === "void" ? "void-logo" : distroId === "arch" ? "archlinux-logo" : "distributor-logo"
    readonly property string distroFallback: distroId === "nixos" ? "❄"
        : distroId === "fedora" ? "f" : distroId === "void" ? "V" : distroId === "arch" ? "A" : "◆"
    // The bar-size slider scales its widget groups while the left/right groups stay pinned to their corners.
    readonly property real barWidgetScale: Math.max(0.6, Math.min(1.55, barHeight / 28))
    // popovers and the Control Center scale with the same slider (smaller bar -> smaller panels, down to 70 %)
    readonly property real barPopupScale: Math.max(0.7, Math.min(1.25, 1 + (barHeight - 28) / 60))
    property real glassOpacity: 0.42
    property string barStyle: "liquid"        // "liquid" = Apple Liquid Glass popovers, "blur" = flat translucent
    property real glassRim: 0.45
    property real glassGrain: 0.015
    property real glassLiquid: 1.0
    property real glassBlur: 5
    // ── Keyboard / Mouse / Trackpad (Settings): applied live to Hyprland with `hyprctl eval`, remembered here ──
    property int kbRepeatRate: 35
    property int kbRepeatDelay: 250
    property real mouseSens: 0
    property bool mouseNatural: false
    property bool tpNatural: true
    property bool tpTap: true
    property bool tpDwt: true
    property real tpScroll: 0.7
    readonly property string inputSig: [kbRepeatRate, kbRepeatDelay, mouseSens, mouseNatural, tpNatural, tpTap, tpDwt, tpScroll].join("|")
    onInputSigChanged: if (settingsReady && barActive) inputApplyT.restart()
    Timer { id: inputApplyT; interval: 150; onTriggered: root.applyInput() }
    function applyInput() {
        if (!barActive || macWm.provider !== "hyprland") return;
        function b(v) { return v ? "true" : "false"; }
        Quickshell.execDetached(["hyprctl", "eval", "hl.config({ input = { repeat_rate = " + Math.round(kbRepeatRate) + ", repeat_delay = " + Math.round(kbRepeatDelay)
            + ", sensitivity = " + mouseSens.toFixed(2) + ", natural_scroll = " + b(mouseNatural)
            + ", touchpad = { natural_scroll = " + b(tpNatural) + ", tap_to_click = " + b(tpTap) + ", disable_while_typing = " + b(tpDwt)
            + ", scroll_factor = " + tpScroll.toFixed(2) + " } } })"]);
    }
    // measure brightness behind a screen rect (logical coords): one tiny grim grab, mean luminance
    function measureTone(sx, sy, sw, sh) {
        if (!autoContrast || toneProc.running) return;
        // perceived brightness of the sRGB means (a "gray" conversion in ImageMagick is linear-light and reads mid-tones far too dark)
        toneProc.command = ["sh", "-c", "grim -s 0.08 -g \"$1,$2 $3x$4\" - 2>/dev/null | magick - -format '%[fx:0.299*mean.r+0.587*mean.g+0.114*mean.b]' info: 2>/dev/null",
                            "sh", String(Math.round(sx)), String(Math.round(sy)), String(Math.max(8, Math.round(sw))), String(Math.max(8, Math.round(sh)))];
        toneProc.running = true;
    }
    Process {
        id: toneProc
        stdout: StdioCollector {
            onStreamFinished: {
                var v = parseFloat(text);
                if (isNaN(v)) return;
                // Only change anything when the normal text would NOT be readable. v is perceived (gamma) brightness of
                // what's behind; turn it into relative luminance, put the panel's own tint over it, and test the WCAG
                // contrast of the normal text colour. Below 3:1 → flip to the other style; otherwise keep the user's.
                var L = Math.pow(Math.max(0, Math.min(1, v)), 2.2);
                var tint = Math.min(0.6, root.glassOpacity * 0.55 + 0.05);
                if (root.darkMode) {
                    var effD = L * (1 - tint) + 0.004 * tint;                 // dark glass tint
                    root.bgTone = (1.05 / (effD + 0.05)) < 3 ? 1 : 0;        // white text unreadable → dark text
                } else {
                    var effL = L * (1 - tint) + 1.0 * tint;                   // light glass tint
                    root.bgTone = ((effL + 0.05) / 0.062) < 3 ? -1 : 0;       // dark text unreadable → white text
                }
            }
        }
    }
    // ── bar text colour: measure what is behind the bar strip (wallpaper + windows + the bar's own glass) ──
    // Hysteresis around mid grey (the point where white and dark text read equally well), so the text never flickers.
    function measureBar() {
        if (!autoContrast || !barEnabled || barToneProc.running) return;
        var sc = Quickshell.screens && Quickshell.screens.length ? Quickshell.screens[0] : null;
        if (!sc) return;
        barToneProc.command = ["sh", "-c", "grim -s 0.25 -g \"$1,$2 $3x$4\" - 2>/dev/null | magick - -format '%[fx:0.299*mean.r+0.587*mean.g+0.114*mean.b]' info: 2>/dev/null",
                               "sh", String(Math.round(sc.x)), String(Math.round(sc.y)), String(Math.max(8, Math.round(sc.width))), String(Math.max(8, Math.round(barHeight)))];
        barToneProc.running = true;
    }
    Timer { id: barToneT; interval: 350; onTriggered: root.measureBar() }          // debounce: after a resize / wallpaper / window change settles
    Timer { interval: 2500; repeat: true; running: root.barActive && (root.autoContrast && root.barEnabled && !root.gaming); onTriggered: root.measureBar() }
    Connections {
        target: root
        function onBarHeightChanged() { barToneT.restart(); }
        function onDarkModeChanged() { barToneT.restart(); }
        function onBarEnabledChanged() { if (root.barEnabled) barToneT.restart(); }
        function onWallpaperAccentChanged() { barToneT.restart(); }
        function onGlassClientsChanged() { barToneT.restart(); }
        function onAutoContrastChanged() { if (root.autoContrast) barToneT.restart(); else { root.barTone = 0; root.bgTone = 0; } }
    }
    Process {
        id: barToneProc
        stdout: StdioCollector {
            onStreamFinished: {
                var v = parseFloat(text);
                if (isNaN(v)) return;
                if (v > 0.56) root.barTone = 1;
                else if (v < 0.44) root.barTone = -1;
                else if (root.barTone === 0) root.barTone = root.darkMode ? -1 : 1;
            }
        }
    }
    property bool lockArtBackground: true     // lock screen: blurred album art as the background while the cover is enlarged
    // lock screen clock (Settings → Lock Screen → Clock); MacLock reads these when it starts
    property string lockClockStyle: "glass"   // preset last picked: glass | classic | serif | liquid | thin | custom
    property string lockClockFont: "rounded"   // rounded | serif | inter
    property int lockClockWeight: 680
    property string lockClockMaterial: "glass"   // solid (Apple's vibrancy) | glass (Liquid Glass)
    property real lockClockIntensity: 0.6        // solid: how bright / opaque; glass: clear (0) … frosted (1)
    property string lockClockTint: "#FFFFFF"
    property string lockClockDate: "long"        // long ("Friday, October 16") | short ("Fri Oct 16")
    readonly property var lockClockPresets: ({
        glass:   { f: "rounded",   w: 680, m: "glass", i: 0.6,  d: "long" },
        classic: { f: "rounded",   w: 600, m: "solid", i: 0.8,  d: "long" },
        serif:   { f: "serif",     w: 560, m: "solid", i: 0.85, d: "short" },
        liquid:  { f: "rounded",   w: 560, m: "glass", i: 0.12, d: "short" },
        thin:    { f: "rounded",   w: 200, m: "solid", i: 0.6,  d: "short" }
    })
    // the Condensed font is gone: saved settings that still name it move to Rounded
    onLockClockFontChanged: if (lockClockFont === "condensed") Qt.callLater(function () { lockClockFont = "rounded"; })
    // settings saved before Solid / Glass existed: move them over (presets keep their name, the rest map across)
    onLockClockMaterialChanged: Qt.callLater(function () {
        if (lockClockMaterial !== "frosted" && lockClockMaterial !== "liquid") return;
        if (lockClockPresets[lockClockStyle]) { applyLockClockPreset(lockClockStyle); return; }
        lockClockIntensity = lockClockMaterial === "liquid" ? 0.12 : 0.6;
        lockClockMaterial = "glass";
    })
    function applyLockClockPreset(name) {
        var p = lockClockPresets[name]; if (!p) return;
        lockClockFont = p.f; lockClockWeight = p.w; lockClockMaterial = p.m; lockClockIntensity = p.i; lockClockDate = p.d;
        lockClockStyle = name;
    }
    property bool uiSounds: true              // Apple-style UI sounds (volume pop, notification, screenshot, charger, lock)
    property bool gamingMode: false           // Game Mode switched on by hand
    property bool gamingAuto: true            // Game Mode turns itself on while a game is fullscreen
    property bool gamingAutoActive: false
    readonly property bool gaming: gamingMode || gamingAutoActive
    property bool ccMigGame: false            // one-time: add the Game Mode tile to an existing Control Center layout
    property bool barGlass: true              // the bar strip itself is Liquid Glass (needs barStyle "liquid")
    property real barBgOpacity: 0.10          // fill of the separate "macbarbg" layer (0 = layer hidden). Must stay above the layerrule's ignore_alpha (0.05) for Hyprland to blur it
    property bool glassRealtime: false        // live-capture every window all the time; off by default now that popovers refract a screen snapshot       // keep every window capture live all the time (no wallpaper-first delay when a popover opens)
    // Animated wallpaper inside the Liquid Glass (bar, Dock, widgets, Settings): OFF by default. Off = no video decoder exists at all and the
    // glass refracts a still frame of the wallpaper (the wallpaper itself still plays through mpvpaper). On = the glass plays a small
    // low-resolution copy (see glassVideo) so it stays cheap.
    property bool liveWallGlass: false
    property bool glassDebug: false
    property string wallpaperPath: ""
    property bool use24h: true
    property string language: "auto"        // "auto" = the system language, or a code with a table in lang/
    onLanguageChanged: Qt.uiLanguage = language === "auto" ? "" : language
    property bool showDate: true
    property bool showSeconds: false
    property bool showBatteryPercent: true
    property bool showTray: true
    property bool showSearch: true
    property bool weekStartsMonday: false
    property string terminal: "kitty"
    property string launcher: ""              // "" = built-in Spotlight; set a command (rofi, fuzzel, ...) to use an external launcher instead
    property string filesCmd: "xdg-open \"$HOME\""
    property string clipboardCmd: "cliphist list | (fuzzel --dmenu || wofi --dmenu || rofi -dmenu) | cliphist decode | wl-copy"
    property bool clipHistory: true           // keep a clipboard history for Spotlight → Clipboard (needs wl-clipboard + cliphist)
    property bool clipAutoPaste: true         // after picking a clipboard entry / emoji, paste it into the focused app
    property string screenshotDir: ""         // where screenshots are saved ("" = ~/Pictures/Screenshots)
    property bool screenshotSave: true        // save the PNG to screenshotDir
    property bool screenshotClipboard: true   // also copy it to the clipboard
    property bool screenshotNotify: true      // "Screenshot saved" notification
    readonly property int nightTemp: Shell.Nightlight.temperature
    // Control Center: ids of the enabled controls, in order (edit with Control Center → Edit Controls)
    property var ccControls: ["wifi", "nowplaying", "bluetooth", "airplane", "focus", "record", "nightshift", "keepawake", "display", "sound"]
    property bool ccMigRec: false              // one-time: add the Screen Recording tile to an existing Control Center layout
    property bool recording: false
    property int recSecs: 0
    property var otherConnections: []
    property string keyboardLayout: "EN"      // two-letter label shown in the bar
    property var kbLayouts: []                // configured layouts of the main keyboard: [{ code, name }]
    property int kbIndex: 0                   // index of the active one
    property string kbMain: ""                // name of the main keyboard (Hyprland)
    property string recordFile: ""

    readonly property var settingKeys: ["barEnabled", "darkMode", "appearanceMode", "accent", "fontFamily", "barHeight", "glassOpacity",
        "barStyle", "barGlass", "glassRim", "glassGrain", "glassLiquid", "glassBlur", "barBgOpacity", "glassRealtime", "liveWallGlass", "glassDebug", "wallpaperPath", "use24h", "language", "showDate",
        "showSeconds", "showBatteryPercent", "showTray", "showSearch",
        "spotlightEnabled", "ccEnabled", "notificationsEnabled", "clockAppEnabled", "ccStyle", "barLogoMode", "barCustomLogoPath", "barWidgets", "weekStartsMonday", "terminal", "launcher",
        "filesCmd", "clipboardCmd", "clipHistory", "clipAutoPaste", "screenshotDir", "screenshotSave", "screenshotClipboard", "screenshotNotify", "ccControls", "ccMigRec", "wallpaperDir", "wallpaperFavs", "wallpaperCmd", "wallpaperVideo", "wpRestorePath", "uiSounds", "gamingMode", "gamingAuto", "ccMigGame", "lockArtBackground",
        "lockClockStyle", "switcherStyle", "lockClockFont", "lockClockWeight", "lockClockMaterial", "lockClockIntensity", "lockClockTint", "lockClockDate", "autoContrast", "wallpaperAppearance", "wpPairLight", "wpPairDark",
        "notifDnd", "dnd", "keepAwake",
        "kbRepeatRate", "kbRepeatDelay", "mouseSens", "mouseNatural", "tpNatural", "tpTap", "tpDwt", "tpScroll"]
    // Optional bar widgets; tray and Spotlight use their existing showTray/showSearch settings.
    property var barWidgets: ["appleMenu", "appMenus", "workspaces", "volume", "keyboard", "notifications", "wifi", "bluetooth", "privacy", "controlCenter", "clock"]
    function barWidgetEnabled(id) { return barWidgets.indexOf(id) >= 0; }
    function resolvedBarLogoUrl() {
        var p = String(barCustomLogoPath || "").trim();
        if (p === "") return "";
        if (p.indexOf("://") >= 0) return p;
        var home = Quickshell.env("HOME") || "";
        if (p === "~") p = home;
        else if (p.indexOf("~/") === 0) p = home + p.substring(1);
        else if (p.charAt(0) !== "/") p = home + "/" + p;
        return "file://" + encodeURI(p).replace(/#/g, "%23").replace(/\?/g, "%3F");
    }
    readonly property string barCustomLogoUrl: resolvedBarLogoUrl()
    function setBarWidget(id, enabled) {
        var next = [];
        for (var i = 0; i < barWidgets.length; i++) if (barWidgets[i] !== id) next.push(barWidgets[i]);
        if (enabled) next.push(id);
        barWidgets = next;
    }
    readonly property var accentChoices: [
        { name: "Blue", c: "#0a84ff" }, { name: "Purple", c: "#bf5af2" }, { name: "Pink", c: "#ff375f" },
        { name: "Red", c: "#ff453a" }, { name: "Orange", c: "#ff9f0a" }, { name: "Yellow", c: "#ffd60a" },
        { name: "Green", c: "#30d158" }, { name: "Graphite", c: "#8e8e93" }
    ]

    // ═════════════ CONTROL CENTER LAYOUT ═════════════
    // The Control Center is a 4-column grid. Every control has a size in grid cells; the enabled ones are packed
    // first-fit in the order of `ccControls`, so dragging a control onto another one simply reorders the list.
    readonly property var ccCatalog: [
        { id: "wifi",       label: I18n.tr("Wi-Fi"),         glyph: "wifi",       w: 2, h: 1 },
        { id: "bluetooth",  label: I18n.tr("Bluetooth"),     glyph: "bluetooth",  w: 2, h: 1 },
        { id: "airplane",   label: I18n.tr("Airplane Mode"), glyph: "airplane",   w: 1, h: 1 },
        { id: "focus",      label: I18n.tr("Focus"),         glyph: "moon",       w: 2, h: 1 },
        { id: "nightshift", label: I18n.tr("Night Shift"),   glyph: "nightshift", w: 1, h: 1 },
        { id: "keepawake",  label: I18n.tr("Keep Awake"),    glyph: "coffee",     w: 1, h: 1 },
        { id: "darkmode",   label: I18n.tr("Dark Mode"),     glyph: "contrast",   w: 1, h: 1 },
        { id: "gaming",     label: I18n.tr("Game Mode"),     glyph: "gamepad",    w: 2, h: 1 },
        { id: "record",     label: I18n.tr("Screen Recording"), glyph: "record",  w: 2, h: 1 },
        { id: "nowplaying", label: I18n.tr("Now Playing"),   glyph: "note",       w: 2, h: 2 },
        { id: "display",    label: I18n.tr("Display"),       glyph: "sun",        w: 4, h: 1 },
        { id: "sound",      label: I18n.tr("Sound"),         glyph: "speaker",    w: 4, h: 1 }
    ]
    readonly property var ccDefault: ["wifi", "nowplaying", "bluetooth", "airplane", "focus", "record", "nightshift", "keepawake", "display", "sound"]
    function ccDef(id) {
        for (var i = 0; i < ccCatalog.length; i++) if (ccCatalog[i].id === id) return ccCatalog[i];
        return null;
    }
    function ccLayout(ids) {
        var cols = 4, occ = [], out = [], seen = {}, rows = 0;
        function isFree(r, c, w, h) {
            for (var y = r; y < r + h; y++) for (var x = c; x < c + w; x++) if (occ[y] && occ[y][x]) return false;
            return true;
        }
        function mark(r, c, w, h) {
            for (var y = r; y < r + h; y++) { if (!occ[y]) occ[y] = []; for (var x = c; x < c + w; x++) occ[y][x] = true; }
        }
        for (var i = 0; i < ids.length; i++) {
            var d = ccDef(ids[i]);
            if (!d || seen[d.id]) continue;
            seen[d.id] = true;
            var placed = false;
            for (var r = 0; !placed; r++) {
                for (var c = 0; c + d.w <= cols; c++) {
                    if (isFree(r, c, d.w, d.h)) {
                        mark(r, c, d.w, d.h);
                        out.push({ id: d.id, col: c, row: r, w: d.w, h: d.h });
                        rows = Math.max(rows, r + d.h);
                        placed = true;
                        break;
                    }
                }
            }
        }
        // pixel layout: tiles sit ccGap apart; the two slider tiles (Display, Sound) keep the wider ccSliderGap around them
        var sliderRow = [], ys = [];
        for (var k = 0; k < out.length; k++) {
            if (out[k].id === "display" || out[k].id === "sound")
                for (var rr = out[k].row; rr < out[k].row + out[k].h; rr++) sliderRow[rr] = true;
        }
        for (var r2 = 0; r2 < rows; r2++)
            ys[r2] = r2 === 0 ? 0 : ys[r2 - 1] + ccCellH + ((sliderRow[r2] || sliderRow[r2 - 1]) ? ccSliderGap : ccGap);
        for (var m = 0; m < out.length; m++) {
            out[m].y = ys[out[m].row];
            out[m].hpx = ys[out[m].row + out[m].h - 1] + ccCellH - ys[out[m].row];
        }
        return { items: out, rows: rows, total: rows > 0 ? ys[rows - 1] + ccCellH : 0 };
    }
    readonly property real ccCellH: 66
    readonly property real ccGap: 6
    readonly property real ccSliderGap: 10
    readonly property var ccPlan: ccLayout(ccControls)
    function ccAdd(id) {
        if (ccControls.indexOf(id) < 0) ccControls = ccControls.concat([id]);
    }
    function ccRemove(id) {
        ccControls = ccControls.filter(function (x) { return x !== id; });
    }
    // dropped control `id` with the pointer at (px, py) in grid coordinates: it takes the slot of the nearest control
    function ccDrop(id, px, py, cw, ch, gridH) {
        var order = ccControls.slice(), from = order.indexOf(id);
        if (from < 0) return;
        var to = -1, best = 1e18, it = ccPlan.items;
        for (var i = 0; i < it.length; i++) {
            if (it[i].id === id) continue;
            var o = it[i];
            var cx = o.col * (cw + ccGap) + (o.w * cw + (o.w - 1) * ccGap) / 2;
            var cy = o.y + o.hpx / 2;
            var dd = (cx - px) * (cx - px) + (cy - py) * (cy - py);
            if (dd < best) { best = dd; to = order.indexOf(o.id); }
        }
        if (py > gridH + ccSliderGap) to = order.length - 1;
        if (to < 0 || to === from) return;
        order.splice(from, 1);
        order.splice(to, 0, id);
        ccControls = order;
    }

    readonly property string configDir: Quickshell.env("HOME") + "/.config/macbar"
    readonly property string dockConfigDir: Quickshell.env("HOME") + "/.config/macdock"
    readonly property int popRoom: 900

    function sh(cmd) { Quickshell.execDetached(["sh", "-c", cmd]); }
    // Log out of Hyprland. 0.55+ (Lua) takes a Lua expression; UWSM sessions are stopped through uwsm so the session ends cleanly.
    // Lock Screen: starts MacLock via IPC helper; does nothing if already locked
    // The Ryoku daemon owns session termination and the fail-closed lock path.
    function lockScreen() { Shell.SessionActions.run("lock") }
    function sleepMachine() { Shell.SessionActions.run("suspend") }
    function logOut() { Shell.SessionActions.run("logout") }

    // ═════════════ PALETTE ═════════════
    // Auto contrast: what's behind an opening panel is measured (bgTone: 1 bright, -1 dark, 0 unknown) and the panel
    // switches to dark text / light glass on bright backgrounds and the reverse on dark ones; colours cross-fade.
    property bool autoContrast: true
    property int bgTone: 0
    // System look (Settings → Appearance: Light / Dark / Auto): every panel follows it, like a normal OS, the Control Center
    // included (ccDark / ccPal are now just aliases of it, no longer measured from what is behind the panel).
    readonly property bool effDark: darkMode
    property real dk: effDark ? 1 : 0
    Behavior on dk { NumberAnimation { duration: 360; easing.type: Easing.OutCubic } }
    function mixc(l, d) { return Qt.rgba(l.r + (d.r - l.r) * dk, l.g + (d.g - l.g) * dk, l.b + (d.b - l.b) * dk, l.a + (d.a - l.a) * dk); }
    // ── Dynamic text colour (top bar, menus / popovers, Spotlight) ──
    // The bar is clear glass over the wallpaper and the windows, so its text follows what is measured BEHIND it (barTone) and flips
    // light/dark by itself. Menus and Spotlight keep their glass tint but flip their text when the measured backdrop would make the
    // normal colour unreadable (bgTone). Colours cross-fade (ptk / btk: 1 = white text, 0 = dark text).
    property int barTone: 0                   // measured behind the bar strip: 1 bright, -1 dark, 0 not measured yet
    readonly property bool barTextDark: barTone === 1 ? true : (barTone === -1 ? false : !darkMode)
    property real btk: barTextDark ? 0 : 1
    Behavior on btk { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
    function mixb(l, d) { return Qt.rgba(l.r + (d.r - l.r) * btk, l.g + (d.g - l.g) * btk, l.b + (d.b - l.b) * btk, l.a + (d.a - l.a) * btk); }
    readonly property bool panelTextDark: darkMode ? (bgTone === 1) : (bgTone !== -1)
    property real ptk: panelTextDark ? 0 : 1
    Behavior on ptk { NumberAnimation { duration: 320; easing.type: Easing.OutCubic } }
    function mixp(l, d) { return Qt.rgba(l.r + (d.r - l.r) * ptk, l.g + (d.g - l.g) * ptk, l.b + (d.b - l.b) * ptk, l.a + (d.a - l.a) * ptk); }
    // Control Center keeps one fixed look (dark): switching the system between Light and Dark does not change its colours
    readonly property bool ccDark: true
    property real ccDk: ccDark ? 1 : 0
    Behavior on ccDk { NumberAnimation { duration: 360; easing.type: Easing.OutCubic } }
    function ccMix(l, d) { return Qt.rgba(l.r + (d.r - l.r) * ccDk, l.g + (d.g - l.g) * ccDk, l.b + (d.b - l.b) * ccDk, l.a + (d.a - l.a) * ccDk); }

    // Appearance: light / dark / auto. darkMode is the resolved look; the Dock window is kept in step.
    function autoIsDark() { var h = new Date().getHours(); return h < 7 || h >= 19; }
    function setAppearance(mode) {
        if (["light", "dark", "auto"].indexOf(mode) < 0) return;
        appearanceMode = mode;
        darkMode = mode === "auto" ? autoIsDark() : mode === "dark";
        try { if (hub && hub.dock) { hub.dock.appearanceMode = mode; hub.dock.darkMode = darkMode; } } catch (e) {}
        try { if (hub && hub.about) { hub.about.darkMode = darkMode; } } catch (e2) {}
        Quickshell.execDetached(["gsettings", "set", "org.gnome.desktop.interface", "color-scheme", darkMode ? "prefer-dark" : "prefer-light"]);
    }
    Timer {
        interval: 60000; repeat: true; triggeredOnStart: true
        running: root.barActive && (root.appearanceMode === "auto")
        onTriggered: { var d = root.autoIsDark(); if (d !== root.darkMode) root.setAppearance("auto"); }
    }
    Process {
        id: gsettingsSchemeProc
        command: ["gsettings", "get", "org.gnome.desktop.interface", "color-scheme"]
        stdout: StdioCollector {
            onStreamFinished: {
                var s = text.trim();
                if (s.indexOf("prefer-light") >= 0 && root.darkMode && root.appearanceMode !== "dark") {
                    root.darkMode = false;
                    try { if (hub && hub.dock) hub.dock.darkMode = false; } catch(e){}
                    try { if (hub && hub.about) hub.about.darkMode = false; } catch(e2){}
                } else if (s.indexOf("prefer-dark") >= 0 && !root.darkMode && root.appearanceMode !== "light") {
                    root.darkMode = true;
                    try { if (hub && hub.dock) hub.dock.darkMode = true; } catch(e){}
                    try { if (hub && hub.about) hub.about.darkMode = true; } catch(e2){}
                }
            }
        }
    }
    Timer {
        interval: 3000; repeat: true; running: root.barActive; triggeredOnStart: true
        onTriggered: if (!gsettingsSchemeProc.running) gsettingsSchemeProc.running = true
    }
    QtObject {
        id: bpal
        readonly property bool dark: !root.barTextDark
        readonly property string fam: root.fontFamily
        readonly property color accent: root.accent
        readonly property color fg: root.mixb(Qt.color("#1D1D1F"), Qt.color("#FFFFFF"))
        readonly property color fg2: root.mixb(Qt.rgba(0, 0, 0, 0.55), Qt.rgba(1, 1, 1, 0.62))
        readonly property color fg3: root.mixb(Qt.rgba(0, 0, 0, 0.32), Qt.rgba(1, 1, 1, 0.34))
        readonly property color tile: dark ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(1, 1, 1, 0.42)
        readonly property color tileBorder: dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(1, 1, 1, 0.70)
        readonly property color btnOff: dark ? Qt.rgba(1, 1, 1, 0.20) : Qt.rgba(0, 0, 0, 0.10)
        readonly property color btnHover: dark ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(0, 0, 0, 0.16)
        readonly property color hover: root.mixb(Qt.rgba(0, 0, 0, 0.09), Qt.rgba(1, 1, 1, 0.14))
        readonly property color sep: dark ? Qt.rgba(1, 1, 1, 0.14) : Qt.rgba(0, 0, 0, 0.12)
        readonly property color track: dark ? Qt.rgba(1, 1, 1, 0.20) : Qt.rgba(0, 0, 0, 0.12)
        readonly property color content: dark ? "#1E1E1E" : "#F5F5F7"
        readonly property color card: dark ? "#2B2B2D" : "#FFFFFF"
        readonly property color cardBorder: dark ? Qt.rgba(1, 1, 1, 0.07) : Qt.rgba(0, 0, 0, 0.08)
        readonly property color switchOff: dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.16)
    }
    QtObject {
        id: panelPal
        readonly property bool dark: root.panelDarkMode
        readonly property string fam: root.fontFamily
        readonly property color accent: root.accent
        readonly property color fg: root.mixp(Qt.color("#1D1D1F"), Qt.color("#FFFFFF"))
        readonly property color fg2: root.mixp(Qt.rgba(0, 0, 0, 0.55), Qt.rgba(1, 1, 1, 0.62))
        readonly property color fg3: root.mixp(Qt.rgba(0, 0, 0, 0.32), Qt.rgba(1, 1, 1, 0.34))
        readonly property color tile: dark ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(1, 1, 1, 0.42)
        readonly property color tileBorder: dark ? Qt.rgba(1, 1, 1, 0.16) : Qt.rgba(1, 1, 1, 0.70)
        readonly property color btnOff: dark ? Qt.rgba(1, 1, 1, 0.20) : Qt.rgba(0, 0, 0, 0.10)
        readonly property color btnHover: dark ? Qt.rgba(1, 1, 1, 0.30) : Qt.rgba(0, 0, 0, 0.16)
        readonly property color hover: root.mixp(Qt.rgba(0, 0, 0, 0.09), Qt.rgba(1, 1, 1, 0.14))
        readonly property color sep: root.mixp(Qt.rgba(0, 0, 0, 0.12), Qt.rgba(1, 1, 1, 0.14))
        readonly property color track: dark ? Qt.rgba(1, 1, 1, 0.20) : Qt.rgba(0, 0, 0, 0.12)
        readonly property color content: dark ? "#1E1E1E" : "#F5F5F7"
        readonly property color card: dark ? "#2B2B2D" : "#FFFFFF"
        readonly property color cardBorder: dark ? Qt.rgba(1, 1, 1, 0.07) : Qt.rgba(0, 0, 0, 0.08)
        readonly property color switchOff: dark ? Qt.rgba(1, 1, 1, 0.22) : Qt.rgba(0, 0, 0, 0.16)
    }
    QtObject {
        id: pal
        readonly property bool dark: root.effDark
        readonly property string fam: root.fontFamily
        readonly property color accent: root.accent
        readonly property color fg: root.mixp(Qt.color("#1D1D1F"), Qt.color("#FFFFFF"))
        readonly property color fg2: root.mixp(Qt.rgba(0, 0, 0, 0.55), Qt.rgba(1, 1, 1, 0.62))
        readonly property color fg3: root.mixp(Qt.rgba(0, 0, 0, 0.32), Qt.rgba(1, 1, 1, 0.34))
        readonly property color tile: root.mixc(Qt.rgba(1, 1, 1, 0.42), Qt.rgba(1, 1, 1, 0.10))
        readonly property color tileBorder: root.mixc(Qt.rgba(1, 1, 1, 0.70), Qt.rgba(1, 1, 1, 0.16))
        readonly property color btnOff: root.mixc(Qt.rgba(0, 0, 0, 0.10), Qt.rgba(1, 1, 1, 0.20))
        readonly property color btnHover: root.mixc(Qt.rgba(0, 0, 0, 0.16), Qt.rgba(1, 1, 1, 0.30))
        readonly property color hover: root.mixp(Qt.rgba(0, 0, 0, 0.09), Qt.rgba(1, 1, 1, 0.14))
        readonly property color sep: root.mixp(Qt.rgba(0, 0, 0, 0.12), Qt.rgba(1, 1, 1, 0.14))
        readonly property color track: root.mixp(Qt.rgba(0, 0, 0, 0.12), Qt.rgba(1, 1, 1, 0.20))
        readonly property color content: dark ? "#1E1E1E" : "#F5F5F7"
        readonly property color card: dark ? "#2B2B2D" : "#FFFFFF"
        readonly property color cardBorder: root.mixc(Qt.rgba(0, 0, 0, 0.08), Qt.rgba(1, 1, 1, 0.07))
        readonly property color switchOff: root.mixc(Qt.rgba(0, 0, 0, 0.16), Qt.rgba(1, 1, 1, 0.22))
    }
    QtObject {
        id: ccPal
        readonly property bool dark: root.ccDark
        // the Control Center follows the selected UI font like everything else (Open Runde by default)
        readonly property string fam: root.fontFamily
        readonly property color accent: root.accent
        readonly property color fg: root.ccMix(Qt.color("#1D1D1F"), Qt.color("#FFFFFF"))
        readonly property color fg2: root.ccMix(Qt.rgba(0, 0, 0, 0.55), Qt.rgba(1, 1, 1, 0.62))
        readonly property color fg3: root.ccMix(Qt.rgba(0, 0, 0, 0.32), Qt.rgba(1, 1, 1, 0.34))
        readonly property color tile: root.ccMix(Qt.rgba(1, 1, 1, 0.42), Qt.rgba(1, 1, 1, 0.10))
        readonly property color tileBorder: root.ccMix(Qt.rgba(1, 1, 1, 0.70), Qt.rgba(1, 1, 1, 0.16))
        readonly property color btnOff: root.ccMix(Qt.rgba(0, 0, 0, 0.10), Qt.rgba(1, 1, 1, 0.20))
        readonly property color btnHover: root.ccMix(Qt.rgba(0, 0, 0, 0.16), Qt.rgba(1, 1, 1, 0.30))
        readonly property color hover: root.ccMix(Qt.rgba(0, 0, 0, 0.09), Qt.rgba(1, 1, 1, 0.14))
        readonly property color sep: root.ccMix(Qt.rgba(0, 0, 0, 0.12), Qt.rgba(1, 1, 1, 0.14))
        readonly property color track: root.ccMix(Qt.rgba(0, 0, 0, 0.12), Qt.rgba(1, 1, 1, 0.20))
        readonly property color content: dark ? "#1E1E1E" : "#F5F5F7"
        readonly property color card: dark ? "#2B2B2D" : "#FFFFFF"
        readonly property color cardBorder: root.ccMix(Qt.rgba(0, 0, 0, 0.08), Qt.rgba(1, 1, 1, 0.07))
        readonly property color switchOff: root.ccMix(Qt.rgba(0, 0, 0, 0.16), Qt.rgba(1, 1, 1, 0.22))
    }

    // ═════════════ REUSABLE COMPONENTS ═════════════
    // (inline components don't see ids of this file, so everything arrives through properties / `t` = palette)

    // Hand-drawn monochrome glyphs on an 18×18 grid (no icon theme needed)


    // Liquid Glass slab (liquidglass.frag) or a flat translucent fallback


    // Context for a group of glass slabs that all read ONE shared backdrop texture, so a whole panel full of
    // tiles and buttons costs a single backdrop capture instead of one per slab.


    // Glass context for a bar popover, built the way the Control Center builds its own (blurred copy of the backdrop around the
    // popover + a GlassCtx), so the popover's background is drawn by the same GGlass / CornerBorder as the Control Center pages.


    // One Liquid Glass slab (tile, button, pill, panel) sampling the shared backdrop of its GlassCtx


    // Control Center tile: its own Liquid Glass slab (children are laid on top of it)


    // small glass pill button ("Edit Controls", "Done", "Reset")


    // round glyph button: Liquid Glass disc, accent-coloured glass when "on"
    // Contour glow (hover): a thin light line along the rounded outline + soft halo, brightest near the cursor




    // thin-line slider: icon at each end, slim rounded track between them


    // one device row of the sound popover: round icon (accent when it is the active device), name, optional second line


    // ── notification card contents (used by the popups and by the notification centre) ──


    // ── settings window pieces ──



    // same slider as the Control Center (see GlassSlider.qml)



    // ═════════════ STATE & DATA SOURCES ═════════════
    SystemClock { id: clock; precision: root.showSeconds ? SystemClock.Seconds : SystemClock.Minutes }

    readonly property string clockText: {
        var d = clock.date;
        var tf = root.use24h ? (root.showSeconds ? "HH:mm:ss" : "HH:mm") : (root.showSeconds ? "h:mm:ss AP" : "h:mm AP");
        var t = Qt.formatDateTime(d, tf);
        return root.showDate ? I18n.locale().toString(d, "ddd d MMM") + "  " + t : t;
    }

    function lookup(appId) { return Applications.lookup(appId); }
    function iconSrc(name) { return Applications.iconSrc(name); }

    // active app

    readonly property var activeTl: ToplevelManager.activeToplevel
    readonly property string activeAppId: activeTl ? (activeTl.appId || "") : ""
    readonly property string appName: {
        if (activeAppId === "") return I18n.tr("Desktop");
        // MacShell's own windows (all "org.quickshell")
        if (activeAppId === "org.quickshell") return (activeTl.title === "Clock" || activeTl.title === "App Store") ? I18n.tr(activeTl.title)
                                                     : (activeTl.title === "macshell Settings" ? I18n.tr("System Settings") : "MacShell");
        var e = lookup(activeAppId);
        return e ? e.name : activeAppId;
    }
    // Hyprland's view of the focused window (floating / fullscreen / pinned / pid ...), refreshed when a menu opens
    // Preserve Hyprland's extra metadata; other WMs use Ryoku's opaque window IDs.
    property var nativeActiveWin: null
    readonly property var activeWin: macWm.provider === "hyprland"
        ? nativeActiveWin : macWm.focusedClient
    function refreshActive() {
        if (macWm.provider === "hyprland" && !awProc.running) awProc.running = true
    }
    onActiveTlChanged: { refreshActive(); swTrack(); }
    Process {
        id: awProc
        command: ["hyprctl", "-j", "activewindow"]
        stdout: StdioCollector {
            onStreamFinished: {
                var o = null;
                try { o = JSON.parse(text); } catch (err) { o = null; }
                root.nativeActiveWin = (o && o.address) ? o : null;
            }
        }
    }
    readonly property var menuTitles: [
        { id: "apple", label: "" },
        { id: "app", label: appName, bold: true },
        { id: "file", label: I18n.tr("File") },
        { id: "edit", label: I18n.tr("Edit") },
        { id: "view", label: I18n.tr("View") },
        { id: "window", label: I18n.tr("Window") },
        { id: "help", label: I18n.tr("Help") }
    ]

    // audio
    readonly property var sink: Pipewire.defaultAudioSink
    PwObjectTracker { objects: [root.sink] }
    readonly property real volume: (sink && sink.audio) ? sink.audio.volume : 0
    readonly property bool muted: (sink && sink.audio) ? sink.audio.muted : false
    // The OSD mirrors hardware-key changes as well as changes made from this shell.
    property bool osdReady: false
    property bool osdVisible: false
    property string osdKind: "volume"
    property real osdValue: 0
    // The OSD is for hardware keys only: changes made from this shell (Control Center, volume popover, bar scroll,
    // device switching) open a short quiet window for their kind, during which the resulting change is not shown.
    property real osdQuietVolUntil: 0
    property real osdQuietBrightUntil: 0
    function osdQuiet(kind, ms) {
        var t = Date.now() + ms;
        if (kind === "brightness") osdQuietBrightUntil = Math.max(osdQuietBrightUntil, t);
        else osdQuietVolUntil = Math.max(osdQuietVolUntil, t);
    }
    // ── UI sounds (synthesized macOS-style set in ~/.local/share/sounds/macshell, see macshell-make-sounds.py) ──
    readonly property string soundDir: Quickshell.env("HOME") + "/.local/share/sounds/macshell"
    property var soundLast: ({})
    function playSound(name, vol) {
        if (!uiSounds || gaming) return;
        var now = Date.now(), last = soundLast[name] || 0;
        if (now - last < 90) return;                 // a burst of volume steps → one pop per step, not a buzz
        soundLast[name] = now;
        Quickshell.execDetached(["pw-play", "--volume=" + (vol === undefined ? 0.8 : vol), soundDir + "/" + name + ".wav"]);
    }
    onChargingChanged: if (charging && osdReady) playSound("charge")
    function showOsd(kind, value) {
        if (!osdReady) return;
        if (Date.now() < (kind === "brightness" ? osdQuietBrightUntil : osdQuietVolUntil)) return;
        if (kind === "volume") playSound("pop", 0.55 + 0.45 * Math.max(0, Math.min(1, value)));
        osdKind = kind;
        osdValue = Math.max(0, Math.min(1, value));
        osdVisible = true;
        osdTimer.restart();
    }
    onVolumeChanged: showOsd("volume", muted ? 0 : volume)
    onMutedChanged: showOsd("volume", muted ? 0 : volume)
    Timer { id: osdTimer; interval: 1500; onTriggered: root.osdVisible = false }
    Timer { interval: 1200; running: root.barActive; repeat: false; onTriggered: root.osdReady = true }
    function setVolume(v) { osdQuiet("volume", 600); if (sink && sink.audio) { sink.audio.muted = false; sink.audio.volume = Math.max(0, Math.min(1, v)); } }
    function toggleMute() { osdQuiet("volume", 600); if (sink && sink.audio) sink.audio.muted = !sink.audio.muted; }
    readonly property var micSource: Pipewire.defaultAudioSource
    PwObjectTracker { objects: [root.micSource] }
    readonly property bool micMuted: (micSource && micSource.audio) ? micSource.audio.muted : true
    function toggleMicMute() { if (micSource && micSource.audio) micSource.audio.muted = !micSource.audio.muted; }
    readonly property real volLevel: muted || volume <= 0.001 ? 0 : (volume < 0.34 ? 1 : (volume < 0.67 ? 2 : 3))
    readonly property real micVolume: (micSource && micSource.audio) ? micSource.audio.volume : 0
    function setMicVolume(v) { if (micSource && micSource.audio) { micSource.audio.muted = false; micSource.audio.volume = Math.max(0, Math.min(1, v)); } }

    // Device lists come straight from the PipeWire graph, so plugging in headphones / a headset updates the picker at once.
    PwObjectTracker { objects: Pipewire.nodes.values }
    function audioDevices(wantOutput) {
        var ns = Pipewire.nodes.values, out = [];
        for (var i = 0; i < ns.length; i++) {
            var n = ns[i];
            if (!n || !n.audio || n.isStream) continue;
            var isOut = n.type !== undefined ? ((n.type & PwNodeType.Sink) !== 0 && (n.type & PwNodeType.Source) === 0) : n.isSink;
            var isIn = n.type !== undefined ? ((n.type & PwNodeType.Source) !== 0 && (n.type & PwNodeType.Sink) === 0) : !n.isSink;
            if (wantOutput ? isOut : isIn) out.push(n);
        }
        out.sort(function (a, b) { return String(a.description || a.name).localeCompare(String(b.description || b.name)); });
        return out;
    }
    // Group playback streams by application: one control per app, even if it owns multiple output streams.
    property int audioTick: 0
    function audioApps() {
        var tick = audioTick, ns = Pipewire.nodes.values, groups = {}, out = [];
        for (var i = 0; i < ns.length; i++) {
            var n = ns[i];
            if (!n || !n.audio || !n.isStream) continue;
            var playback = n.type !== undefined ? ((n.type & PwNodeType.AudioOutStream) !== 0) : !n.isSink;
            if (!playback) continue;
            var p = n.properties || {};
            var name = String(p["application.name"] || p["node.description"] || n.description || p["application.process.binary"] || p["node.name"] || n.name || "App");
            if (name.toLowerCase() === "peak detect") continue;
            var key = String(p["application.id"] || p["application.process.binary"] || name).toLowerCase();
            if (!groups[key]) groups[key] = { key: key, name: name, nodes: [], volume: 0, muted: true };
            var g = groups[key];
            g.nodes.push(n);
            g.volume += Math.max(0, Math.min(1, Number(n.audio.volume) || 0));
            g.muted = g.muted && !!n.audio.muted;
        }
        for (var k in groups) {
            var g = groups[k];
            g.volume /= Math.max(1, g.nodes.length);
            out.push(g);
        }
        out.sort(function (a, b) { return a.name.localeCompare(b.name); });
        return out;
    }
    readonly property var appAudioStreams: audioApps()
    // The list of apps the sliders are built from only changes when an app appears or goes away. appAudioStreams is rebuilt on
    // every volume tick, and feeding it straight to the Repeater destroyed the slider under your finger mid-drag.
    property var appAudioKeys: []
    function syncAppKeys() {
        var k = [], l = appAudioStreams;
        for (var i = 0; i < l.length; i++) k.push(l[i].key);
        if (JSON.stringify(k) !== JSON.stringify(appAudioKeys)) appAudioKeys = k;
    }
    onAppAudioStreamsChanged: syncAppKeys()
    function appByKey(key) {
        var l = appAudioStreams;
        for (var i = 0; i < l.length; i++) if (l[i].key === key) return l[i];
        return null;
    }
    function setAppVolume(app, v) {
        if (!app || !app.nodes) return;
        osdQuiet("volume", 600);
        var value = Math.max(0, Math.min(1, v));
        for (var i = 0; i < app.nodes.length; i++) {
            var n = app.nodes[i];
            if (n && n.audio) { n.audio.muted = false; n.audio.volume = value; }
        }
    }
    readonly property var audioOutputs: audioDevices(true)
    readonly property var audioInputs: audioDevices(false)
    function audioKind(n, isOut) {
        if (!isOut) return "mic";
        var p = n.properties || {}, f = String(p["device.form-factor"] || "").toLowerCase();
        var t = (String(n.description) + " " + String(n.name)).toLowerCase();
        if (f === "headphone" || f === "headset" || /headphone|headset|airpods|buds|bluez/.test(t)) return "headphones";
        if (f === "hdmi" || f === "tv" || f === "monitor" || /hdmi|displayport|display port/.test(t)) return "monitor";
        return "speaker";
    }
    // "Family 17h HD Audio Controller Analog Stereo" -> ["Family 17h HD Audio Controller", "Analog Stereo"]
    function audioSplit(d) {
        d = String(d || "");
        var m = /^(.*?)\s+((?:Analog|Digital|Pro|Stereo|Mono|Speaker|Headphones|Headset|Microphone|Line|HDMI|DisplayPort|S\/PDIF|Surround)\b.*)$/i.exec(d);
        return (m && m[1].length > 2) ? [m[1], m[2]] : [d, ""];
    }
    function chooseAudio(n) {      // make this device the default; wpctl ships with WirePlumber, pactl is the fallback
        if (!n) return;
        osdQuiet("volume", 1500);
        Quickshell.execDetached(["sh", "-c", "wpctl set-default \"$1\" 2>/dev/null || pactl \"$3\" \"$2\"", "sh", String(n.id), String(n.name),
                                 (n.type !== undefined ? ((n.type & PwNodeType.Sink) !== 0) : n.isSink) ? "set-default-sink" : "set-default-source"]);
    }

    // battery
    readonly property var bat: UPower.displayDevice
    readonly property bool hasBattery: bat !== null && bat !== undefined && bat.isPresent
    readonly property real batPct: {
        if (!hasBattery) return 0;
        var p = bat.percentage;
        return Math.round(p <= 1.0 ? p * 100 : p);
    }
    readonly property bool charging: hasBattery && (bat.state === UPowerDeviceState.Charging
                                                     || bat.state === UPowerDeviceState.FullyCharged)

    // media
    readonly property var player: {
        var ps = Mpris.players.values, best = null;
        for (var i = 0; i < ps.length; i++) {
            if (ps[i].isPlaying) return ps[i];
            if (!best) best = ps[i];
        }
        return best;
    }

    // wifi
    property bool wifiOn: true
    property string wifiSsid: ""
    property int wifiSignal: 0
    property bool ethernetUp: false             // a wired connection is up (shown with Apple's <···> symbol when Wi-Fi isn't in use)
    readonly property bool showEthernet: ethernetUp && wifiSsid === ""
    readonly property int wifiLevel: !wifiOn ? 0 : (wifiSsid === "" ? 0 : (wifiSignal > 66 ? 3 : (wifiSignal > 33 ? 2 : 1)))
    function refreshWifi() { if (!wifiProc.running) wifiProc.running = true; }
    Process {
        id: wifiProc
        command: ["sh", "-c", "nmcli radio wifi 2>/dev/null; nmcli -t -f ACTIVE,SSID,SIGNAL dev wifi 2>/dev/null | grep '^yes' | head -n1; echo; nmcli -t -f TYPE,STATE dev 2>/dev/null | grep -q '^ethernet:connected$' && echo eth || echo -"]
        stdout: StdioCollector {
            onStreamFinished: {
                var l = text.split("\n");
                root.wifiOn = (l[0] || "").trim() === "enabled";
                root.ethernetUp = l.some(function (x) { return x.trim() === "eth"; });
                var a = (l[1] || "").trim();
                if (a !== "") {
                    var parts = a.split(":");
                    root.wifiSignal = parseInt(parts[parts.length - 1]) || 0;
                    root.wifiSsid = parts.slice(1, parts.length - 1).join(":").replace(/\\/g, "");
                } else { root.wifiSsid = ""; root.wifiSignal = 0; }
            }
        }
    }
    function toggleWifi() {
        root.wifiOn = !root.wifiOn;
        Quickshell.execDetached(["nmcli", "radio", "wifi", root.wifiOn ? "on" : "off"]);
        settleTimer.restart();
    }

    // wifi network list (feeds the Wi-Fi popover)
    property var wifiNets: []                  // [{ ssid, signal, secure, inUse, saved }]
    property bool wifiScanning: false
    property string wifiBusy: ""               // ssid currently being joined
    property string wifiError: ""
    function sigLevel(s) { return s > 66 ? 3 : (s > 33 ? 2 : 1); }
    // split an `nmcli -t` line on unescaped colons (and unescape \: and \\)
    function splitNm(line) {
        var out = [], cur = "";
        for (var i = 0; i < line.length; i++) {
            var c = line[i];
            if (c === "\\" && i + 1 < line.length) { cur += line[i + 1]; i++; }
            else if (c === ":") { out.push(cur); cur = ""; }
            else cur += c;
        }
        out.push(cur);
        return out;
    }
    function nmErr(t) {
        var s = (t || "").trim().split("\n")[0].replace(/^Error:\s*/, "");
        if (/secrets were required|no secrets|password/i.test(s)) return "Incorrect password.";
        if (/no network with ssid|not found/i.test(s)) return "Network not found.";
        return s !== "" ? s : "Couldn't join the network.";
    }
    function scanWifi() {
        if (wifiListProc.running) return;
        wifiScanning = true;
        wifiListProc.running = true;
    }
    Process {
        id: wifiListProc
        command: ["sh", "-c",
            "nmcli dev wifi rescan >/dev/null 2>&1; "
            + "nmcli -t -f NAME,TYPE connection show 2>/dev/null | sed -n 's/:802-11-wireless$//p' | sed 's/^/S:/'; "
            + "nmcli -t -f IN-USE,SSID,SIGNAL,SECURITY dev wifi list --rescan no 2>/dev/null | sed 's/^/N:/'"]
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = text.split("\n"), saved = {}, best = {}, i, f;
                for (i = 0; i < lines.length; i++) {
                    if (lines[i].indexOf("S:") === 0) saved[root.splitNm(lines[i].substring(2))[0]] = true;
                }
                for (i = 0; i < lines.length; i++) {
                    if (lines[i].indexOf("N:") !== 0) continue;
                    f = root.splitNm(lines[i].substring(2));
                    if (f.length < 4 || f[1] === "") continue;
                    var ssid = f[1], sig = parseInt(f[2]) || 0, sec = f[3];
                    var n = { ssid: ssid, signal: sig, secure: (sec !== "" && sec !== "--"),
                              inUse: f[0] === "*", saved: saved[ssid] === true };
                    var o = best[ssid];
                    if (!o) best[ssid] = n;
                    else {
                        if (n.signal > o.signal) o.signal = n.signal;
                        if (n.inUse) o.inUse = true;
                    }
                }
                var arr = [];
                for (var k in best) arr.push(best[k]);
                arr.sort(function (a, b) {
                    if (a.inUse !== b.inUse) return a.inUse ? -1 : 1;
                    return b.signal - a.signal;
                });
                if (JSON.stringify(arr) !== JSON.stringify(root.wifiNets)) root.wifiNets = arr;
                root.wifiScanning = false;
            }
        }
        onExited: root.wifiScanning = false
    }
    function connectWifi(ssid, pw) {
        if (wifiConnProc.running) return;
        wifiError = "";
        wifiBusy = ssid;
        var cmd = ["nmcli", "--wait", "25", "dev", "wifi", "connect", ssid];
        if (pw && pw !== "") { cmd.push("password"); cmd.push(pw); }
        wifiConnProc.command = cmd;
        wifiConnProc.running = true;
    }
    Process {
        id: wifiConnProc
        stderr: StdioCollector { onStreamFinished: if (text.trim() !== "") root.wifiError = root.nmErr(text) }
        onExited: (code, status) => {
            root.wifiBusy = "";
            if (code !== 0 && root.wifiError === "") root.wifiError = "Couldn't join the network.";
            if (code === 0) root.wifiError = "";
            wifiAfter.restart();
        }
    }
    function disconnectWifi() {
        sh("nmcli -t -f DEVICE,TYPE dev | grep ':wifi$' | cut -d: -f1 | head -n1 | xargs -r nmcli dev disconnect");
        wifiAfter.restart();
    }
    Timer { id: wifiAfter; interval: 1200; onTriggered: { root.scanWifi(); root.refreshWifi(); root.refreshConnections(); } }
    function refreshConnections() { if (!connProc.running) connProc.running = true; }
    Process {
        id: connProc
        command: ["sh", "-c", "nmcli -t -f NAME,TYPE,DEVICE connection show 2>/dev/null"]
        stdout: StdioCollector {
            onStreamFinished: {
                var rows = [], lines = text.split("\n");
                for (var i = 0; i < lines.length; i++) {
                    if (!lines[i]) continue;
                    var f = root.splitNm(lines[i]);
                    if (f.length < 3) continue;
                    var type = f[1];
                    if (type !== "vpn" && type !== "802-3-ethernet") continue;
                    rows.push({ name: f[0], type: type, device: f[2] === "--" ? "" : f[2], active: f[2] !== "--" });
                }
                rows.sort(function (a,b) { return (b.active?1:0)-(a.active?1:0); });
                root.otherConnections = rows;
            }
        }
    }
    function toggleConnection(c) {
        if (!c) return;
        var args = c.active ? ["nmcli", "connection", "down", "id", c.name] : ["nmcli", "connection", "up", "id", c.name];
        Quickshell.execDetached(args); connectionRefresh.restart();
    }
    Timer { id: connectionRefresh; interval: 1200; onTriggered: root.refreshConnections() }

    // ═════════════ BLUETOOTH ═════════════
    property bool btOn: false
    property int btConnected: 0
    property string btConnectedName: ""
    property bool btScanning: false
    property var btDevices: []             // [ { mac, name, icon, connected, paired } ]
    property string btBusy: ""             // mac of device currently connecting/disconnecting
    property string btError: ""

    function btIconFor(name) {
        var n = (name || "").toLowerCase();
        if (n.indexOf("headphone") >= 0 || n.indexOf("headset") >= 0 || n.indexOf("earbud") >= 0 || n.indexOf("airpod") >= 0 || n.indexOf("buds") >= 0 || n.indexOf("wh-") >= 0 || n.indexOf("wf-") >= 0) return "headphones";
        if (n.indexOf("mouse") >= 0 || n.indexOf("trackpad") >= 0 || n.indexOf("magic mouse") >= 0) return "mouse";
        if (n.indexOf("keyboard") >= 0 || n.indexOf("keychron") >= 0) return "keyboard";
        if (n.indexOf("speaker") >= 0 || n.indexOf("soundbar") >= 0 || n.indexOf("echo") >= 0 || n.indexOf("homepod") >= 0) return "speaker";
        if (n.indexOf("controller") >= 0 || n.indexOf("gamepad") >= 0 || n.indexOf("xbox") >= 0 || n.indexOf("dualshock") >= 0 || n.indexOf("dualsense") >= 0) return "gamepad";
        if (n.indexOf("phone") >= 0 || n.indexOf("iphone") >= 0 || n.indexOf("galaxy") >= 0 || n.indexOf("pixel") >= 0) return "phone";
        return "bluetooth";
    }

    function refreshBt() { if (!btProc.running) btProc.running = true; }
    // One line per known device: D:<mac> <paired 0|1> <connected 0|1> <battery %> <name>   (tab separated).
    // Every device is asked with "bluetoothctl info", because the "devices Paired|Connected" filters only exist in
    // newer BlueZ versions: older ones ignore the argument and print every device (so everything looked connected).
    Process {
        id: btProc
        command: ["sh", "-c",
            "p=$(timeout 4 bluetoothctl show 2>/dev/null </dev/null | grep -i 'Powered:' | head -n1); echo \"P:$p\"; "
            + "timeout 4 bluetoothctl devices 2>/dev/null </dev/null | while read -r _ mac name; do "
            + "[ -n \"$mac\" ] || continue; "
            + "i=$(timeout 3 bluetoothctl info \"$mac\" 2>/dev/null </dev/null); "
            + "pr=$(printf '%s\\n' \"$i\" | grep -Ec 'Paired: yes|Bonded: yes'); "
            + "c=$(printf '%s\\n' \"$i\" | grep -c 'Connected: yes'); "
            + "b=$(printf '%s\\n' \"$i\" | sed -n 's/.*Battery Percentage: 0x[0-9a-fA-F]* (\\([0-9]*\\)).*/\\1/p' | head -n1); "
            + "printf 'D:%s\\t%s\\t%s\\t%s\\t%s\\n' \"$mac\" \"$pr\" \"$c\" \"$b\" \"$name\"; "
            + "done"
        ]
        stdout: StdioCollector {
            onStreamFinished: {
                var lines = text.split("\n"), on = false, devList = [], connCount = 0, firstConnName = "", i;
                for (i = 0; i < lines.length; i++) {
                    var l = lines[i].replace(/\r$/, "");
                    if (!l) continue;
                    if (l.indexOf("P:") === 0) { on = l.toLowerCase().indexOf("yes") >= 0; continue; }
                    if (l.indexOf("D:") !== 0) continue;
                    var f = l.substring(2).split("\t");
                    if (f.length < 5 || !f[0]) continue;
                    var mac = f[0], isPair = f[1] === "1", isConn = f[2] === "1", name = (f[4] || "").trim() || mac;
                    // BlueZ names an unnamed device after its address with dashes: show those last
                    if (isConn) { connCount++; if (!firstConnName) firstConnName = name; }
                    devList.push({ mac: mac, name: name, connected: isConn, paired: isPair, bat: f[3] || "", icon: root.btIconFor(name) });
                }
                root.btOn = on;
                devList.sort(function (a, b) {
                    if (a.connected !== b.connected) return a.connected ? -1 : 1;
                    if (a.paired !== b.paired) return a.paired ? -1 : 1;
                    return a.name.localeCompare(b.name);
                });
                root.btConnected = connCount;
                root.btConnectedName = connCount === 1 ? firstConnName : (connCount > 1 ? connCount + " Connected" : "");
                if (JSON.stringify(devList) !== JSON.stringify(root.btDevices)) root.btDevices = devList;
            }
        }
    }

    // Discovery only lasts while bluetoothctl stays alive (BlueZ stops it when the client exits), so "scan on" has to
    // run for a while with --timeout instead of being fired and forgotten.
    function scanBt() {
        if (!root.btOn || btScanProc.running) return;
        root.btScanning = true;
        btScanProc.running = true;
    }
    Process {
        id: btScanProc
        command: ["sh", "-c", "bluetoothctl --timeout 10 scan on >/dev/null 2>&1 </dev/null; exit 0"]
        onExited: {
            root.btScanning = false;
            root.refreshBt();
        }
    }
    Timer { interval: 2500; repeat: true; running: root.barActive && (root.btScanning); onTriggered: root.refreshBt() }

    function connectBt(mac, connected) {
        if (btActionProc.running || !mac) return;
        root.btError = "";
        root.btBusy = mac;
        if (connected) {
            btActionProc.command = ["sh", "-c", "bluetoothctl disconnect \"$1\" >/dev/null 2>&1 </dev/null; exit 0", "sh", mac];
        } else {
            // pair first when needed (with a simple agent, no PIN prompt), trust, then connect
            btActionProc.command = ["sh", "-c",
                "d=\"$1\"; "
                + "fail() { m=$(printf '%s\\n' \"$1\" | grep -iE 'fail|error|not available|timeout|rejected|canceled' | tail -n1); "
                + "[ -n \"$m\" ] || m=\"$2\"; echo \"$m\" >&2; exit 1; }; "
                + "if ! bluetoothctl info \"$d\" 2>/dev/null </dev/null | grep -qE 'Paired: yes|Bonded: yes'; then "
                + "o=$(timeout 45 bluetoothctl --agent NoInputNoOutput pair \"$d\" 2>&1 </dev/null); "
                + "printf '%s\\n' \"$o\" | grep -qi 'Pairing successful' || fail \"$o\" 'Could not pair. Put the device in pairing mode and try again.'; "
                + "fi; "
                + "bluetoothctl trust \"$d\" >/dev/null 2>&1 </dev/null; "
                + "o=$(timeout 25 bluetoothctl connect \"$d\" 2>&1 </dev/null); "
                + "printf '%s\\n' \"$o\" | grep -qi 'Connection successful' || fail \"$o\" 'Could not connect to the device.'",
                "sh", mac];
        }
        btActionProc.running = true;
    }
    Process {
        id: btActionProc
        stderr: StdioCollector { onStreamFinished: if (text.trim() !== "") root.btError = text.trim(); }
        onExited: (code, status) => {
            root.btBusy = "";
            if (code !== 0 && root.btError === "") root.btError = "Failed to connect to device.";
            btAfter.restart();
        }
    }
    Timer { id: btAfter; interval: 800; onTriggered: root.refreshBt() }

    // power: a soft-blocked adapter (rfkill, e.g. after Airplane Mode) refuses "power on", so unblock it first
    function toggleBt() {
        root.btOn = !root.btOn;
        Quickshell.execDetached(["sh", "-c",
            root.btOn ? "rfkill unblock bluetooth 2>/dev/null; sleep 0.3; bluetoothctl power on"
                      : "bluetoothctl power off"]);
        settleTimer.interval = 1500;
        settleTimer.restart();
    }
    readonly property bool airplane: !wifiOn && !btOn
    function toggleAirplane() {
        sh(airplane ? "rfkill unblock all; sleep 0.5; bluetoothctl power on" : "rfkill block all");
        wifiOn = airplane; btOn = airplane;
        settleTimer.restart();
    }
    Timer { id: settleTimer; interval: 900; onTriggered: { root.refreshWifi(); root.refreshBt(); } }
    Timer { interval: 6000; repeat: true; running: root.barActive; triggeredOnStart: true; onTriggered: { root.refreshWifi(); root.refreshBt(); } }

    // brightness
    property real brightness: 0.5
    function refreshBrightness() { if (!brightProc.running) brightProc.running = true; }
    Process {
        id: brightProc
        command: ["sh", "-c", "brightnessctl -m 2>/dev/null | head -n1"]
        stdout: StdioCollector {
            onStreamFinished: {
                var f = text.trim().split(",");
                if (f.length >= 4) { var p = parseInt(f[3]); if (!isNaN(p)) root.brightness = p / 100; }
            }
        }
    }
    Timer {
        id: brightApply
        interval: 40
        onTriggered: Quickshell.execDetached(["brightnessctl", "-q", "set", Math.max(1, Math.round(root.brightness * 100)) + "%"])
    }
    function setBrightness(v) { osdQuiet("brightness", 1800); brightness = Math.max(0.01, Math.min(1, v)); brightApply.restart(); }
    onBrightnessChanged: showOsd("brightness", brightness)
    // hardware keys: like the sliders, but the on-screen display is shown (no quiet window)
    function hwVolume(d) {
        if (!sink || !sink.audio) return;
        var v = Math.max(0, Math.min(1, Math.round((sink.audio.volume + d) * 100) / 100));
        if (d > 0) sink.audio.muted = false;
        sink.audio.volume = v;
        showOsd("volume", sink.audio.muted ? 0 : v);
    }
    function hwMute() {
        if (!sink || !sink.audio) return;
        sink.audio.muted = !sink.audio.muted;
        showOsd("volume", sink.audio.muted ? 0 : sink.audio.volume);
    }
    function hwMicMute() { if (micSource && micSource.audio) micSource.audio.muted = !micSource.audio.muted; }
    function hwBrightness(d) {
        brightness = Math.max(0.01, Math.min(1, Math.round((brightness + d) * 100) / 100));
        brightApply.restart();
        showOsd("brightness", brightness);
    }
    Timer { interval: 850; repeat: true; running: root.barActive; onTriggered: root.refreshBrightness() }
    // ═════════════ KEYBOARD LAYOUT ═════════════
    // Hyprland's event gives an immediate update; a small reconciliation poll handles dropped events and
    // keyboards whose active keymap changes without a usable activelayout payload.
    readonly property var kbNames: ({
        us: "English (US)", gb: "English (UK)", ca: "Canadian", au: "English (Australian)", ie: "Irish", in: "Indian",
        ru: "Russian", ua: "Ukrainian", by: "Belarusian", bg: "Bulgarian", rs: "Serbian", hr: "Croatian", si: "Slovenian", mk: "Macedonian",
        de: "German", at: "German (Austria)", ch: "Swiss", fr: "French", be: "Belgian", es: "Spanish", latam: "Spanish (Latin American)",
        it: "Italian", pt: "Portuguese", br: "Portuguese (Brazil)", nl: "Dutch", se: "Swedish", no: "Norwegian", dk: "Danish", fi: "Finnish",
        is: "Icelandic", pl: "Polish", cz: "Czech", sk: "Slovak", hu: "Hungarian", ro: "Romanian", gr: "Greek", tr: "Turkish",
        il: "Hebrew", ara: "Arabic", ir: "Persian", pk: "Urdu", bd: "Bangla", th: "Thai", vn: "Vietnamese", jp: "Japanese", kr: "Korean",
        cn: "Chinese", tw: "Taiwanese", mn: "Mongolian", ge: "Georgian", am: "Armenian", kz: "Kazakh", ee: "Estonian", lv: "Latvian", lt: "Lithuanian"
    })
    readonly property var kbCodeAliases: ({
        "english": "EN", "us": "US", "uk": "GB", "united kingdom": "GB",
        "swedish": "SV", "svenska": "SV", "se": "SV",
        "german": "DE", "deutsch": "DE", "de": "DE",
        "french": "FR", "français": "FR", "fr": "FR",
        "spanish": "ES", "español": "ES", "es": "ES",
        "italian": "IT", "italiano": "IT", "it": "IT",
        "portuguese": "PT", "português": "PT", "pt": "PT",
        "russian": "RU", "русский": "RU", "ru": "RU",
        "ukrainian": "UA", "українська": "UA", "ua": "UA",
        "polish": "PL", "polski": "PL", "pl": "PL",
        "dutch": "NL", "nederlands": "NL", "nl": "NL",
        "norwegian": "NO", "norsk": "NO", "no": "NO",
        "danish": "DA", "dansk": "DA", "dk": "DA",
        "finnish": "FI", "suomi": "FI", "fi": "FI",
        "japanese": "JA", "jp": "JA",
        "korean": "KO", "kr": "KO",
        "chinese": "ZH", "cn": "ZH",
        "arabic": "AR", "ara": "AR",
        "hebrew": "HE", "il": "HE",
        "turkish": "TR", "tr": "TR",
        "greek": "EL", "gr": "EL"
    })
    function refreshKeyboardLayout() {
        if (macWm.provider !== "hyprland") {
            const current = String(macWm.keyboardLayout || "")
            if (current) keyboardLayout = current.slice(0, 2).toUpperCase()
            return
        }
        if (!kbdProc.running) kbdProc.running = true
    }
    Connections {
        target: macWm
        function onKeyboardLayoutChanged() { root.refreshKeyboardLayout() }
    }
    Timer {
        interval: 1600; repeat: true
        running: root.barActive && (root.barEnabled && root.barWidgetEnabled("keyboard") && root.kbLayouts.length > 1)
        onTriggered: root.refreshKeyboardLayout()
    }
    Timer { id: kbEventRefresh; interval: 120; onTriggered: root.refreshKeyboardLayout() }
    Process {
        id: kbdProc
        command: ["hyprctl", "-j", "devices"]
        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    var d = JSON.parse(text), ks = d.keyboards || [], k = null, i;
                    for (i = 0; i < ks.length; i++) if (ks[i].main) { k = ks[i]; break; }
                    if (!k && ks.length) k = ks[0];
                    if (!k) return;
                    var codes = String(k.layout || "").split(",");
                    var list = [];
                    for (i = 0; i < codes.length; i++) {
                        var c = codes[i].trim();
                        if (c !== "") list.push({ code: c, name: root.kbNames[c] || c.toUpperCase() });
                    }
                    if (list.length <= 1) {
                        for (var j = 0; j < ks.length; j++) {
                            var otherCodes = String(ks[j].layout || "").split(",");
                            if (otherCodes.length > list.length) {
                                var olist = [];
                                for (var m = 0; m < otherCodes.length; m++) {
                                    var oc = otherCodes[m].trim();
                                    if (oc !== "") olist.push({ code: oc, name: root.kbNames[oc] || oc.toUpperCase() });
                                }
                                if (olist.length > list.length) { list = olist; k = ks[j]; }
                            }
                        }
                    }
                    root.kbMain = k.name || "";
                    root.kbLayouts = list;
                    root.kbSetActive(k.active_keymap || "", k.active_layout_index);
                } catch (err) { }
            }
        }
    }
    function kbSetActive(name, idx) {
        var L = kbLayouts, found = -1, i;
        var n = String(name || "").toLowerCase().trim();
        if (idx !== undefined && idx !== null && idx >= 0 && idx < L.length) found = idx;
        for (i = 0; found < 0 && i < L.length; i++) {
            if (L[i].name.toLowerCase() === n || L[i].code.toLowerCase() === n) found = i;
        }
        for (i = 0; found < 0 && i < L.length; i++) {
            var firstWord = L[i].name.toLowerCase().split(" ")[0];
            if (n !== "" && (n.indexOf(firstWord) === 0 || firstWord.indexOf(n) === 0)) found = i;
        }
        if (found >= 0) {
            kbIndex = found;
            keyboardLayout = L[found].code.substring(0, 2).toUpperCase();
        } else if (n !== "") {
            var words = n.split(/[\s,()_-]+/);
            var mapped = "";
            for (var w = 0; w < words.length; w++) {
                if (root.kbCodeAliases[words[w]]) { mapped = root.kbCodeAliases[words[w]]; break; }
            }
            keyboardLayout = mapped || String(name).replace(/[^A-Za-z]/g, "").substring(0, 2).toUpperCase() || "??";
        }
    }
    function switchKeyboardLayout(i) {
        var n = kbLayouts.length;
        if (n < 2) return;
        i = ((i % n) + n) % n;
        kbIndex = i; keyboardLayout = kbLayouts[i].code.substring(0, 2).toUpperCase();    // show it right away, the event confirms it
        if (macWm.provider !== "hyprland") {
            if (macWm.caps.keyboardLayoutSwitch === true) macWm.cycleKeyboardLayout()
        } else {
            Quickshell.execDetached(["hyprctl", "switchxkblayout", "all", String(i)])
        }
        kbEventRefresh.restart();
    }
    function cycleKeyboardLayout(step) { switchKeyboardLayout(kbIndex + (step === undefined ? 1 : step)); }
    Connections {
        target: macWm
        function onRawEvent(event) {
            if (event.name === "activelayout") {
                var d = String(event.data), c = d.indexOf(",");
                if (c < 0) return;
                var lay = d.substring(c + 1).trim();
                root.kbSetActive(lay, undefined);
                kbEventRefresh.restart();
            } else if (event.name === "configreloaded") root.refreshKeyboardLayout();
        }
    }

    // ═════════════ PRIVACY INDICATORS ═════════════
    // Computed from the live PipeWire graph: a link only counts while it is Active, so the dots appear the moment an app starts
    // using the microphone / a camera / a screen-share and vanish as soon as it stops. No polling, no pw-dump.
    PwObjectTracker { objects: Pipewire.linkGroups.values }
    function computePrivacy() {
        var mic = [], cam = [], share = [], L = Pipewire.linkGroups.values;
        function add(list, name) { if (list.indexOf(name) < 0) list.push(name); }
        for (var i = 0; i < L.length; i++) {
            var g = L[i];
            if (!g || g.state !== PwLinkState.Active) continue;
            var s = g.source, t = g.target;
            if (!s || !t || s.type === undefined) continue;
            var tp = t.properties || {}, sp = s.properties || {};
            var who = String(tp["application.name"] || tp["node.description"] || t.description || tp["node.name"] || t.name || "An app")
                .replace(/\s+(input|output)$/i, "");
            if ((t.type & PwNodeType.AudioInStream) === PwNodeType.AudioInStream) {
                // an app is recording from a real source (a monitor of a sink is "listening to the computer", not a microphone)
                if ((s.type & PwNodeType.Sink) !== 0) continue;
                if (String(tp["media.name"]).toLowerCase() === "peak detect" || String(tp["application.id"]).indexOf("pavucontrol") >= 0) continue;
                add(mic, who);
            } else if ((t.type & PwNodeType.Video) !== 0 && (s.type & PwNodeType.Video) !== 0) {
                var isCam = sp["device.api"] !== undefined || String(sp["media.role"]) === "Camera"
                            || String(sp["node.name"]).indexOf("v4l2") === 0 || String(sp["node.name"]).indexOf("libcamera") === 0;
                add(isCam ? cam : share, who);
            }
        }
        return { mic: mic, cam: cam, share: share };
    }
    readonly property var privacy: computePrivacy()
    readonly property bool privacyAny: privacy.mic.length > 0 || privacy.cam.length > 0 || privacy.share.length > 0 || recording
    readonly property var privacyDots: {
        var a = [];
        if (privacy.mic.length > 0) a.push("#FF9F0A");
        if (privacy.cam.length > 0) a.push("#30D158");
        if (privacy.share.length > 0 || recording) a.push("#BF5AF2");
        return a;
    }
    readonly property var privacyRows: {
        var a = [];
        if (privacy.mic.length > 0) a.push({ k: "mic", glyph: "mic", c: "#FF9F0A", title: I18n.tr("Microphone"), sub: privacy.mic.join(", ") });
        if (privacy.cam.length > 0) a.push({ k: "cam", glyph: "camera", c: "#30D158", title: "Camera", sub: privacy.cam.join(", ") });
        if (privacy.share.length > 0) a.push({ k: "share", glyph: "monitor", c: "#BF5AF2", title: I18n.tr("Screen Sharing"), sub: privacy.share.join(", ") });
        if (recording) a.push({ k: "rec", glyph: "monitor", c: "#BF5AF2", title: I18n.tr("Screen Recording"), sub: I18n.tr("Recording ") + recTime() });
        return a;
    }
    // ── screen recording ──
    // A recorder and the glass's live window captures all pull frames from Hyprland; together they made it cut our Wayland
    // connection ("invalid object NN") and the shell died. So the window captures sit out while recording (hub.captureQuiet),
    // the recorder starts only after they have settled, and it can never outlive the shell: before, every crash left a
    // wf-recorder behind that kept recording (that is where the extra wf-recorder processes came from).
    property bool recRun: false                 // wf-recorder is allowed to run (it follows `recording` after a short delay)
    property real recGuardUntil: 0
    Timer { id: recStartDelay; interval: 900; onTriggered: if (root.recording) root.recRun = true }
    Process {
        id: recordProc
        command: ["sh", "-c", [
            'f="$1"; out="$2"; pf="${XDG_RUNTIME_DIR:-/tmp}/macbar-recorder.pid"; log="${XDG_RUNTIME_DIR:-/tmp}/macbar-recorder.log"',
            'mkdir -p "$(dirname "$f")"',
            '# a recorder left behind by an earlier crash would record forever: finish it first',
            'if [ -f "$pf" ]; then op=$(cat "$pf" 2>/dev/null); if [ -n "$op" ] && [ "$(cat /proc/$op/comm 2>/dev/null)" = wf-recorder ]; then kill -INT "$op" 2>/dev/null; sleep 0.6; fi; fi',
            'echo $$ > "$pf"',
            'set -- -f "$f" -p preset=veryfast -p crf=20',
            '# with more than one monitor wf-recorder stops to ask which one (and fails with no terminal): record the focused one',
            '[ -n "$out" ] && set -- "$@" -o "$out"',
            'exec 2>"$log" </dev/null',
            '# wf-recorder records at the monitor refresh rate (144 fps on a 144 Hz screen): cap it at 60',
            'if wf-recorder --help 2>&1 | grep -q -- "--framerate"; then set -- "$@" -r 60; fi',
            '# --pdeathsig: if the shell dies, the recorder is told to finish (and close the file) instead of running on',
            'if command -v setpriv >/dev/null 2>&1; then exec setpriv --pdeathsig INT wf-recorder "$@"; fi',
            'exec wf-recorder "$@"'
        ].join("\n"), "sh", root.recordFile, macWm.focusedMonitor ? macWm.focusedMonitor.name : ""]
        running: root.recRun
        onExited: (code, status) => {
            root.recRun = false;
            if (root.recording) root.recording = false;
            Quickshell.execDetached(["sh", "-c", "rm -f \"${XDG_RUNTIME_DIR:-/tmp}/macbar-recorder.pid\"; if [ -s \"$1\" ]; then notify-send -a macbar 'Screen Recording Saved' \"$1\"; "
                + "elif ! command -v wf-recorder >/dev/null 2>&1; then notify-send -a macbar 'Screen Recording Failed' 'wf-recorder is not installed'; "
                + "else notify-send -a macbar 'Screen Recording Failed' \"$(grep -v '^\\s*$' \"${XDG_RUNTIME_DIR:-/tmp}/macbar-recorder.log\" 2>/dev/null | tail -n 2)\"; fi", "sh", root.recordFile]);
        }
    }
    function toggleRecording() {
        if (Date.now() < recGuardUntil) return;          // a double click must not start two recorders
        recGuardUntil = Date.now() + 1500;
        if (!recording) {
            recordFile = Quickshell.env("HOME") + "/Videos/Screen-Recording-" + Qt.formatDateTime(new Date(), "yyyyMMdd-HHmmss") + ".mp4";
            recSecs = 0;
            recording = true;                            // the glass captures go quiet right away ...
            recStartDelay.restart();                     // ... and the recorder follows once they have
        } else {
            recStartDelay.stop();
            recording = false;
            if (recRun) {
                // ask the recorder to finish (SIGINT: it writes the end of the file); recRun goes false when it has exited
                Quickshell.execDetached(["sh", "-c", "kill -INT \"$(cat \"${XDG_RUNTIME_DIR:-/tmp}/macbar-recorder.pid\" 2>/dev/null)\" 2>/dev/null || pkill -INT -x wf-recorder"]);
                recKill.restart();
            }
        }
    }
    Timer { id: recKill; interval: 10000; onTriggered: root.recRun = false }      // it did not finish by itself: stop the process
    Timer { interval: 1000; repeat: true; running: root.barActive && (root.recRun); onTriggered: root.recSecs++ }

    function recTime() {
        var m = Math.floor(recSecs / 60), r = recSecs % 60;
        return m + ":" + (r < 10 ? "0" : "") + r;
    }
    function pickColor() { sh("c=$(hyprpicker -a) && [ -n \"$c\" ] && notify-send -a macbar 'Color copied' \"$c\""); }
    // focus / night shift / keep awake
    property bool dnd: false
    onNotifDndChanged: if (dnd !== notifDnd) dnd = notifDnd
    onDndChanged: if (notifDnd !== dnd) notifDnd = dnd
    function toggleDnd() {
        dnd = !dnd;
        if (dnd) sh("dunstctl set-paused true 2>/dev/null || makoctl mode -a do-not-disturb 2>/dev/null || swaync-client -dn 2>/dev/null");
        else sh("dunstctl set-paused false 2>/dev/null || makoctl mode -r do-not-disturb 2>/dev/null || swaync-client -df 2>/dev/null");
    }
    readonly property bool nightOn: Shell.Nightlight.on
    readonly property int appliedNightTemp: Shell.Nightlight.temperature
    function setNightLight(enabled) { Shell.Nightlight.setEnabled(enabled === true, Shell.Nightlight.temperature); }
    function setNightTemp(temp) {
        const kelvin = Math.max(2500, Math.min(6000, Math.round(temp)));
        Shell.Nightlight.setTemperature(kelvin);
    }
    // Use Ryoku's durable caffeine and compositor idle-inhibit services.
    // Do not spawn a second init-specific inhibitor from the Store item.
    property bool keepAwake: Shell.Flags.keepAwake
    onKeepAwakeChanged: {
        if (Shell.Flags.keepAwake !== keepAwake)
            Shell.Flags.keepAwake = keepAwake;
    }
    Connections {
        target: Shell.Flags
        function onKeepAwakeChanged() {
            if (root.keepAwake !== Shell.Flags.keepAwake)
                root.keepAwake = Shell.Flags.keepAwake;
        }
    }

    // ═════════════ MENUS ═════════════
    function mi(label, shortcut, run) { return { kind: "item", label: label, shortcut: shortcut || "", run: run }; }
    function mc(label, run) { return { kind: "item", label: label, shortcut: "", run: run, confirm: true }; }
    function msep() { return { kind: "sep" }; }
    function ico(item, g) { item.glyph = g; return item; }
    // Hyprland 0.55+ is configured and driven in Lua: `hyprctl dispatch` takes a Lua expression (the old "killactive" style strings fail).
    function hlx(expr) {
        if (macWm.provider === "hyprland")
            Quickshell.execDetached(["hyprctl", "dispatch", expr])
        else
            macWm.dispatch(expr)
    }
    function disp(expr) { return function () { root.hlx(expr); }; }
    // Menu shortcuts are sent to the focused window with Hyprland's sendshortcut (no extra tool needed).
    // If some app ignores them, set this to true to type them with wtype instead.
    function keys(mods, k) {
        return function () {
            var targetAddr = root.activeWin ? (root.activeWin.address || "") : "";
            var modMap = {
                "ctrl": "ctrl", "control": "ctrl",
                "shift": "shift",
                "alt": "alt",
                "super": "logo", "win": "logo", "cmd": "logo"
            };
            var wtypeMods = mods.map(function(m) { return modMap[m.toLowerCase()] || m.toLowerCase(); });
            var hyprMods = mods.map(function(m) { return m.toUpperCase(); }).join(" ");
            var luaMods = mods.map(function(m) { return m.toUpperCase(); }).join(" + ");

            var kNorm = k;
            var wtypeK = k;
            if (k === "comma") { kNorm = "comma"; wtypeK = "comma"; }
            else if (k === "equal") { kNorm = "equal"; wtypeK = "equal"; }
            else if (k === "minus") { kNorm = "minus"; wtypeK = "minus"; }
            else if (k === "period") { kNorm = "period"; wtypeK = "period"; }

            var wtypeCmd = "wtype";
            for (var i = 0; i < wtypeMods.length; i++) wtypeCmd += " -M " + wtypeMods[i];
            wtypeCmd += " -k " + wtypeK;
            for (var j = wtypeMods.length - 1; j >= 0; j--) wtypeCmd += " -m " + wtypeMods[j];

            // off Hyprland the key goes to whatever window has focus
            var hypr = macWm.provider === "hyprland";
            var focusCmd = hypr && targetAddr !== "" ? "hyprctl dispatch focuswindow address:" + targetAddr + " >/dev/null 2>&1; sleep 0.04; " : "sleep 0.03; ";
            var sendArg = targetAddr !== "" ? (hyprMods !== "" ? hyprMods + ", " : "") + kNorm + ", address:" + targetAddr
                                           : (hyprMods !== "" ? hyprMods + ", " : "") + kNorm + ", activewindow";

            var fullScript = focusCmd + 'if command -v wtype >/dev/null 2>&1; then ' + wtypeCmd + '; '
                           + 'elif command -v ydotool >/dev/null 2>&1; then ydotool key ' + (mods.length ? mods.join("+") + "+" : "") + kNorm + '; '
                           + (hypr ? 'else hyprctl dispatch sendshortcut "' + sendArg + '" 2>/dev/null || hyprctl dispatch sendshortcut "' + (hyprMods ? hyprMods + ", " : "") + kNorm + ', activewindow" 2>/dev/null || true; ' : '')
                           + 'fi';

            Quickshell.execDetached(["sh", "-c", fullScript]);
        };
    }
    function mchk(label, shortcut, checked, run) { return { kind: "item", label: label, shortcut: shortcut || "", run: run, checked: checked === true }; }
    function dis(item, off) { if (off) item.disabled = true; return item; }

    // what kind of app is focused, so the menus can offer the right shortcuts
    function appKind(id) { return Applications.appKind(id); }
    function shot(region) {      // "" = whole screen, "sel" = pick an area (frozen-screen picker), otherwise "x,y WxH"
        if (region === "sel") shotStart();
        else shotFinish(region, "");
    }
    function shotWindow(aw) {
        if (!aw || !aw.at || !aw.size) return;
        shot(Math.round(aw.at[0]) + "," + Math.round(aw.at[1]) + " " + Math.round(aw.size[0]) + "x" + Math.round(aw.size[1]));
    }
    function aboutActive(aw, n) {
        var l = [];
        if (aw) {
            l.push("Class: " + aw["class"]);
            l.push("PID: " + aw.pid);
            if (aw.workspace) l.push("Workspace: " + aw.workspace.name);
            if (aw.title) l.push("Title: " + aw.title);
        } else l.push("Class: " + activeAppId);
        Quickshell.execDetached(["notify-send", "-a", "macbar", "About " + n, l.join("\n")]);
    }
    function forceQuitActive(aw) {
        if (aw && aw.pid > 0) Quickshell.execDetached(["kill", "-9", String(Math.floor(aw.pid))]);
    }
    function helpFor(id, n) {    // man page if there is one, otherwise a web search
        var c = (id || "").toLowerCase().replace(/[^a-z0-9._+-]/g, "");
        if (c === "") return;
        var q = encodeURIComponent(n + " linux help").replace(/'/g, "%27");
        sh("if man -w " + c + " >/dev/null 2>&1; then " + terminal + " -e man " + c + "; else xdg-open 'https://duckduckgo.com/?q=" + q + "'; fi");
    }
    function emoji() {
        sh("for c in emote bemoji smile rofimoji wofi-emoji; do command -v $c >/dev/null 2>&1 && exec $c; done");
    }
    function quitActive() {
        var tls = ToplevelManager.toplevels.values;
        for (var i = 0; i < tls.length; i++) if (tls[i].appId === activeAppId) tls[i].close();
    }
    function launchActive() {
        var e = lookup(activeAppId);
        if (e) e.execute();
    }
    // The menu-bar magnifier always opens Ryoku's currently selected app launcher.
    // The standalone Gokko Spotlight launcher opens its own UI through launcherOpenRequested.
    function search() { Quickshell.execDetached(["ryoku-shell", "launcher"]); }
    function spotOpen(mode) { search(); }
    // qs -c MacShell ipc call controlcenter toggle | open | close   (works with the menu bar switched off too)
    signal ccRequest(bool open)
    IpcHandler {
        target: root.launcherOnly ? "gokko-spotlight-controlcenter-internal" : "macshell-controlcenter"
        function toggle(): void { root.ccRequest(true); }
        function open(): void { root.ccRequest(true); }
        function close(): void { root.ccRequest(false); }
    }
    // Laptop / keyboard hardware keys (volume, mute, brightness). The compositor must bind the keys (the installer's
    // macshell.lua does); the shell then does the work itself, so the numbers, the on-screen display and the UI sounds
    // all stay in step.   qs -c MacShell ipc call hardware volumeUp | volumeDown | mute | micMute | brightnessUp | brightnessDown
    IpcHandler {
        target: root.launcherOnly ? "gokko-spotlight-hardware-internal" : "macshell-hardware"
        function volumeUp(): void { root.hwVolume(0.05); }
        function volumeDown(): void { root.hwVolume(-0.05); }
        function mute(): void { root.hwMute(); }
        function micMute(): void { root.hwMicMute(); }
        function brightnessUp(): void { root.hwBrightness(0.05); }
        function brightnessDown(): void { root.hwBrightness(-0.05); }
    }
    IpcHandler {
        target: "macshell-spotlight"
        function toggle(): void { root.search(); }
        function clipboard(): void { root.spotOpen("clip"); }
        function emoji(): void { root.spotOpen("emoji"); }
        function apps(): void { root.spotOpen("apps"); }
    }

    // the MacShell logo: the icon of MacShell's own windows in the Alt+Tab switcher
    readonly property string logoPath: decodeURIComponent(String(Qt.resolvedUrl("../assets/macshell-logo.png")).replace(/^file:\/\//, ""))
    // ── applications for Spotlight ──

    function menuModelFor(name) {
        var m = [], i;
        if (name === "apple") {
            m.push(ico(mi("About This Linux", "", function () {
                if (hub && hub.about) hub.about.open();
                else sh(terminal + " -e sh -c 'fastfetch || neofetch; echo; read -p \"Press Enter\" _'");
            }), "m_about"));
            m.push(msep());
            m.push(ico(mi("System Settings\u2026", "", function () { root.openSettings(); }), "gear"));
            m.push(msep());
            m.push(ico(mi("Sleep", "", function () { root.sleepMachine(); }), "moon"));
            m.push(ico(mc("Restart\u2026", function () { Shell.SessionActions.run("reboot"); }), "m_restart"));
            m.push(ico(mc("Shut Down\u2026", function () { Shell.SessionActions.run("shutdown"); }), "m_power"));
            m.push(msep());
            m.push(ico(mi("Lock Screen", "", function () { root.lockScreen(); }), "m_lock"));
            m.push(ico(mc("Log Out\u2026", function () { root.logOut(); }), "m_logout"));
        } else {
            var id = activeAppId.toLowerCase(), kind = appKind(id), has = activeAppId !== "";
            var aw = (has && activeWin && String(activeWin["class"]).toLowerCase() === id) ? activeWin : null;
            var term = kind === "terminal", browser = kind === "browser", files = kind === "files", editor = kind === "editor";
            var floating = aw ? aw.floating === true : false, fsMode = aw ? Number(aw.fullscreen) : 0;
            var n = appName;

            if (name === "app") {
                if (!has) {
                    m.push(mi("New Terminal", "", function () { sh(terminal); }));
                    m.push(mi("Open Home Folder", "", function () { sh(filesCmd); }));
                    m.push(msep());
                    m.push(mi("Search\u2026", "", function () { root.search(); }));
                } else {
                    m.push(mi(I18n.tr("About ") + n, "", function () { root.aboutActive(aw, n); }));
                    if (editor || files) {
                        m.push(msep());
                        m.push(mi("Preferences\u2026", "Ctrl+,", keys(["ctrl"], "comma")));
                    }
                    m.push(msep());
                    m.push(mi(I18n.tr("Hide ") + n, "", disp('hl.dsp.window.move({ workspace = "special:hidden", follow = false })')));
                    m.push(mi("Show Hidden Windows", "", disp('hl.dsp.workspace.toggle_special("hidden")')));
                    m.push(msep());
                    m.push(mi(I18n.tr("Quit ") + n, "Ctrl+Q", function () { root.quitActive(); }));
                    m.push(mc("Force Quit " + n, function () { root.forceQuitActive(aw); }));
                }
            } else if (name === "file") {
                if (!has) {
                    m.push(mi("New Terminal", "", function () { sh(terminal); }));
                    m.push(mi("New Files Window", "", function () { sh(filesCmd); }));
                } else {
                    m.push(mi("New Window", "", function () { root.launchActive(); }));
                    if (browser) {
                        var ff = /firefox|librewolf|floorp|zen|waterfox/.test(id);
                        m.push(mi("New Private Window", ff ? "Ctrl+Shift+P" : "Ctrl+Shift+N", keys(["ctrl", "shift"], ff ? "p" : "n")));
                    }
                    if (browser || files) m.push(mi("New Tab", "Ctrl+T", keys(["ctrl"], "t")));
                    if (term) m.push(mi("New Tab", "Ctrl+Shift+T", keys(["ctrl", "shift"], "t")));
                    if (browser) m.push(mi("Reopen Closed Tab", "Ctrl+Shift+T", keys(["ctrl", "shift"], "t")));
                    if (!term && !files) m.push(mi("Open\u2026", "Ctrl+O", keys(["ctrl"], "o")));
                    if (!term && !files) {
                        m.push(msep());
                        m.push(mi(browser ? "Save Page As\u2026" : "Save", "Ctrl+S", keys(["ctrl"], "s")));
                        if (!browser) m.push(mi("Save As\u2026", "Ctrl+Shift+S", keys(["ctrl", "shift"], "s")));
                        m.push(mi("Print\u2026", "Ctrl+P", keys(["ctrl"], "p")));
                    }
                    m.push(msep());
                    if (browser || files || editor) m.push(mi("Close Tab", "Ctrl+W", keys(["ctrl"], "w")));
                    if (term) m.push(mi("Close Tab", "Ctrl+Shift+W", keys(["ctrl", "shift"], "w")));
                    m.push(mi("Close Window", "", disp('hl.dsp.window.close()')));
                }
                m.push(msep());
                if (aw) m.push(mi("Screenshot Window", "", function () { root.shotWindow(aw); }));
                m.push(mi("Screenshot Selection\u2026", "", function () { root.shot("sel"); }));
                m.push(mi("Screenshot Screen", "", function () { root.shot(""); }));
                m.push(mi(root.recording ? "Stop Screen Recording" : "Start Screen Recording", "", function () { root.toggleRecording(); }));
                m.push(mi("Pick Color", "", function () { root.pickColor(); }));
            } else if (name === "edit") {
                if (has && term) {
                    m.push(mi("Copy", "Ctrl+Shift+C", keys(["ctrl", "shift"], "c")));
                    m.push(mi("Paste", "Ctrl+Shift+V", keys(["ctrl", "shift"], "v")));
                } else if (has) {
                    m.push(mi("Undo", "Ctrl+Z", keys(["ctrl"], "z")));
                    m.push(mi("Redo", "Ctrl+Shift+Z", keys(["ctrl", "shift"], "z")));
                    m.push(msep());
                    m.push(mi("Cut", "Ctrl+X", keys(["ctrl"], "x")));
                    m.push(mi("Copy", "Ctrl+C", keys(["ctrl"], "c")));
                    m.push(mi("Paste", "Ctrl+V", keys(["ctrl"], "v")));
                    if (browser || editor) m.push(mi("Paste and Match Style", "Ctrl+Shift+V", keys(["ctrl", "shift"], "v")));
                    m.push(mi("Select All", "Ctrl+A", keys(["ctrl"], "a")));
                    m.push(msep());
                    m.push(mi("Find\u2026", "Ctrl+F", keys(["ctrl"], "f")));
                }
                if (has) m.push(msep());
            } else if (name === "view") {
                if (has) {
                    m.push(mi(fsMode === 2 ? "Exit Full Screen" : "Enter Full Screen", "", disp('hl.dsp.window.fullscreen({ mode = "fullscreen", action = "toggle" })')));
                    m.push(msep());
                    m.push(mchk("Floating", "", floating, disp('hl.dsp.window.float({ action = "toggle" })')));
                    m.push(dis(mchk("Pin to All Workspaces", "", aw && aw.pinned === true, disp('hl.dsp.window.pin({ action = "toggle" })')), !floating));
                    m.push(dis(mi("Center Window", "", disp('hl.dsp.window.center()')), !floating));
                    m.push(dis(mi("Toggle Split Direction", "", disp('hl.dsp.layout("togglesplit")')), floating));
                    if (!term) {
                        m.push(msep());
                        m.push(mi("Actual Size", "Ctrl+0", keys(["ctrl"], "0")));
                        m.push(mi("Zoom In", "Ctrl+=", keys(["ctrl"], "equal")));
                        m.push(mi("Zoom Out", "Ctrl+-", keys(["ctrl"], "minus")));
                    }
                    if (browser || files) {
                        m.push(msep());
                        m.push(mi("Reload", "F5", keys([], "F5")));
                        if (browser) {
                            m.push(mi("Reload Ignoring Cache", "Ctrl+Shift+R", keys(["ctrl", "shift"], "r")));
                            m.push(mi("Developer Tools", "F12", keys([], "F12")));
                        }
                    }
                    m.push(msep());
                }
                m.push(mchk("Dark Mode", "", root.darkMode, function () { root.setAppearance(root.darkMode ? "light" : "dark"); }));
            } else if (name === "window") {
                if (has) {
                    m.push(mi("Minimize", "", disp('hl.dsp.window.move({ workspace = "special:minimized", follow = false })')));
                    m.push(mchk("Zoom", "", fsMode === 1, disp('hl.dsp.window.fullscreen({ mode = "maximized", action = "toggle" })')));
                    m.push(mi(floating ? "Tile Window" : "Float Window", "", disp('hl.dsp.window.float({ action = "toggle" })')));
                    m.push(msep());
                    m.push(mi("Move Window Left", "", disp('hl.dsp.window.move({ direction = "left" })')));
                    m.push(mi("Move Window Right", "", disp('hl.dsp.window.move({ direction = "right" })')));
                    m.push(mi("Make Wider", "", disp('hl.dsp.window.resize({ x = 100, y = 0, relative = true })')));
                    m.push(mi("Make Narrower", "", disp('hl.dsp.window.resize({ x = -100, y = 0, relative = true })')));
                    if (Quickshell.screens.length > 1) m.push(mi("Move to Next Monitor", "", disp('hl.dsp.window.move({ monitor = "+1" })')));
                    m.push(mi("Move to Next Workspace", "", disp('hl.dsp.window.move({ workspace = "+1" })')));
                    m.push(mi("Move to Previous Workspace", "", disp('hl.dsp.window.move({ workspace = "-1" })')));
                    m.push(msep());
                }
                m.push(mi("Show Hidden Windows", "", disp('hl.dsp.workspace.toggle_special("hidden")')));
                m.push(mi("Show Minimized Windows", "", disp('hl.dsp.workspace.toggle_special("minimized")')));
                var tls = ToplevelManager.toplevels.values;
                if (tls.length > 0) m.push(msep());
                for (i = 0; i < tls.length && i < 8; i++) {
                    (function (w) {
                        var t = (w.title && w.title.length > 0) ? w.title : w.appId;
                        m.push(mchk(t, "", w.activated, function () { w.activate(); }));
                    })(tls[i]);
                }
            } else if (name === "help") {
                m.push(mi("Search\u2026", "", function () { root.search(); }));
                if (has) m.push(mi(n + " Help", "", function () { root.helpFor(id, n); }));
                m.push(msep());
                m.push(mi("Quickshell Documentation", "", function () { Quickshell.execDetached(["xdg-open", "https://quickshell.org/docs"]); }));
            }
        }
        return m;
    }

    // ═════════════ SCREENSHOT (Print key) ═════════════
    // Same flow as Noctalia: every output is snapshotted first (grim), the frozen frame is shown dimmed, you drag a region and
    // the final PNG is cropped from that frozen frame, so nothing that moves while you select ends up in the picture.
    property bool shotOpen: false             // the picker overlay is showing
    property bool shotBusy: false             // taking the snapshots
    property int shotId: 0
    readonly property string shotTmp: Quickshell.env("XDG_RUNTIME_DIR") || "/tmp"
    readonly property string shotFinishScript: [
        "d=\"$1\"; sv=\"$2\"; cl=\"$3\"; nt=\"$4\"; tmp=\"$5\"; g=\"$6\"",
        "if [ \"$g\" = '@' ]; then :; elif [ -n \"$g\" ]; then grim -g \"$g\" \"$tmp\"; else grim \"$tmp\"; fi || exit 1",
        "[ -s \"$tmp\" ] || exit 1",
        "f=\"$tmp\"",
        "if [ \"$sv\" = 1 ]; then",
        "  [ -z \"$d\" ] && d=\"$HOME/Pictures/Screenshots\"",
        "  case \"$d\" in '~') d=\"$HOME\";; '~/'*) d=\"$HOME/${d#'~/'}\";; esac",
        "  n=\"$d/Screenshot-$(date +%F_%H-%M-%S).png\"",
        "  mkdir -p \"$d\" && mv -f \"$tmp\" \"$n\" && f=\"$n\"",
        "fi",
        "[ \"$cl\" = 1 ] && wl-copy --type image/png < \"$f\"",
        "if [ \"$nt\" = 1 ]; then if [ \"$f\" = \"$tmp\" ]; then notify-send -a macbar 'Screenshot copied' 'Copied to the clipboard'; else notify-send -a macbar 'Screenshot saved' \"$f\"; fi; fi",
        "[ \"$f\" = \"$tmp\" ] && rm -f \"$tmp\"",
        "true"
    ].join("\n")
    // geom: "" = whole screen, "x,y WxH" = that area, "@" = `tmpPath` already holds the finished PNG (from the picker)
    function shotFinish(geom, tmpPath) {
        playSound("shutter", 0.8);
        var tmp = tmpPath || (shotTmp + "/macshot-out-" + Date.now() + ".png");
        var save = screenshotSave || !screenshotClipboard;          // never end up with nowhere to put it
        Quickshell.execDetached(["sh", "-c", shotFinishScript, "sh", screenshotDir, save ? "1" : "0", screenshotClipboard ? "1" : "0",
                                 screenshotNotify ? "1" : "0", tmp, geom]);
    }
    function shotStart() {
        if (shotOpen) { shotClose(); return; }
        if (shotBusy) return;
        var scr = Quickshell.screens, names = [];
        for (var i = 0; i < scr.length; i++) names.push(scr[i].name);
        if (names.length === 0) return;
        shotBusy = true;
        shotId++;
        shotSnap.command = ["sh", "-c",
            "d=\"$1\"; i=\"$2\"; shift 2; for n in \"$@\"; do grim -t ppm -o \"$n\" \"$d/macshot-$i-$n.ppm\" & done; wait; "
            + "for n in \"$@\"; do [ -s \"$d/macshot-$i-$n.ppm\" ] || exit 1; done", "sh", shotTmp, String(shotId)].concat(names);
        shotSnap.running = true;
    }
    function shotClose() {
        shotOpen = false;
        Quickshell.execDetached(["sh", "-c", "rm -f \"$1\"/macshot-*.ppm", "sh", shotTmp]);
    }
    Process {
        id: shotSnap
        onExited: (code, status) => {
            root.shotBusy = false;
            if (code === 0) root.shotOpen = true;
            else root.shotClose();
        }
    }
    IpcHandler {
        target: root.launcherOnly ? "gokko-spotlight-screenshot-internal" : "macshell-screenshot"
        function region(): void { root.shotStart(); }
        function screen(): void { root.shotFinish("", ""); }
        function window(): void { root.shotWindow(root.activeWin); }
    }


    // ═════════════ ANIMATED WALLPAPER: decode only what can be seen ═════════════
    // When windows cover a monitor's desktop (or one is fullscreen) its video pauses; it resumes as soon as the desktop
    // shows again. One check per window event (open / close / move / workspace / fullscreen), nothing in between.
    readonly property bool videoWall: wallpaperVideo !== ""
    property var wallPaused: ({})          // output → paused (video wallpaper)
    // output → its desktop is completely hidden behind windows (or one is fullscreen). Always tracked: the desktop
    // widgets stop drawing on covered screens (culling), and a video wallpaper pauses there.
    property var screenCovered: ({})
    // output → a window is FULLSCREEN there: only then do the desktop widgets stop drawing (a focused or tiled
    // window that merely covers the desktop keeps them alive)
    property var screenFullscreen: ({})
    readonly property string wallPauseScript: Quickshell.env("HOME") + "/.config/hypr-macshell/scripts/macshell-wallpause.sh"
    Process {
        id: coverProbe
        command: ["sh", "-c", "printf '{\"m\":'; hyprctl -j monitors; printf ',\"c\":'; hyprctl -j clients; printf '}'"]
        stdout: StdioCollector {
            onStreamFinished: {
                var o; try { o = JSON.parse(text); } catch (e) { return; }
                var next = {}, fullMap = {};
                for (var i = 0; i < o.m.length; i++) {
                    var m = o.m[i], ws = m.activeWorkspace ? m.activeWorkspace.id : -999, mw = m.width / (m.scale || 1), mh = m.height / (m.scale || 1);
                    var area = 0, full = false;
                    for (var j = 0; j < o.c.length; j++) {
                        var c = o.c[j];
                        if (!c.mapped || c.hidden || c.monitor !== m.id || c.workspace.id !== ws) continue;
                        if (c.fullscreen > 0 || c.fullscreen === true) { full = true; break; }
                        if (!c.floating) area += Math.min(c.size[0], mw) * Math.min(c.size[1], mh);
                    }
                    next[m.name] = full || area >= mw * mh * 0.86;
                    fullMap[m.name] = full;
                }
                var sameF = true;
                for (var f in fullMap) if (fullMap[f] !== (root.screenFullscreen[f] === true)) sameF = false;
                if (!sameF) root.screenFullscreen = fullMap;
                var same = true;
                for (var q in next) if (next[q] !== (root.screenCovered[q] === true)) same = false;
                if (!same) root.screenCovered = next;
                if (!root.videoWall) return;
                for (var k in next) if (next[k] !== (root.wallPaused[k] === true))
                    Quickshell.execDetached([root.wallPauseScript, k, next[k] ? "pause" : "resume"]);
                root.wallPaused = next;
            }
        }
    }
    function updateCoverage() {
        if (!macWm.ready) return
        const mons = macWm.monitorRows
        const wins = macWm.clientRows
        var covered = {}, fullscreen = {}
        for (var i = 0; i < mons.length; i++) {
            const m = mons[i]
            const ws = String(m.activeWorkspace.id)
            const total = Math.max(1, m.width * m.height)
            var area = 0, full = false
            for (var j = 0; j < wins.length; j++) {
                const w = wins[j]
                if (w.monitor !== i || String(w.workspace.id) !== ws) continue
                if (w.fullscreen) { full = true; break }
                if (!w.floating) area += Math.min(w.size[0], m.width) * Math.min(w.size[1], m.height)
            }
            covered[m.name] = full || area >= total * 0.86
            fullscreen[m.name] = full
        }
        screenCovered = covered
        screenFullscreen = fullscreen
    }
    Timer { id: coverDelay; interval: 300; onTriggered: root.updateCoverage() }
    Timer { interval: 1500; running: root.barActive; onTriggered: coverDelay.restart() }      // first check after start-up
    onVideoWallChanged: { wallPaused = ({}); if (videoWall) coverDelay.restart(); }
    Connections {
        target: macWm
        function onRawEvent(event) {
            var n = event.name;
            if (n === "openwindow" || n === "closewindow" || n === "movewindowv2" || n === "workspacev2" || n === "fullscreen"
                || n === "changefloatingmode" || n === "focusedmonv2" || n === "activespecialv2") coverDelay.restart();
        }
    }

    // ═════════════ ANIMATED WALLPAPER IN THE GLASS: one small copy, never the full video ═════════════
    // Every glass (bar, Dock, Settings, each desktop widget) runs its own decoder. Decoding the original (often 4K) video that many times is
    // what used to take gigabytes. The glass is blurred and refracted anyway, so it plays a 720 px / 30 fps copy instead (cached in
    // ~/.cache/macshell/glass, built once with ffmpeg at low priority). Until that copy exists the glass shows the still picture.
    // Without ffmpeg (or if the build fails) the original video is used, so the switch still works.
    property var glassProxy: ({})              // video path → small copy, ready
    property var glassProxyFailed: ({})        // video path → true when no copy could be made
    property string glassProxyFor: ""          // the video the build process is working on right now
    readonly property int glassProxyWidth: 720
    readonly property int glassProxyFps: 30
    readonly property string glassVideo: {
        if (!liveWallGlass || wallpaperVideo === "") return "";
        var p = glassProxy[wallpaperVideo];
        if (p) return p;
        return glassProxyFailed[wallpaperVideo] === true ? wallpaperVideo : "";
    }
    function glassProxyEnsure() {
        if (!liveWallGlass || wallpaperVideo === "" || glassProxy[wallpaperVideo] || glassProxyFailed[wallpaperVideo] === true) return;
        if (glassProxyBuild.running) return;                      // onExited calls this again for whatever is current by then
        glassProxyFor = wallpaperVideo;
        glassProxyBuild.command = ["sh", "-c", [
            'v="$1"; w="$2"; f="$3"',
            'command -v ffmpeg >/dev/null 2>&1 || exit 1',
            'd="$HOME/.cache/macshell/glass"; mkdir -p "$d"',
            'find "$d" -name "*.mp4" -mtime +60 -delete 2>/dev/null',
            'k="$(printf "%s:%s:%s:%s" "$v" "$(stat -c %Y "$v" 2>/dev/null)" "$w" "$f" | md5sum | cut -c1-16)"',
            'o="$d/$k.mp4"',
            'if [ ! -s "$o" ]; then',
            '  t="$d/$k.part.mp4"',
            '  nice -n 15 ffmpeg -loglevel error -y -i "$v" -an -sn -dn -vf "fps=$f,scale=\'min($w,iw)\':-2" -c:v libx264 -preset veryfast -crf 30 -pix_fmt yuv420p -g 60 -movflags +faststart -f mp4 "$t" </dev/null >/dev/null 2>&1 \\',
            '    && mv -f "$t" "$o" || { rm -f "$t"; exit 1; }',
            'fi',
            'printf "P:%s\\n" "$o"'
        ].join("\n"), "sh", glassProxyFor, String(glassProxyWidth), String(glassProxyFps)];
        glassProxyBuild.running = true;
    }
    Process {
        id: glassProxyBuild
        stdout: StdioCollector {
            onStreamFinished: {
                var m = /^P:(.+)$/m.exec(text);
                var v = root.glassProxyFor;
                if (m) { var ok = Object.assign({}, root.glassProxy); ok[v] = m[1]; root.glassProxy = ok; }
            }
        }
        onExited: (code, status) => {
            var v = root.glassProxyFor;
            if (code !== 0 && !root.glassProxy[v]) { var bad = Object.assign({}, root.glassProxyFailed); bad[v] = true; root.glassProxyFailed = bad; }
            root.glassProxyFor = "";
            root.glassProxyEnsure();
        }
    }
    onLiveWallGlassChanged: glassProxyEnsure()
    onWallpaperVideoChanged: glassProxyEnsure()
    Timer { interval: 2500; running: root.barActive; onTriggered: root.glassProxyEnsure() }      // the saved settings are in by now

    // ═════════════ GAME MODE ═════════════
    readonly property string gamingScript: Quickshell.env("HOME") + "/.config/hypr-macshell/scripts/macshell-gaming.sh"
    property bool gamingApplied: false
    onGamingChanged: gamingApply.restart()
    Timer {
        id: gamingApply
        interval: 150
        onTriggered: {
            if (!root.settingsReady || root.gaming === root.gamingApplied) return;
            root.gamingApplied = root.gaming;
            Quickshell.execDetached([root.gamingScript, root.gaming ? "on" : "off"]);
            if (root.uiSounds) Quickshell.execDetached(["pw-play", "--volume=0.6", root.soundDir + "/tink.wav"]);
        }
    }
    // a crash while Game Mode was on leaves Hyprland without blur/animations: put them back at start
    Timer { interval: 1500; running: root.barActive; onTriggered: { if (!root.gaming) Quickshell.execDetached([root.gamingScript, "off"]); else gamingApply.restart(); } }
    // Automatic: on while the focused window is a fullscreen game
    readonly property var gameClassRe: /^(steam_app_\d+|gamescope|org\.vinegarhq\.sober|sober|robloxplayer.*|minecraft.*|com\.mojang.*|lutris|heroic|.*\.exe|osu!?|cs2|dota2|hl2_linux|factorio|terraria.*|stardew.*)$/i
    Process {
        id: gameProbe
        command: ["hyprctl", "-j", "activewindow"]
        stdout: StdioCollector {
            onStreamFinished: {
                var w = {};
                try { w = JSON.parse(text || "{}"); } catch (e) { w = {}; }
                var cls = (w["class"] || w.initialClass || "");
                root.gamingAutoActive = root.gamingAuto && (w.fullscreen > 0 || w.fullscreen === true) && root.gameClassRe.test(cls);
            }
        }
    }
    // Game Mode is Hyprland's blur and animation switch
    Timer { id: gameProbeDelay; interval: 250; onTriggered: if (root.barActive && macWm.provider === "hyprland" && !gameProbe.running) gameProbe.running = true }
    Connections {
        target: macWm
        function onRawEvent(event) {
            var n = event.name;
            if (n === "fullscreen" || n === "activewindowv2" || n === "closewindow" || n === "workspacev2") gameProbeDelay.restart();
        }
    }
    onGamingAutoChanged: { if (!gamingAuto) gamingAutoActive = false; else gameProbeDelay.restart(); }

    // ═════════════ SETTINGS PERSISTENCE ═════════════
    readonly property string settingsSig: settingKeys.map(function (k) { return String(root[k]); }).join("|")
    property bool settingsReady: false
    onSettingsSigChanged: if (settingsReady) saveTimer.restart()
    Timer { id: saveTimer; interval: 400; onTriggered: root.saveSettings() }

    function saveSettings() {
        var o = {};
        for (var i = 0; i < settingKeys.length; i++) {
            var k = settingKeys[i];
            o[k] = (k === "accent") ? String(root[k]) : root[k];
        }
        if (root.hub) o._ryokuLogoMigrated = true;
        Preferences.update(o);
    }
    function applySettings(o, keysToApply) {
        if (!o || typeof o !== "object") return;
        for (var i = 0; i < keysToApply.length; i++) {
            var k = keysToApply[i];
            if (o[k] === undefined) continue;
            try { root[k] = o[k]; } catch (err) { }
        }
    }
    function resetSettings() {
        barEnabled = true;
        darkMode = true; appearanceMode = "dark"; accent = "#0a84ff"; fontFamily = "Open Runde"; glassOpacity = 0.42; glassBlur = 5; barBgOpacity = 0.10; glassRealtime = false; liveWallGlass = false;
        barStyle = "liquid"; use24h = true; showDate = true; showSeconds = false; showBatteryPercent = true;
        showTray = true; showSearch = true;
        spotlightEnabled = true; ccEnabled = true; notificationsEnabled = true; clockAppEnabled = true; ccStyle = "tiles";
        barLogoMode = hub ? "auto" : "arch"; barCustomLogoPath = "";
        barWidgets = ["appleMenu", "appMenus", "workspaces", "volume", "keyboard", "notifications", "wifi", "bluetooth", "privacy", "controlCenter", "clock"];
        ccControls = ccDefault.slice();
    }

    function readSettings() {
        if (!Preferences.ready) return;
        root.applySettings(Preferences.document, root.settingKeys);
            if (!root.ccMigGame) {
                root.ccMigGame = true;
                var cg = root.ccControls.slice();
                if (cg.indexOf("gaming") < 0) { var ri = cg.indexOf("record"); cg.splice(ri >= 0 ? ri + 1 : cg.length, 0, "gaming"); root.ccControls = cg; }
            }
            if (!root.ccMigRec) {
                root.ccMigRec = true;
                var cl = root.ccControls.slice();
                if (cl.indexOf("record") < 0) { var fi = cl.indexOf("focus"); cl.splice(fi >= 0 ? fi + 1 : cl.length, 0, "record"); root.ccControls = cl; }
            }
            root.settingsReady = true;
            if (root.barActive) inputApplyT.restart();
            if (root.barStyle === "liquid") root.startGlass();
    }
    Connections {
        target: Preferences
        function onDocumentChanged() { root.readSettings(); }
        function onReadyChanged() { root.readSettings(); }
    }

    // ═════════════ LIQUID GLASS BACKEND (same pipeline as macdock) ═════════════
    readonly property string glassState: hub ? hub.glass.state : "idle"
    readonly property bool liquidActive: barStyle === "liquid" && glassState === "ready" && !gaming
    readonly property url glassShaderUrl: hub ? hub.glass.shaderUrl : ""
    function startGlass() { if (hub) hub.glass.start(); }
    function glassFailed() { if (hub) hub.glass.state = "failed"; }
    onBarStyleChanged: if (barStyle === "liquid") startGlass()

    // wallpaper the glass refracts (override → Noctalia settings.toml → awww/swww/hyprpaper)
    readonly property var wallpaperMap: hub ? hub.wallpaperMap : ({})
    Binding { target: root.hub; property: "barWantsWallpaper"; when: !!root.hub; value: root.liquidActive }
    function wallpaperFor(screenName) {
        var current = wallpaperMap["wallpaper.monitors." + screenName]
                   || wallpaperMap["wallpaper.last"] || wallpaperMap["wallpaper.default"] || "";
        // Ryogami is authoritative on Niri: don't keep showing a former MacShell override.
        // On Niri, never fall back to a stale MacShell wallpaper override.
        // The shared Ryogami poster bridge is the only wallpaper authority.
        var p = root.nativeBackdrop ? current
            : (wallpaperPath !== "" ? wallpaperPath : current);
        if (p.indexOf("~/") === 0) p = Quickshell.env("HOME") + p.substring(1);
        return p;
    }
    function fileUrl(p) {
        if (p === "") return "";
        if (p.indexOf("file://") === 0) return p;
        if (p.charAt(0) !== "/") return "";
        return "file://" + encodeURI(p).replace(/#/g, "%23").replace(/\?/g, "%3F");
    }
    property color wallpaperAccent: "#8A9AB5"      // most common colour of the current wallpaper
    property string wallpaperAccentFor: ""         // image the accent above was sampled from
    // the menu border: same hue as the wallpaper's dominant colour, lifted (dark panels) or deepened (light panels)
    // so it stays readable on the glass whatever the wallpaper is
    readonly property color menuBorderColor: {
        var c = wallpaperAccent;
        var h = c.hslHue < 0 ? 0 : c.hslHue, sat = c.hslSaturation, l = c.hslLightness;
        var s2 = sat < 0.06 ? sat : Math.max(0.28, Math.min(0.75, sat));     // greys stay grey
        var l2 = panelDarkMode ? Math.max(0.66, Math.min(0.86, l * 0.5 + 0.50))
                               : Math.max(0.30, Math.min(0.52, l * 0.5 + 0.05));
        return Qt.hsla(h, s2, l2, 1);
    }
    property string awwwWallpaperPath: ""
    readonly property string dominantWallpaperPath: {
        // Only non-Niri legacy sessions use awww as their wallpaper source.
        if (!(root.nativeBackdrop) && root.awwwWallpaperPath !== "") return root.awwwWallpaperPath;
        var screens = Quickshell.screens;
        return root.wallpaperFor(screens && screens.length ? screens[0].name : "");
    }
    property bool wallpaperSampleForce: true
    onWallpaperPathChanged: { wallpaperSampleForce = true; wallpaperColorTimer.restart(); }
    onWallpaperMapChanged: { wallpaperSampleForce = true; wallpaperColorTimer.restart(); }
    onDominantWallpaperPathChanged: { wallpaperSampleForce = true; wallpaperColorTimer.restart(); }
    function sampleWallpaperColor() {
        if (awwwQueryProc.running || wallpaperColorProc.running) { wallpaperColorTimer.restart(); return; }
        awwwQueryProc.running = true;
    }
    Timer { id: wallpaperColorTimer; interval: 500; onTriggered: root.sampleWallpaperColor() }
    // wallpapers changed from outside the shell (another tool, a script): notice within half a minute.
    // Cheap: it only re-reads the wallpaper's path and re-samples when that path differs.
    Timer { interval: 30000; repeat: true; running: root.barActive && (root.barEnabled && !root.gaming); onTriggered: root.sampleWallpaperColor() }
    Process {
        id: awwwQueryProc
        // always exits 0 (even without awww installed) so the sampler below runs on the fallback wallpaper path
        command: ["sh", "-c", "awww query -j 2>/dev/null || swww query -j 2>/dev/null || true"]
        stdout: StdioCollector {
            onStreamFinished: {
                var out = text.trim(), path = "";
                try {
                    var data = JSON.parse(out);
                    function findImage(v) {
                        if (!v || typeof v !== "object") return "";
                        if (typeof v.image === "string" && v.image !== "") return v.image;
                        for (var k in v) { var found = findImage(v[k]); if (found) return found; }
                        return "";
                    }
                    path = findImage(data);
                } catch (e) {
                    var match = out.match(/image:\s*(.+)/i);
                    if (match) path = match[1].trim();
                }
                if (path.indexOf("~/") === 0) path = Quickshell.env("HOME") + path.substring(1);
                if (root.awwwWallpaperPath !== path) root.awwwWallpaperPath = path;
                var fallback = root.wallpaperFor(Quickshell.screens && Quickshell.screens.length ? Quickshell.screens[0].name : "");
                var p = root.nativeBackdrop ? fallback : (path || fallback);
                if (p.indexOf("file://") === 0) p = decodeURIComponent(p.substring(7));
                if (p === "") return;
                if (p === root.wallpaperAccentFor && !root.wallpaperSampleForce) return;   // same picture, nothing to do
                root.wallpaperSampleForce = false;
                wallpaperColorProc.samplePath = p;
                // [0] = first frame only (animated gifs); ImageMagick 7 (magick) or 6 (convert)
                wallpaperColorProc.command = ["sh", "-c",
                    'f="$1"; for t in magick convert; do command -v "$t" >/dev/null 2>&1 && ' +
                    '{ "$t" "${f}[0]" -alpha off -resize 64x64! -colors 8 -depth 8 -format %c histogram:info:- 2>/dev/null && exit 0; }; done; exit 0',
                    "sh", p];
                wallpaperColorProc.running = true;
            }
        }
    }
    Process {
        id: wallpaperColorProc
        property string samplePath: ""
        stdout: StdioCollector {
            onStreamFinished: {
                var rows = text.split("\n"), bestCount = -1, bestColor = "";
                for (var i = 0; i < rows.length; i++) {
                    var m = rows[i].match(/^\s*(\d+):.*?(#[0-9a-f]{6})/i);
                    if (m && Number(m[1]) > bestCount) { bestCount = Number(m[1]); bestColor = m[2]; }
                }
                if (bestColor) { root.wallpaperAccent = bestColor; root.wallpaperAccentFor = wallpaperColorProc.samplePath; }
            }
        }
    }

    // live window geometry for the backdrop (polled only while a glass popover is open)
    readonly property var monData: hub ? hub.monData : []
    readonly property var glassClients: hub ? hub.glassClients : []
    property int popCount: 0
    onBarEnabledChanged: if (!barEnabled) popCount = 0
    Binding { target: root.hub; property: "barWantsGeo"; when: !!root.hub;
        value: root.barActive && root.liquidActive && !(root.nativeBackdrop) }
    // window captures are admitted by the shared gate in shell.qml (hub.tlFor): 0.2 s after a window appears, one every 110 ms

    Component.onCompleted: {
        readSettings();
        syncAppKeys();
        Quickshell.execDetached(["mkdir", "-p", configDir]);
        if (barActive) {
            wallpaperColorTimer.start();
            refreshWifi();
            refreshKeyboardLayout();
            refreshConnections();
        }
    }

    // ═════════════ SETTINGS ═════════════
    // The settings window now lives in MacDock.qml (one window for the whole shell).
    function openSettings(pane) { if (hub) hub.openSettings(pane || "menubar"); }

    // ═════════════ THE BAR ═════════════
    // ═════════════ NOTIFICATIONS ═════════════
    // Receives org.freedesktop.Notifications on D-Bus (stop dunst / mako / swaync first — only one daemon can own the name).
    // IPC: qs -c MacShell ipc call notifications open | close | clear   (opens on the focused screen)
    signal notifPopRequest(bool open)
    property bool notifDnd: false            // Do Not Disturb: still stored in the centre, but no popups
    property real notifBlur: 14              // blur of the notification glass (smooth two-pass Gaussian, same method as the Blur slider)
    property int notifUnread: 0
    property int notifSeq: 0
    property var notifRefs: ({})
    ListModel { id: notifHist }              // notification centre history, newest first
    ListModel { id: notifToasts }            // popups currently on screen, newest first

    // switched off: no daemon at all, so mako / dunst / swaync can own the D-Bus name instead
    Loader {
        active: false
        sourceComponent: NotificationServer {
            keepOnReload: false
            bodySupported: true
            bodyMarkupSupported: false
            imageSupported: true
            actionsSupported: true
            persistenceSupported: true
            onNotification: n => root.notifReceive(n)
        }
    }
    property var bridgedNotificationIds: ({})
    property double bridgeStartedAt: Date.now()

    function syncRyokuNotifications() {
        if (!barActive) return;
        const notifications = Shell.Notifs.tracked || [];
        for (const n of notifications) {
            const key = String(n.id);
            if (root.bridgedNotificationIds[key])
                continue;
            root.bridgedNotificationIds[key] = true;
            if (Number(Shell.Notifs.arrivalMs[n.id] || 0) >= root.bridgeStartedAt)
                root.notifReceive(n);
        }
    }

    Connections {
        target: Shell.Notifs
        Component.onCompleted: Qt.callLater(root.syncRyokuNotifications)
        function onTrackedChanged() { root.syncRyokuNotifications(); }
    }

    function notifIndex(model, id) {
        for (var i = 0; i < model.count; i++) if (model.get(i).nid === id) return i;
        return -1;
    }
    // System notifications get the UI sound; apps (Discord, Spotify, browsers…) play their own, so they stay silent here
    readonly property var systemNotifApps: ["", "macbar", "macshell", "settings", "system", "notify-send", "networkmanager", "network",
        "power", "upower", "battery", "udiskie", "udisks", "disks", "polkit", "systemd", "screenshot", "grim", "hyprland", "bluetooth", "blueman", "updates"]
    function isSystemNotif(n) {
        var app = (n.appName || "").toLowerCase();
        try { if (n.hints && (n.hints["sound-file"] || n.hints["sound-name"])) return false; } catch (e) {}
        return systemNotifApps.indexOf(app) >= 0;
    }
    function notifReceive(n) {
        n.tracked = true;
        var id = ++root.notifSeq;
        root.notifRefs[id] = n;
        var ic = "";
        if (n.image && n.image !== "") ic = n.image;
        else if (n.appIcon && n.appIcon !== "") ic = Quickshell.iconPath(n.appIcon, true);
        var urg = 1;
        if (n.urgency === NotificationUrgency.Critical) urg = 2;
        else if (n.urgency === NotificationUrgency.Low) urg = 0;
        var rec = {
            nid: id, app: n.appName || "", summary: n.summary || "", body: n.body || "",
            icon: ic || "", urgency: urg, time: Date.now(),
            timeout: n.expireTimeout > 0 ? Math.round(n.expireTimeout * 1000) : 0
        };
        notifHist.insert(0, rec);
        while (notifHist.count > 60) {
            var old = notifHist.get(notifHist.count - 1).nid;
            notifHist.remove(notifHist.count - 1);
            delete root.notifRefs[old];
        }
        if ((!root.notifDnd || urg === 2) && !root.notifOpen) {
            // the screenshot has its own shutter sound
            if (root.isSystemNotif(n) && !(rec.app === "macbar" && rec.summary.indexOf("Screenshot") === 0)) root.playSound("glass", 0.7);
            notifToasts.insert(0, rec);
            while (notifToasts.count > 4) notifToasts.remove(notifToasts.count - 1);
        }
        if (!root.notifOpen) root.notifUnread++;
        notificationLink.createObject(root, {controller: root, notification: n, notificationId: id});
    }
    Component { id: notificationLink; NotificationLink {} }
    function updateNotification(id, role, value) {
        const toast = notifIndex(notifToasts, id);
        if (toast >= 0) notifToasts.setProperty(toast, role, value || "");
        const history = notifIndex(notifHist, id);
        if (history >= 0) notifHist.setProperty(history, role, value || "");
    }
    // ── lock screen: the unread notifications, privacy-safe (app name, app icon, time — never the text) ──
    // written to ~/.cache/macshell/lock-notifs.json, which MacLock watches
    onNotifUnreadChanged: lockNotifSave.restart()
    Connections { target: notifHist; function onCountChanged() { lockNotifSave.restart(); } }
    Timer { id: lockNotifSave; interval: 300; onTriggered: root.lockNotifWrite() }
    function appIconFor(app) {
        if (!app) return "";
        var e = null;
        try { e = DesktopEntries.heuristicLookup ? DesktopEntries.heuristicLookup(app) : null; } catch (err) { e = null; }
        var nm = (e && e.icon) ? e.icon : app.toLowerCase();
        return Quickshell.iconPath(nm, true) || "";
    }
    function lockNotifWrite() {
        var out = [], n = Math.min(notifUnread, notifHist.count, 20);
        for (var i = 0; i < n; i++) {
            var r = notifHist.get(i);
            out.push({ id: r.nid, app: r.app || "Notification", icon: appIconFor(r.app), time: r.time });
        }
        Quickshell.execDetached(["sh", "-c", "mkdir -p \"$HOME/.cache/macshell\" && printf '%s\\n' \"$1\" > \"$HOME/.cache/macshell/lock-notifs.json.tmp\" && mv -f \"$HOME/.cache/macshell/lock-notifs.json.tmp\" \"$HOME/.cache/macshell/lock-notifs.json\"",
            "sh", JSON.stringify(out)]);
    }

    property bool notifOpen: false
    function notifToastRemove(id) {
        var i = notifIndex(notifToasts, id);
        if (i >= 0) notifToasts.remove(i);
    }
    function notifDelete(id) {
        notifToastRemove(id);
        var i = notifIndex(notifHist, id);
        if (i >= 0) notifHist.remove(i);
        var n = root.notifRefs[id];
        if (n) { try { n.dismiss(); } catch (e) {} delete root.notifRefs[id]; }
    }
    // Clear All: every card in Notification Center turns to dust (staggered), then the list is emptied
    signal notifDustAll()
    property bool notifClearing: false
    property var notifMergeFrom: ({})        // nid → {x, y, w} of its popup (ui coordinates) at the moment the panel opened
    property bool notifFlying: false          // cards are flying from the popups into the panel
    onNotifMergeFromChanged: { if (Object.keys(notifMergeFrom).length > 0) { notifFlying = true; flyEnd.restart(); } }
    Timer { id: flyEnd; interval: 900; onTriggered: root.notifFlying = false }
    onNotifOpenChanged: if (!notifOpen) notifMergeFrom = ({})
    function notifClearAnimated() {
        if (notifHist.count === 0) return;
        notifClearing = true;
        notifDustAll();
        notifClearLater.interval = 950 + Math.min(notifHist.count, 12) * 55;
        notifClearLater.restart();
    }
    Timer { id: notifClearLater; onTriggered: { root.notifClear(); root.notifClearing = false; } }
    function notifClear() {
        notifToasts.clear();
        for (var i = 0; i < notifHist.count; i++) {
            var n = root.notifRefs[notifHist.get(i).nid];
            if (n) { try { n.dismiss(); } catch (e) {} }
        }
        notifHist.clear();
        root.notifRefs = ({});
        root.notifUnread = 0;
    }
    function notifActivate(id) {
        var n = root.notifRefs[id];
        if (n) {
            try {
                for (var i = 0; i < n.actions.length; i++)
                    if (n.actions[i].identifier === "default") { n.actions[i].invoke(); break; }
            } catch (e) {}
        }
        notifToastRemove(id);
    }

    // ═════════════ WALLPAPER PICKER (CTRL + ALT + W) ═════════════
    //   hl.bind("CTRL + ALT + W", hl.dsp.exec_cmd("qs -c macbar ipc call wallpapers toggle"))
    property string wallpaperDir: ""          // "" = ~/Pictures/Wallpapers
    property var wallpaperFavs: []            // favourite image paths, shown first
    property string wallpaperVideo: ""        // animated wallpaper (video) playing right now, "" = a still picture
    property string wpRestorePath: ""         // the picture the picker set last: put back at every start (awww does not keep it after a reboot)
    property var wpThumbs: ({})               // video path → cached thumbnail
    property var wpPreviews: ({})             // video path → small looping animated WebP (no video player in the shell)
    property string wallpaperCmd: ""          // "" = auto (awww / swww / hyprpaper); or your own command, {} = the image path
    property real wpBlur: 40                  // blur of the picker glass
    property bool wpOpen: false
    property string wpStatus: ""
    property var wpDirList: []                // images found in the folder
    property var wpFavOk: ({})                // favourites that still exist on disk
    property var wpFiles: []                  // favourites first, then the rest { path, name, fav }
    property string wpQuery: ""               // search filter
    readonly property var wpShown: {          // what the grid shows (wpFiles filtered by the search)
        var q = root.wpQuery.trim().toLowerCase(), f = root.wpFiles;
        if (q === "") return f;
        var out = [];
        for (var i = 0; i < f.length; i++) if (f[i].name.toLowerCase().indexOf(q) >= 0) out.push(f[i]);
        return out;
    }
    function wpResolveDir() {
        var d = (root.wallpaperDir || "").trim();
        if (d === "") d = "~/Pictures/Wallpapers";
        if (d.indexOf("~") === 0) d = Quickshell.env("HOME") + d.substring(1);
        while (d.length > 1 && d.charAt(d.length - 1) === "/") d = d.substring(0, d.length - 1);
        return d;
    }
    readonly property string wpDirEff: { root.wallpaperDir; return root.wpResolveDir(); }
    function wpName(path) {
        var n = path.substring(path.lastIndexOf("/") + 1);
        var k = n.lastIndexOf(".");
        return k > 0 ? n.substring(0, k) : n;
    }
    function wpRebuild() {
        var favs = root.wallpaperFavs || [], inDir = {}, seen = {}, out = [], i;
        for (i = 0; i < root.wpDirList.length; i++) inDir[root.wpDirList[i]] = true;
        for (i = 0; i < favs.length; i++) {
            if (!(inDir[favs[i]] || root.wpFavOk[favs[i]]) || seen[favs[i]]) continue;
            seen[favs[i]] = true;
            out.push({ path: favs[i], name: root.wpName(favs[i]), fav: true, video: root.wpIsVideo(favs[i]), thumb: root.wpThumbs[favs[i]] || "", preview: root.wpPreviews[favs[i]] || "" });
        }
        for (i = 0; i < root.wpDirList.length; i++) {
            var f = root.wpDirList[i];
            if (seen[f]) continue;
            out.push({ path: f, name: root.wpName(f), fav: false, video: root.wpIsVideo(f), thumb: root.wpThumbs[f] || "", preview: root.wpPreviews[f] || "" });
        }
        root.wpFiles = out;
    }
    function wpParse(text) {
        var lines = text.split("\n"), dir = [], ok = {}, th = {}, pv = {};
        for (var i = 0; i < lines.length; i++) {
            var l = lines[i];
            if (l.indexOf("A:") === 0) dir.push(l.substring(2));
            else if (l.indexOf("T:") === 0) { var k = l.indexOf("\t"); if (k > 2) th[l.substring(2, k)] = l.substring(k + 1); }
            else if (l.indexOf("P:") === 0) { var k2 = l.indexOf("\t"); if (k2 > 2) pv[l.substring(2, k2)] = l.substring(k2 + 1); }
            else if (l.indexOf("F:") === 0) ok[l.substring(2)] = true;
        }
        root.wpThumbs = th;
        root.wpPreviews = pv;
        root.wpDirList = dir;
        root.wpFavOk = ok;
        root.wpRebuild();

        // Return the file list immediately; build missing video thumbnails in a separate process.
        var videos = [];
        for (var j = 0; j < dir.length; j++) if (root.wpIsVideo(dir[j])) videos.push(dir[j]);
        if (videos.length && !wpThumbBuild.running) {
            var script = [
                'tc="$HOME/.cache/macshell/thumbs"; mkdir -p "$tc"',
                'for v do',
                '  t="$tc/$(printf "%s:%s" "$v" "$(stat -c %Y "$v" 2>/dev/null)" | md5sum | cut -c1-16).jpg"',
                '  if [ ! -s "$t" ]; then ffmpeg -loglevel error -y -ss 1 -i "$v" -frames:v 1 -vf "scale=360:-2" "$t" </dev/null >/dev/null 2>&1; fi',
                '  [ -s "$t" ] && printf "T:%s\\t%s\\n" "$v" "$t"',
                '  w="${t%.jpg}.webp"; if [ ! -s "$w" ] && [ -x "$HOME/.config/hypr-macshell/scripts/macshell-setwall.sh" ]; then setsid nice -n 15 "$HOME/.config/hypr-macshell/scripts/macshell-setwall.sh" --prepare "$v" >/dev/null 2>&1 </dev/null & fi',
                'done'
            ].join("\n");
            wpThumbBuild.command = ["sh", "-c", script, "sh"].concat(videos);
            wpThumbBuild.running = true;
        }
    }
    function wpMergeThumbs(text) {
        var th = Object.assign({}, root.wpThumbs || {}), lines = text.split("\n");
        for (var i = 0; i < lines.length; i++) {
            if (lines[i].indexOf("T:") !== 0) continue;
            var k = lines[i].indexOf("\t");
            if (k > 2) th[lines[i].substring(2, k)] = lines[i].substring(k + 1);
        }
        root.wpThumbs = th;
        root.wpRebuild();
    }
    function wpRefresh() {
        if (wpScan.running) return;
        var script = [
            'd="$1"; mk="$2"; shift 2',
            '[ "$mk" = "1" ] && [ ! -d "$d" ] && mkdir -p "$d" 2>/dev/null',
            'if [ -d "$d" ]; then find -L "$d" -maxdepth 3 -type f 2>/dev/null | grep -iE "[.](jpe?g|png|webp|bmp|gif|mp4|webm|mkv|mov|m4v)$" | sort -V | sed "s/^/A:/"; fi',
            'for f in "$@"; do [ -f "$f" ] && echo "F:$f"; done',
            'exit 0'
        ].join("\n");
        wpScan.command = ["sh", "-c", script, "sh", root.wpDirEff, (root.wallpaperDir || "").trim() === "" ? "1" : "0"].concat(root.wallpaperFavs || []);
        wpScan.running = true;
    }
    function wpSetDir(d) {
        root.wallpaperDir = (d || "").trim();
        root.wpStatus = "";
        root.wpRefresh();
    }
    function wpToggleFav(path) {
        var f = (root.wallpaperFavs || []).slice(), i = f.indexOf(path);
        if (i >= 0) f.splice(i, 1); else f.push(path);
        root.wallpaperFavs = f;
        root.wpRebuild();
    }
    function wpIsVideo(p) { return /[.](mp4|webm|mkv|mov|m4v)$/i.test(p || ""); }
    readonly property string setwallScript: Quickshell.env("HOME") + "/.config/hypr-macshell/scripts/macshell-setwall.sh"
    // ── light / dark wallpaper pairs (macOS "Automatic / Light / Dark / Dynamic") ──
    property string wallpaperAppearance: "auto"     // auto (follows Dark Mode) | light | dark | dynamic (time of day)
    property string wpPairLight: ""
    property string wpPairDark: ""
    readonly property bool wpHasPair: wpPairLight !== "" && wpPairDark !== ""
    readonly property string dynwallScript: Quickshell.env("HOME") + "/.config/hypr-macshell/scripts/macshell-dynwall.sh"
    // "<name>-Light.ext" ↔ "<name>-Dark.ext" in the same folder (from the folder scan)
    function wpPairOf(path) {
        var m = /^(.*[-_ ])(light|dark)(\.[a-z0-9]+)$/i.exec(path || "");
        if (!m) return null;
        var other = m[2].toLowerCase() === "light" ? "Dark" : "Light", list = root.wpDirList, cand = null;
        for (var i = 0; i < list.length; i++) {
            var mm = /^(.*[-_ ])(light|dark)(\.[a-z0-9]+)$/i.exec(list[i]);
            if (mm && mm[1] === m[1] && mm[2].toLowerCase() === other.toLowerCase()) { cand = list[i]; break; }
        }
        if (!cand) return null;
        return m[2].toLowerCase() === "light" ? { light: path, dark: cand } : { light: cand, dark: path };
    }
    function hhmmToMin(t) { var m = /T(\d+):(\d+)/.exec(t || ""); return m ? parseInt(m[1]) * 60 + parseInt(m[2]) : -1; }
    // Sets a picture as the real desktop wallpaper: awww first (its daemon is started if needed), then the other daemons.
    // $1 = image path. Also stops a running animated wallpaper (mpvpaper) so it does not stay on top of the picture.
    // Clear the watched state before stopping mpvpaper; otherwise the live-wallpaper supervisor respawns it.
    readonly property string stopVideoScript: [
        'state="$HOME/.config/macshell/wallpaper-video"',
        'rm -f "$state" "$HOME/.config/macshell/wallpaper-video-play" "$HOME/.config/macshell/wallpaper-video-glass"',
        'supfile="$HOME/.cache/macshell/wallsup.pid"',
        'if [ -f "$supfile" ]; then g=$(cat "$supfile" 2>/dev/null); case "$g" in ""|*[!0-9]*) ;; *) kill -TERM -- "-$g" 2>/dev/null ;; esac; rm -f "$supfile"; fi',
        'pkill -CONT -x mpvpaper >/dev/null 2>&1',
        'pkill -TERM -x mpvpaper >/dev/null 2>&1',
        'for i in 1 2 3 4 5; do pgrep -x mpvpaper >/dev/null || break; sleep 0.1; done',
        'pkill -KILL -x mpvpaper >/dev/null 2>&1'
    ].join("\n")
    readonly property string awwwScript: [
        'p="$1"',
        root.stopVideoScript,
        'if command -v awww >/dev/null 2>&1; then',
        '  if ! awww query >/dev/null 2>&1; then',
        '    if command -v awww-daemon >/dev/null 2>&1; then setsid awww-daemon >/dev/null 2>&1 & fi',
        '    for i in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15; do awww query >/dev/null 2>&1 && break; sleep 0.3; done',
        '  fi',
        '  if awww img "$p" --transition-type fade --transition-duration 0.7; then echo "applied with: awww"; exit 0; fi',
        'fi',
        'if command -v swww >/dev/null 2>&1 && swww query >/dev/null 2>&1 && swww img "$p" --transition-type fade --transition-duration 0.7; then echo "applied with: swww"; exit 0; fi',
        'if command -v noctalia >/dev/null 2>&1 && noctalia msg wallpaper-set "$p" >/dev/null 2>&1; then echo "applied with: noctalia"; exit 0; fi',
        'if pgrep -x hyprpaper >/dev/null 2>&1; then',
        '  if hyprctl hyprpaper wallpaper ",$p" >/dev/null 2>&1 || { hyprctl hyprpaper preload "$p" >/dev/null 2>&1; hyprctl hyprpaper wallpaper ",$p" >/dev/null 2>&1; }; then echo "applied with: hyprpaper"; exit 0; fi',
        'fi',
        'if pgrep -f noctalia-shell >/dev/null 2>&1 && qs -c noctalia-shell ipc call wallpaper set "$p" "" >/dev/null 2>&1; then echo "applied with: noctalia-shell (qs ipc)"; exit 0; fi',
        'if pgrep -x swaybg >/dev/null 2>&1; then pkill -x swaybg; setsid swaybg -i "$p" -m fill >/dev/null 2>&1 & echo "applied with: swaybg"; exit 0; fi',
        'echo "no wallpaper daemon accepted the image (tried awww, swww, noctalia, hyprpaper, noctalia-shell, swaybg)" >&2',
        'notify-send "Wallpaper" "Could not set it: install awww (and start awww-daemon), or set wallpaperCmd in settings.json." 2>/dev/null',
        'exit 1'
    ].join("\n")
    property string wpAppliedPair: ""
    function wpApplyAppearance() {
        // Ryogami owns automatic wallpaper transitions on hosted Ryoku.
        if (hub) return;
        if (!wpHasPair) return;
        var mode = wallpaperAppearance === "auto" ? (darkMode ? "dark" : "light") : wallpaperAppearance;
        var rise = 390, set_ = 1110;
        try {
            var wx = root.hub && root.hub.widgets ? root.hub.widgets.weather : null;
            if (wx && wx.daily && wx.daily.sunrise) { var a = hhmmToMin(wx.daily.sunrise[0]), b2 = hhmmToMin(wx.daily.sunset[0]); if (a > 0) rise = a; if (b2 > 0) set_ = b2; }
        } catch (e) {}
        if (mode === "dynamic") { var d = new Date(), n = d.getHours() * 60 + d.getMinutes(); mode = (n >= rise && n < set_) ? "light" : "dark"; }
        var p = mode === "dark" ? wpPairDark : wpPairLight;
        if (p === "") return;
        root.wallpaperVideo = "";
        root.wallpaperPath = p;
        try { if (root.hub && root.hub.dock) root.hub.dock.wallpaperPath = p; } catch (e) {}
        if (p === root.wpAppliedPair) return;                         // already on screen
        root.wpAppliedPair = p;
        wpApplyProc.command = ["sh", "-c", root.awwwScript, "sh", p];  // the real desktop wallpaper, through awww
        wpApplyProc.running = true;
    }
    onWallpaperAppearanceChanged: wpApplyAppearance()
    onDarkModeChanged: if (wallpaperAppearance === "auto") wpApplyAppearance()
    Timer { interval: 60000; repeat: true; running: root.barActive && (root.wpHasPair && root.wallpaperAppearance === "dynamic" && !root.gaming); onTriggered: root.wpApplyAppearance() }
    // at start: scan the folder, then pick up a pair for the wallpaper already in use
    Timer { interval: 1500; running: root.barActive; onTriggered: root.wpRefresh() }
    onWpDirListChanged: {
        if (wpHasPair) return;
        var p = wpPairOf(wallpaperPath);
        if (p) { wpPairLight = p.light; wpPairDark = p.dark; wpApplyAppearance(); }
    }
    Timer { interval: 2500; running: root.barActive; onTriggered: root.wpApplyAppearance() }

    function wpApply(path) {
        if (hub) {
            // Ryoku is the wallpaper owner; its daemon also updates Session.wallpaper.
            // Do not mutate the obsolete MacShell override or launch awww/mpvpaper.
            if (wpApplyProc.running) return;
            wpPairLight = ""; wpPairDark = ""; wpAppliedPair = "";
            wpApplyProc.command = ["ryogami", "wallpaper", "set", path];
            wpApplyProc.running = true;
            return;
        }
        var pair = wpPairOf(path);
        if (pair) { wpPairLight = pair.light; wpPairDark = pair.dark; root.wpAppliedPair = ""; wpApplyAppearance(); return; }
        wpPairLight = ""; wpPairDark = ""; root.wpAppliedPair = "";
        // animated wallpapers go through macshell-setwall.sh (mpvpaper for videos); pictures are always set with awww below
        if (root.wpIsVideo(path)) {
            root.wallpaperVideo = path;
            setwallProc.command = [root.setwallScript, path];
            setwallProc.running = true;
            return;
        }
        root.wallpaperVideo = "";
        root.wpRestorePath = path;
        root.wallpaperPath = path;                                            // the glass refracts the new image straight away
        try { if (root.hub && root.hub.dock) root.hub.dock.wallpaperPath = path; } catch (e) {}
        var cmd = (root.wallpaperCmd || "").trim();
        var script = cmd !== "" ? root.stopVideoScript + "\n" + cmd.split("{}").join('"$1"') : root.awwwScript;
        wpApplyProc.command = ["sh", "-c", script, "sh", path];
        wpApplyProc.running = true;
    }
    // Wallpaper that survives a reboot: awww / mpvpaper start empty at login, so the shell puts the last choice back.
    // A picture is skipped when awww already shows it; light/dark pairs are handled by wpApplyAppearance.
    function wpRestore() {
        // Ryogami restores the desktop at login. Never replay an old MacShell path.
        if (hub) return;
        if (wpHasPair) return;
        if (wallpaperVideo !== "") {
            setwallProc.command = ["sh", "-c", '[ -x "$1" ] && exec "$1" "$2"', "sh", setwallScript, wallpaperVideo];
            setwallProc.running = true;
            return;
        }
        var p = wpRestorePath;
        if (p === "") return;
        var cmd = (wallpaperCmd || "").trim();
        var script = cmd !== "" ? '[ -f "$1" ] || exit 0\n' + root.stopVideoScript + "\n" + cmd.split("{}").join('"$1"')
                                : '[ -f "$1" ] || exit 0\nif command -v awww >/dev/null 2>&1 && awww query 2>/dev/null | grep -qF -- "$1"; then exit 0; fi\n' + root.awwwScript;
        wpApplyProc.command = ["sh", "-c", script, "sh", p];
        wpApplyProc.running = true;
    }
    Timer { interval: 3500; running: root.barActive; onTriggered: root.wpRestore() }
    Process {
        id: setwallProc
        stdout: StdioCollector {
            onStreamFinished: {
                var l = text.trim().split("\n"), still = (l[l.length - 1] || "").trim();
                if (still === "") return;
                root.wallpaperPath = still;
                try { if (root.hub && root.hub.dock) root.hub.dock.wallpaperPath = still; } catch (e) {}
            }
        }
        stderr: StdioCollector { onStreamFinished: if (text.trim() !== "") console.log("[wallpaper] error:", text.trim()) }
    }
    Process {
        id: wpApplyProc
        onExited: { root.wallpaperSampleForce = true; wallpaperColorTimer.restart(); }
        stdout: StdioCollector { onStreamFinished: if (text.trim() !== "") console.log("[wallpaper]", text.trim()) }
        stderr: StdioCollector { onStreamFinished: if (text.trim() !== "") console.log("[wallpaper] error:", text.trim()) }
    }
    function wpToggle() {
        if (hub) {
            // Ryogami owns the picker as well as wallpaper application.
            // Keep the legacy UI out of hosted Gokko entirely.
            root.wpOpen = false;
            Quickshell.execDetached(["ryogami", "wallpaper", "ui"]);
            return;
        }
        root.wpOpen = !root.wpOpen;
        if (root.wpOpen) root.wpRefresh();
    }
    function wpPickFolder() {
        var script = [
            'd="$1"; [ -d "$d" ] || d="$HOME"',
            'if command -v zenity >/dev/null 2>&1; then zenity --file-selection --directory --filename="$d/" --title="Wallpaper folder" 2>/dev/null',
            'elif command -v kdialog >/dev/null 2>&1; then kdialog --getexistingdirectory "$d" 2>/dev/null',
            'elif command -v yad >/dev/null 2>&1; then yad --file --directory --filename="$d/" 2>/dev/null',
            'else echo "!nopicker"; fi',
            'exit 0'
        ].join("\n");
        wpPick.command = ["sh", "-c", script, "sh", root.wpDirEff];
        root.wpOpen = false;                       // the overlay would sit on top of the dialog, so hide it meanwhile
        wpPick.running = true;
    }
    Process { id: wpScan; stdout: StdioCollector { onStreamFinished: root.wpParse(text) } }
    Process { id: wpThumbBuild; stdout: StdioCollector { onStreamFinished: root.wpMergeThumbs(text) } }
    Process {
        id: wpPick
        stdout: StdioCollector {
            onStreamFinished: {
                var r = text.trim();
                if (r === "!nopicker") root.wpStatus = "No folder dialog found (install zenity or kdialog) - type the path instead.";
                else if (r !== "") root.wpSetDir(r);
                root.wpOpen = true;
                root.wpRefresh();
            }
        }
    }
    onWallpaperFavsChanged: if (wpOpen) wpRebuild()
    IpcHandler {
        target: root.launcherOnly ? "gokko-spotlight-wallpapers-internal" : "macshell-wallpapers"
        function toggle(): void { root.wpToggle(); }
        // qs -c MacShell ipc call wallpapers appearance auto|light|dark|dynamic
        function set(path: string): void { root.wpApply(path); }
        function appearance(mode: string): void { if (["auto", "light", "dark", "dynamic"].indexOf(mode) >= 0) root.wallpaperAppearance = mode; }
        function open(): void { if (!root.wpOpen) root.wpToggle(); }
        function close(): void { root.wpOpen = false; }
    }

    // ═════════════ WORKSPACES (centre of the bar) ═════════════
    function hlWorkspace(sel) {
        macWm.dispatch('hl.dsp.focus({ workspace = "' + sel + '" })')
    }
    // The counter shows the workspaces Hyprland really has (0.55+ creates and destroys them on demand), nothing more.
    // Set wsMin above 0 only if you want workspaces 1..wsMin to be shown even when they do not exist.
    property int wsMin: 0
    Connections {
        target: macWm
        function onRawEvent(event) {
            var n = event.name;
            if (n === "createworkspacev2" || n === "destroyworkspacev2" || n === "workspacev2" || n === "moveworkspacev2" || n === "renameworkspace")
                macWm.refreshWorkspaces();
        }
    }
    readonly property var wsIds: {
        var ids = [], vals = macWm.workspaces.values;
        for (var i = 1; i <= root.wsMin; i++) ids.push(i);
        for (var j = 0; j < vals.length; j++) {
            var id = vals[j].id;
            if (id > 0 && ids.indexOf(id) < 0) ids.push(id);
        }
        var fw = macWm.focusedWorkspace;
        if (fw && fw.id > 0 && ids.indexOf(fw.id) < 0) ids.push(fw.id);
        if (ids.length === 0) ids.push(1);                    // never an empty counter
        ids.sort(function (a, b) { return a - b; });
        return ids;
    }
    function wsOccupied(id) {
        var vals = macWm.workspaces.values;
        for (var i = 0; i < vals.length; i++) if (vals[i].id === id) return (vals[i].toplevels ? vals[i].toplevels.values.length : 0) > 0;
        return false;
    }

    // ═════════════ WINDOW SWITCHER (ALT + TAB) ═════════════
    // Hyprland binds (put these in hyprland.conf, and remove any existing ALT+TAB bind):
    //   bind   = ALT, TAB, exec, qs -c macshell ipc call switcher next
    //   bind   = ALT SHIFT, TAB, exec, qs -c macshell ipc call switcher prev
    //   bindrt = ALT, Alt_L, exec, qs -c macshell ipc call switcher commit     # optional safety net: switch on ALT release
    // (use the same `qs ...` prefix you use for the Spotlight bind). Hold ALT, tap TAB to cycle, release ALT to switch.
    // Layer namespace: "macswitch" (only needed for a blur layerrule if you are NOT using the Liquid Glass style).
    property real switcherBlur: 15           // blur of the switcher glass (smooth Gaussian; less than Spotlight / notifications)
    property string switcherStyle: "glass"   // glass (Liquid Glass) | frosted | opaque — Settings → Desktop & Dock
    property bool swOpen: false
    property var swApps: []                  // open apps, most recently used first: { appId, name, icon, win, count }
    property int swIndex: 0
    property var swMru: []                   // recently focused toplevels, newest first
    function swTrack() {
        var t = root.activeTl;
        if (!t) return;
        var a = [t];
        for (var i = 0; i < root.swMru.length && a.length < 60; i++) if (root.swMru[i] !== t) a.push(root.swMru[i]);
        root.swMru = a;
    }
    function swIcon(a) {
        if (a.icon) return root.iconSrc(a.icon);
        var p = Quickshell.iconPath(a.appId, true);
        if (p === "") p = Quickshell.iconPath(a.appId.toLowerCase(), true);
        return p !== "" ? p : root.iconSrc("");
    }
    function swBuild() {
        var vals = ToplevelManager.toplevels.values, all = [];
        for (var i = 0; i < vals.length; i++) all.push(vals[i]);
        var order = [];
        if (root.activeTl && all.indexOf(root.activeTl) >= 0) order.push(root.activeTl);       // the app you are in comes first
        for (var m = 0; m < root.swMru.length; m++) if (all.indexOf(root.swMru[m]) >= 0 && order.indexOf(root.swMru[m]) < 0) order.push(root.swMru[m]);
        for (var j = 0; j < all.length; j++) if (order.indexOf(all[j]) < 0) order.push(all[j]);
        var seen = {}, apps = [];
        for (var k = 0; k < order.length; k++) {
            var t = order[k], id = t.appId || "";
            if (id === "") continue;
            // MacShell's own windows (all "org.quickshell") are separate apps: Clock, System Settings
            if (id === "org.quickshell") id = t.title === "Clock" ? "macshell-clock"
                                             : (t.title === "App Store" ? "macshell-appstore"
                                             : (t.title === "macshell Settings" ? "systemsettings" : id));
            if (seen[id] !== undefined) { apps[seen[id]].count++; continue; }
            var e = root.lookup(id);
            seen[id] = apps.length;
            apps.push({ appId: id, cls: t.appId, name: id === "systemsettings" ? "System Settings" : (id === "org.quickshell" ? "MacShell" : (e ? e.name : id)),
                        icon: id === "systemsettings" ? "preferences-system" : (id === "org.quickshell" ? root.logoPath : (e ? e.icon : "")), win: t, count: 1 });
        }
        return apps;
    }
    function swNext(dir) {
        if (!root.swOpen) {
            var apps = root.swBuild();
            if (apps.length === 0) return;
            root.swApps = apps;
            root.swIndex = 0;                // 0 = the app you are in, so the first TAB lands on the previous one
            root.swOpen = true;
        }
        var n = root.swApps.length;
        root.swIndex = (root.swIndex + (dir >= 0 ? 1 : n - 1)) % n;
    }
    // The switcher layer holds EXCLUSIVE keyboard focus while open, and Hyprland can refuse to focus / switch
    // workspace while an exclusive layer is up. So: close the layer first, then dispatch a moment later.
    property var swPending: null
    Timer {
        id: swFocusTimer
        interval: 60
        onTriggered: {
            var t = root.swPending;
            root.swPending = null;
            if (!t) return;
            // Hyprland 0.55+ is Lua: `hyprctl dispatch` takes a Lua expression, the old "focuswindow ..." strings fail.
            var lua = "";
            if (t.ws > 0) lua += "hl.dispatch(hl.dsp.focus({ workspace = \"" + t.ws + "\" })); ";
            lua += "hl.dispatch(hl.dsp.focus({ window = \"" + (t.addr !== "" ? "address:" + t.addr : "class:^(" + t.cls + ")$") + "\" })); ";
            lua += "hl.dispatch(hl.dsp.window.bring_to_top())";
            if (macWm.provider !== "hyprland") {
                if (t.addr !== "") macWm.dispatch("hl.dispatch(hl.dsp.focus({ window = \"address:" + t.addr + "\" }))");
                else if (t.ws > 0) macWm.dispatch("hl.dispatch(hl.dsp.focus({ workspace = \"" + t.ws + "\" }))");
                return;
            }
            console.log("[switcher] hyprctl eval '" + lua + "'");
            Quickshell.execDetached(["hyprctl", "eval", lua]);
        }
    }
    function swCommit() {
        if (!root.swOpen) return;
        var a = root.swApps[root.swIndex];
        root.swOpen = false;
        if (!a || !a.win) return;
        try { macWm.refreshToplevels(); } catch (e) {}
        var ts = macWm.toplevels.values, hit = null, i;
        for (i = 0; i < ts.length; i++) if (ts[i].wayland === a.win) { hit = ts[i]; break; }
        if (!hit) {                                   // handle did not match: fall back to class (+ title)
            var cls = (a.cls || a.appId || "").toLowerCase(), ttl = a.win.title || "", loose = null;
            for (i = 0; i < ts.length; i++) {
                var o = ts[i].lastIpcObject || {};
                if (("" + (o["class"] || "")).toLowerCase() !== cls) continue;
                if (("" + (o.title || "")) === ttl) { hit = ts[i]; break; }
                if (!loose) loose = ts[i];
            }
            if (!hit) hit = loose;
        }
        var addr = "", ws = 0;
        if (hit) {
            addr = "" + hit.address;
            if (addr.indexOf("0x") !== 0) addr = "0x" + addr;
            var w = hit.workspace;
            if (w && w.id > 0) ws = w.id;
            else if (hit.lastIpcObject && hit.lastIpcObject.workspace && hit.lastIpcObject.workspace.id > 0) ws = hit.lastIpcObject.workspace.id;
        }
        console.log("[switcher] app=" + a.appId + " matched=" + (hit ? "yes" : "no") + " addr=" + addr + " ws=" + ws);
        if (!hit && !a.appId) { try { a.win.activate(); } catch (e2) {} return; }
        root.swPending = { addr: addr, ws: ws, cls: (a.cls || a.appId || "").replace(/[\\"']/g, "") };
        swFocusTimer.restart();
    }
    function swCancel() { root.swOpen = false; }
    IpcHandler {
        target: root.launcherOnly ? "gokko-spotlight-switcher-internal" : "macshell-switcher"
        function next(): void { root.swNext(1); }
        function prev(): void { root.swNext(-1); }
        function commit(): void { root.swCommit(); }
        function cancel(): void { root.swCancel(); }
    }


}

import gokko
import QtQuick
import QtQuick.Effects
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import shell.services as Ryoku
import "../lib/I18n.js" as I18n
import "../lib/Fonts.js" as Fonts
import gokko as MacParts

Scope {
    // ──────────────────────────────────
    // ═════════════════════════════════════════════════════════════════
    //  SETTINGS UI  —  macOS "System Settings" look
    //  (inline components; they receive the palette through `t`)
    // ═════════════════════════════════════════════════════════════════
    // Rounded, inset group box (the white/grey "card" in System Settings)
    // One row inside a card: title (+ subtitle) on the left, control on the right
    // Section header / footnote text
    // macOS toggle switch: capsule knob, draggable, fluid slide, the knob turns into Liquid Glass while held (see GlassSwitch.qml)
    // slider: identical to the Control Center sliders (thin bar, knob on hover, Liquid Glass knob while held; see GlassSlider.qml)
    // macOS segmented control: capsule track, dividers between the options, and a marker that turns into Liquid Glass while it
    // slides to the chosen option (see GlassSegmented.qml)
    // macOS push button
    // Light / Dark appearance thumbnail
    // Colored rounded-square sidebar icon with a tiny drawn glyph
    // ─────────────────────────── THE WINDOW ───────────────────────────
    // monitor geometry for the window compositor
    // ───────────── UI ─────────────

    id: root

    readonly property var refMacWm: macWm
    readonly property var refDockModel: dockModel
    // shared helpers from shell.qml (window geometry poller, wallpaper lookup)
    property var hub: null
    readonly property bool dockActive: !!(hub && hub.dockActive)
    property var preferences: null
    property bool dockEnabled: true // false = no Dock at all (settings window stays available)
    property bool settingsEnabled: true // false = keep the System Settings window closed
    property var bar: hub ? hub.bar : null
    property string userName: Quickshell.env("USER") || ""
    // ═════ Displays: main display + resolution / refresh, with a macOS-style "keep or revert" safety net ═════
    property var displays: ({
        "primary": "",
        "modes": {
        }
    })
    // saved in ~/.config/macshell/displays.json
    property var monList: []
    // hyprctl monitors (live)
    property string pendingOut: ""
    // a mode change waiting for "Keep"
    property string pendingPrev: ""
    property int revertLeft: 0
    readonly property bool modeControlSupported: macWm.provider === "hyprland"
    property string pendingMode: ""
    property string monitorPrimary: ""
    readonly property bool captureCut: hub ? hub.captureCut : false
    readonly property bool glassHold: hub ? hub.glassHold : false // windows opening / closing: the glass's live captures pause, source stays attached
    readonly property bool previewHold: hub ? hub.previewHold : false
    readonly property bool captureHold: hub ? hub.captureHold : false // windows opening / closing: the dock PREVIEW capture stops (source released 0.5 s later); the glass is not affected
    // ───────────── CONFIG ───────────── Lachowski
    property string monitor: ""
    // "" = every monitor, or e.g. "DP-1"
    property int iconSize: 52
    property real magnification: 1.7 // peak icon scale
    property int spacing: 6
    property int hPad: 10
    property int topPad: 8
    property int bottomPad: 9 // room under icons (running dots live here)
    property int cornerRadius: 18
    property int margin: 6
    property bool darkMode: true
    // the dock keeps one fixed look (dark): switching the system between Light and Dark does not change its colours
    readonly property bool dockDark: true
    property string appearanceMode: "dark" // light | dark | auto (kept in step with the Menu Bar, see setAppearance)
    property string dockStyle: hub ? "liquid" : "blur" // embedded Ryoku defaults to glass; standalone keeps upstream default
    // Liquid Glass tuning (settings.json): rim = edge highlight, grain = noise, liquid = refraction depth
    property real glassRim: 0.45
    property real glassGrain: 0.03
    property real glassLiquid: 1
    // The Dock's own real-time switch (Dock Preferences -> Appearance). It used to follow the Menu Bar's "Real-time glass" toggle, which is OFF by
    // default, so the Dock glass was a 15 fps, pause-while-windows-open snapshot unless that was found and switched on.
    property bool glassLive: false
    readonly property bool glassRT: glassLive
    property real glassBlur: 5 // Liquid Glass backdrop blur radius, px (settings slider)
    property bool glassDebug: false // settings.json only: draw the raw Liquid Glass backdrop texture
    property string wallpaperPath: "" // optional override for the wallpaper the Liquid Glass refracts
    property real glassOpacity: 0.42 // 0 = fully clear; below the layerrule's ignore_alpha (0.2) the blur turns off
    // "smart"  = hide while a non-floating window is open on that monitor's workspace
    // "always" = always auto-hide, "never" = always visible and reserves space
    property string hideMode: "smart"
    property bool showTrash: true
    property string fontFamily: "Open Runde" // bundled in assets/fonts (shell.qml loads it); falls back to the system font if missing
    readonly property string boldFontFamily: hub && hub.boldFontFamily ? hub.boldFontFamily : "Open Runde Semibold"
    property bool magnificationEnabled: true
    property bool showLabels: true // hover tooltips
    property bool showIndicators: true // dots under running apps
    property bool bounceOnLaunch: true
    property bool showThumbs: true // open windows get a live preview cell next to the Trash
    property bool windowCapture: false // live window capture for those previews (off: the cells show the app icon, nothing is captured). Liquid Glass is not affected
    property int hideDelay: 450 // ms before the dock hides after the pointer leaves
    readonly property var accentChoices: [{
        "name": "Blue",
        "c": "#0a84ff"
    }, {
        "name": "Purple",
        "c": "#bf5af2"
    }, {
        "name": "Pink",
        "c": "#ff375f"
    }, {
        "name": "Red",
        "c": "#ff453a"
    }, {
        "name": "Orange",
        "c": "#ff9f0a"
    }, {
        "name": "Yellow",
        "c": "#ffd60a"
    }, {
        "name": "Green",
        "c": "#30d158"
    }, {
        "name": "Graphite",
        "c": "#8e8e93"
    }]
    property color accent: "#0A84FF" // menu highlight (macOS blue)
    // Dock icon tint: every icon is re-coloured with one colour (works with any icon pack)
    property bool iconTint: false
    property string iconTintColor: "#0a84ff"
    property real iconTintStrength: 1
    readonly property var tintChoices: [{
        "name": "Blue",
        "c": "#0a84ff"
    }, {
        "name": "Purple",
        "c": "#bf5af2"
    }, {
        "name": "Pink",
        "c": "#ff375f"
    }, {
        "name": "Red",
        "c": "#ff453a"
    }, {
        "name": "Orange",
        "c": "#ff9f0a"
    }, {
        "name": "Yellow",
        "c": "#ffd60a"
    }, {
        "name": "Green",
        "c": "#30d158"
    }, {
        "name": "Teal",
        "c": "#40c8e0"
    }, {
        "name": "Graphite",
        "c": "#8e8e93"
    }, {
        "name": "White",
        "c": "#ffffff"
    }, {
        "name": "Black",
        "c": "#1c1c1e"
    }]
    readonly property var defaultPinned: ["org.gnome.Nautilus", "org.kde.dolphin", "thunar", "firefox", "zen", "chromium", "google-chrome", "kitty", "com.mitchellh.ghostty", "Alacritty", "foot", "code", "discord", "spotify", "steam", "obsidian"] // used until you change pins from the dock; unknown ids are skipped
    property var pinned: defaultPinned
    readonly property real effMag: magnificationEnabled ? magnification : 1
    readonly property int bgHeight: iconSize + topPad + bottomPad
    readonly property int sepWidth: 9
    readonly property real magRadius: (iconSize + spacing) * 2.6
    readonly property int menuRoom: 300
    readonly property int windowHeight: Math.ceil(margin + bgHeight + iconSize * (effMag - 1) + 72 + menuRoom)
    readonly property string configDir: Quickshell.env("HOME") + "/.config/macdock"
    property var items: []
    property int appCount: 0
    property int sepCount: 0
    readonly property real totalW0: Math.max(0, appCount * (iconSize + spacing) + sepCount * (sepWidth + spacing) - spacing)
    property var launching: ({
    })
    property var knownKeys: ({
    })
    // the Dock's cells live in a keyed ListModel updated in place: a cell is only created when its item appears and
    // only destroyed after it has animated out — every other cell (and its live window preview) keeps running
    property var itemMap: ({
    })
    property var leaving: ({
    }) // key → time it started leaving
    readonly property int leaveMs: 340
    property string lastSig: ""
    // ── settings persistence (~/.config/macdock/settings.json) ──
    readonly property string settingsSig: [dockEnabled, settingsEnabled, iconSize, magnification, magnificationEnabled, spacing, margin, cornerRadius, darkMode, appearanceMode, glassOpacity, glassBlur, glassLiquid, dockStyle, wallpaperPath, String(accent), fontFamily, hideMode, hideDelay, monitor, showTrash, showLabels, showIndicators, bounceOnLaunch, showThumbs, windowCapture, glassLive, iconTint, iconTintColor, iconTintStrength].join("|")
    property bool settingsReady: false
    property bool captureSafetyApplied: false
    // MacShell's own windows (About This Linux, Settings, Finder, Photos ...) all have the app id "org.quickshell":
    // they show the MacShell logo and name instead of a generic icon
    readonly property string logoPath: decodeURIComponent(String(Qt.resolvedUrl("../assets/macshell-logo.png")).replace(/^file:\/\//, ""))
    // stable ids so a window's preview cell isn't rebuilt on every refresh
    property var winIdList: []
    property int winIdNext: 1
    // ── Trash state: the standard XDG trash (~/.local/share/Trash/files) is what Dolphin's trash:/ shows ──
    // inotifywait (inotify-tools) reports changes at once; without it the folder is checked every 3 s.
    property bool trashFull: false
    property bool trashReady: false // first check done (it also creates the folder, which inotifywait needs)
    property bool trashPoll: false // no inotifywait: poll instead
    readonly property string trashDir: {
        var x = Quickshell.env("XDG_DATA_HOME");
        return ((x && x !== "") ? x : Quickshell.env("HOME") + "/.local/share") + "/Trash/files";
    }
    // bumped (debounced) whenever windows open, close or change focus; thumbnails re-pick their window from it
    property int windowTick: 0
    // ═════════════ LIQUID GLASS BACKEND ═════════════
    // glassState: "idle" → "building" (qsb running) → "ready" | "failed". "failed" falls back to Normal Blur.
    property string glassState: "idle"
    // Allow wallpaper-refraction glass on Niri, not just the blur fallback.
    // Live per-window Dock refraction still requires a separate Niri capture test.
    readonly property bool liquidActive: dockStyle === "liquid" && glassState === "ready" && !(bar && bar.gaming)
    // Settings' own glass (back / forward pill, knobs of switches and sliders): available whenever the shader is built,
    // whatever the Dock style is
    readonly property bool settingsGlass: glassState === "ready" && !(bar && bar.gaming)
    readonly property string glassShaderSrc: decodeURIComponent(Qt.resolvedUrl("../shaders/liquidglass.frag").toString().replace("file://", ""))
    readonly property string glassShaderOut: configDir + "/liquidglass.frag.qsb"
    readonly property url glassShaderUrl: "file://" + glassShaderOut
    // The Dock has its own glass shader (dockglass.frag: Tahoe-style edge light, outer hairline, shadow, adaptive tint), built the
    // same way. It is independent of liquidglass.frag: if it fails to build or to load, the Dock keeps using the shared shader, so
    // the Control Center, menu bar and widgets are never affected.
    property string dockGlassState: "idle"
    // idle → building → ready | failed
    readonly property bool dockGlassNew: dockGlassState === "ready"
    readonly property string dockGlassSrc: decodeURIComponent(Qt.resolvedUrl("../shaders/dockglass.frag").toString().replace("file://", ""))
    readonly property string dockGlassOut: configDir + "/dockglass.frag.qsb"
    readonly property url dockGlassUrl: dockGlassNew ? "file://" + dockGlassOut : glassShaderUrl
    // wallpaper the glass refracts. Sources, in order: wallpaperPath override, Noctalia's settings.toml
    // ([wallpaper.monitors.<name>] → [wallpaper.last] → [wallpaper.default]), then awww/swww/hyprpaper.
    readonly property var wallpaperMap: hub ? hub.wallpaperMap : ({
    })
    // live window geometry for the backdrop compositor (polled only while Liquid Glass is on)
    readonly property var glassClients: hub ? hub.glassClients : []
    // ── smart hide: which monitors have a non-floating window on their active workspace ──
    property var busyMonitors: ({
    })
    property var monData: []
    property bool refreshPending: false

    function saveDisplays() {
        dispFile.setText(JSON.stringify(root.displays, null, 2));
    }

    function refreshMons() {
        if (!macWm.ready)
            return ;

        if (!modeControlSupported) {
            monList = macWm.monitorRows.map((m) => {
                return ({
                    "name": m.name,
                    "description": m.name,
                    "x": m.x,
                    "y": m.y,
                    "width": m.width,
                    "height": m.height,
                    "scale": m.scale,
                    "refreshRate": 0,
                    "availableModes": []
                });
            });
            return ;
        }
        if (!monListProc.running)
            monListProc.running = true;

    }

    function modeOf(m) {
        return m.width + "x" + m.height + "@" + Number(m.refreshRate).toFixed(2);
    }

    function applyMode(out, mode) {
        if (!modeControlSupported)
            return ;

        var m = null;
        for (var i = 0; i < monList.length; i++) if (monList[i].name === out) {
            m = monList[i];
        }
        var pos = m ? (m.x + "x" + m.y) : "auto", sc = m ? m.scale : 1;
        Quickshell.execDetached(["hyprctl", "eval", "hl.monitor({ output = \"" + out + "\", mode = \"" + mode + "\", position = \"" + pos + "\", scale = " + sc + " })"]);
        monRefreshSoon.restart();
    }

    function tryMode(out, mode) {
        if (!modeControlSupported)
            return ;

        var m = null;
        for (var i = 0; i < monList.length; i++) if (monList[i].name === out) {
            m = monList[i];
        }
        if (!m)
            return ;

        if (pendingOut === "")
            pendingPrev = modeOf(m);

        pendingOut = out;
        applyMode(out, mode);
        pendingMode = mode;
        revertLeft = 15;
        revertTimer.restart();
    }

    function keepMode() {
        revertTimer.stop();
        var d = displays, mm = {
        };
        for (var k in d.modes) mm[k] = d.modes[k]
        mm[pendingOut] = pendingMode;
        displays = {
            "primary": d.primary || "",
            "modes": mm
        };
        saveDisplays();
        pendingOut = "";
        pendingMode = "";
    }

    function revertMode() {
        revertTimer.stop();
        if (pendingOut !== "" && pendingPrev !== "")
            applyMode(pendingOut, pendingPrev);

        pendingOut = "";
        pendingMode = "";
    }

    function applySavedModes() {
        var mm = displays.modes || {
        };
        for (var k in mm) Quickshell.execDetached(["hyprctl", "eval", "hl.monitor({ output = \"" + k + "\", mode = \"" + mm[k] + "\", position = \"auto\", scale = 1 })"])
        if (displays.primary)
            root.monitorPrimary = displays.primary;

        refreshMons();
    }

    function setPrimary(name) {
        var d = displays;
        displays = {
            "primary": name,
            "modes": d.modes || {
            }
        };
        saveDisplays();
        monitorPrimary = name;
        root.monitor = name; // the Dock lives on the main display
    }

    // appearance values shared by Dock and Menu Bar
    function setLook(k, v) {
        root[k] = v;
        const values = {
        };
        values[k] = v;
        Preferences.update(values);
        if (bar)
            bar[k] = v;

    }

    // Appearance: the Menu Bar resolves "auto" (light by day, dark by night) and keeps both windows in step
    function setAppearance(mode) {
        if (["light", "dark", "auto"].indexOf(mode) < 0)
            return ;

        appearanceMode = mode;
        if (mode === "auto") {
            var h = new Date().getHours();
            darkMode = bar && bar.autoIsDark ? bar.autoIsDark() : (h < 7 || h >= 19);
        } else {
            darkMode = mode === "dark";
        }
        Preferences.update({
            "appearanceMode": appearanceMode,
            "darkMode": darkMode
        });
        // Update this window first so its palette reacts immediately, then keep the Menu Bar in sync.
        if (bar && bar.setAppearance) {
            bar.setAppearance(mode);
            appearanceMode = mode;
            darkMode = bar.darkMode;
        }
    }

    // Open Runde: bold text uses its Semibold face; another selected font keeps its own family (and real bold weight)
    function fontForWeight(weight, regularFamily) {
        return (Number(weight) >= Font.DemiBold && regularFamily === "Open Runde") ? boldFontFamily : regularFamily;
    }

    function syncModel(list) {
        var m = dockModel;
        for (var i = 0; i < list.length; i++) {
            var k = list[i].key;
            if (i < m.count && m.get(i).key === k)
                continue;

            var j = -1;
            for (var x = i + 1; x < m.count; x++) if (m.get(x).key === k) {
                j = x;
                break;
            }
            if (j >= 0)
                m.move(j, i, 1);
            else
                m.insert(i, {
                "key": k
            });
        }
        while (m.count > list.length)m.remove(m.count - 1)
    }

    // ───────────── LOGIC ─────────────
    function openPrefs(pane) {
        if (!preferences)
            preferences = settingsComponent.createObject(root, {
            "controller": root
        });

        const prefsWindow = preferences;
        if (!settingsEnabled)
            return ;

        if (pane === "wallpaper" && hub) {
            Quickshell.execDetached(["ryogami", "wallpaper", "ui"]);
            return ;
        }
        if (["lockscreen", "keyboard", "mouse", "trackpad"].indexOf(pane) >= 0)
            pane = "general";

        if (bar) {
            darkMode = bar.darkMode;
            appearanceMode = bar.appearanceMode;
        }
        if (pane !== undefined && pane !== "") {
            for (var i = 0; i < prefsWindow.panes.length; i++) if (prefsWindow.panes[i].id === pane) {
                prefsWindow.go(i);
                break;
            }
        }
        prefsWindow.visible = true;
        prefsWindow.requestActivate();
    }

    function togglePrefs(pane) {
        if (preferences && preferences.visible)
            preferences.visible = false;
        else
            openPrefs(pane);
    }

    function resetPins() {
        pinned = defaultPinned;
        store.setText(JSON.stringify(defaultPinned.slice(), null, 2));
        rebuild();
    }

    function resetSettings() {
        dockEnabled = true;
        settingsEnabled = true;
        if (bar) {
            bar.resetSettings();
            bar.uiSounds = true;
            bar.gamingMode = false;
            bar.gamingAuto = true;
            bar.lockArtBackground = true;
            bar.applyLockClockPreset("glass");
            bar.wallpaperAppearance = "auto";
            bar.notifDnd = false;
            bar.setNightLight(false);
            bar.keepAwake = false;
            bar.kbRepeatRate = 35;
            bar.kbRepeatDelay = 250;
            bar.mouseSens = 0;
            bar.mouseNatural = false;
            bar.tpNatural = true;
            bar.tpTap = true;
            bar.tpDwt = true;
            bar.tpScroll = 0.7;
        }
        if (hub && hub.widgets) {
            hub.widgets.tempUnit = "C";
            hub.widgets.locMode = "auto";
            hub.widgets.cityName = "";
            hub.widgets.widgetScale = 1;
        }
        Quickshell.execDetached(["sh", "-c", "rm -f \"$HOME/.config/maclock/settings.json\""]);
        iconSize = 52;
        magnification = 1.7;
        magnificationEnabled = true;
        spacing = 6;
        margin = 6;
        cornerRadius = 18;
        darkMode = true;
        appearanceMode = "dark";
        glassOpacity = 0.42;
        glassBlur = 5;
        glassLiquid = 1;
        dockStyle = root.hub ? "liquid" : "blur";
        accent = "#0a84ff";
        fontFamily = "Open Runde";
        iconTint = false;
        iconTintColor = "#0a84ff";
        iconTintStrength = 1;
        hideMode = "smart";
        hideDelay = 450;
        monitor = "";
        showTrash = true;
        showLabels = true;
        showIndicators = true;
        bounceOnLaunch = true;
        showThumbs = true;
        windowCapture = false;
        glassLive = false;
    }

    function saveSettings() {
        var o = {
            "dockEnabled": dockEnabled,
            "settingsEnabled": settingsEnabled,
            "iconSize": iconSize,
            "magnification": magnification,
            "magnificationEnabled": magnificationEnabled,
            "spacing": spacing,
            "margin": margin,
            "cornerRadius": cornerRadius,
            "darkMode": darkMode,
            "appearanceMode": appearanceMode,
            "glassOpacity": glassOpacity,
            "dockStyle": dockStyle,
            "wallpaperPath": wallpaperPath,
            "glassDebug": glassDebug,
            "glassRim": glassRim,
            "glassGrain": glassGrain,
            "glassLiquid": glassLiquid,
            "glassBlur": glassBlur,
            "accent": String(accent),
            "fontFamily": fontFamily,
            "hideMode": hideMode,
            "hideDelay": hideDelay,
            "monitor": monitor,
            "showTrash": showTrash,
            "showLabels": showLabels,
            "showIndicators": showIndicators,
            "bounceOnLaunch": bounceOnLaunch,
            "showThumbs": showThumbs,
            "windowCapture": windowCapture,
            "glassLive": glassLive,
            "iconTint": iconTint,
            "iconTintColor": iconTintColor,
            "iconTintStrength": iconTintStrength
        };
        settingsStore.setText(JSON.stringify(o, null, 2));
    }

    function applySettings(o) {
        if (!o || typeof o !== "object")
            return ;

        var keys = ["dockEnabled", "settingsEnabled", "iconSize", "magnification", "magnificationEnabled", "spacing", "margin", "cornerRadius", "darkMode", "appearanceMode", "glassOpacity", "dockStyle", "wallpaperPath", "glassDebug", "glassRim", "glassGrain", "glassLiquid", "glassBlur", "accent", "fontFamily", "hideMode", "hideDelay", "monitor", "showTrash", "showLabels", "showIndicators", "bounceOnLaunch", "showThumbs", "windowCapture", "glassLive", "iconTint", "iconTintColor", "iconTintStrength"];
        for (var i = 0; i < keys.length; i++) {
            if (o[keys[i]] === undefined)
                continue;

            try {
                root[keys[i]] = o[keys[i]];
            } catch (err) {
            }
        }
    }

    function isShellApp(appId) {
        return appId === "org.quickshell";
    }

    function lookup(appId) {
        if (!appId)
            return null;

        var e = DesktopEntries.byId(appId);
        if (!e && DesktopEntries.heuristicLookup)
            e = DesktopEntries.heuristicLookup(appId);

        return e;
    }

    function keyOf(appId) {
        var e = lookup(appId);
        return (e ? e.id : appId).toLowerCase();
    }

    function winIdFor(tl) {
        for (var i = 0; i < winIdList.length; i++) if (winIdList[i].tl === tl) {
            return winIdList[i].id;
        }
        var id = winIdNext++;
        winIdList.push({
            "tl": tl,
            "id": id,
            "born": Date.now()
        });
        return id;
    }

    function winAge(tl) {
        for (var i = 0; i < winIdList.length; i++) if (winIdList[i].tl === tl) {
            return Date.now() - winIdList[i].born;
        }
        return 0;
    }

    // Use Ryoku's reactive, file-backed icon index instead of Qt's cached
    // Quickshell.iconPath(). The index follows GTK icon-theme changes live,
    // including WhiteSur selected when Gokko starts, without a shell restart.
    function iconSrc(icon) {
        return Applications.iconSrc(icon);
    }

    function gokkoIconCandidates(it) {
        function add(raw) {
            var name = raw === undefined || raw === null ? "" : String(raw).trim();
            if (!name)
                return ;

            name = name.replace(/^image:\/\/icon\//, "").replace(/[?].*$/, "");
            name = name.replace(/\.desktop$/i, "");
            if (name.indexOf("/") >= 0)
                name = name.substring(name.lastIndexOf("/") + 1).replace(/\.(svg|png|xpm)$/i, "");

            if (!name)
                return ;

            if (out.indexOf(name) < 0)
                out.push(name);

            var lower = name.toLowerCase();
            if (out.indexOf(lower) < 0)
                out.push(lower);

            if (name.indexOf(".") >= 0) {
                var last = name.split(".").pop();
                if (out.indexOf(last) < 0)
                    out.push(last);

                last = last.toLowerCase();
                if (out.indexOf(last) < 0)
                    out.push(last);

            }
        }

        var out = [];
        add(it.icon);
        add(it.appId);
        if (it.entry)
            add(it.entry.id);

        add(it.name);
        var key = (String(it.appId || "") + " " + String(it.icon || "") + " " + String(it.name || "")).toLowerCase();
        // Desktop IDs don't necessarily match the WhiteSur SVG names. Use
        // specific aliases, but only if the index confirms an actual file.
        if (/nautilus|org\.gnome\.files/.test(key)) {
            add("nautilus");
            add("org.gnome.Nautilus");
            add("folder");
        }
        if (/dolphin|org\.kde\.dolphin/.test(key)) {
            add("dolphin");
            add("org.kde.dolphin");
            add("folder");
        }
        if (/thunar/.test(key)) {
            add("thunar");
            add("folder");
        }
        if (/zen/.test(key)) {
            add("zen-browser");
            add("zen");
        }
        if (/vesktop|discord/.test(key)) {
            add("vesktop");
            add("discord");
        }
        if (/ghostty/.test(key)) {
            add("ghostty");
            add("com.mitchellh.ghostty");
        }
        if (/visual studio code|vscode|code-oss|\bcode\b/.test(key)) {
            add("code");
            add("visual-studio-code");
        }
        return out;
    }

    function gokkoIndexedIcon(name) {
        const url = Ryoku.Icons.path(name, true);
        return url.startsWith("file://") ? decodeURIComponent(url.substring(7)) : "";
    }

    function gokkoIconSrc(it) {
        // This property access makes QML re-evaluate every icon when the
        // asynchronous index arrives or the user changes their icon theme.
        void Ryoku.Icons.rev;
        if (!it)
            return root.logoPath;

        if (it.special === "trash") {
            var trashName = root.trashFull ? "user-trash-full" : "user-trash";
            var trash = gokkoIndexedIcon(trashName);
            if (trash !== "")
                return "file://" + trash;

            return Ryoku.Icons.path(trashName, "application-x-executable");
        }
        var raw = String(it.icon || "");
        if (raw === root.logoPath || it.special === "custom")
            return root.iconSrc(raw);

        var choices = gokkoIconCandidates(it);
        var fallback = "";
        for (var i = 0; i < choices.length; i++) {
            var match = gokkoIndexedIcon(choices[i]);
            if (match === "")
                continue;

            if (fallback === "")
                fallback = match;

        }
        if (fallback !== "")
            return "file://" + fallback;

        // Explicit paths from desktop files are valid app-provided fallbacks.
        if (raw.indexOf("file://") === 0)
            return raw;

        if (raw.charAt(0) === "/")
            return "file://" + raw;

        // Prefer a known indexed fallback. Never return image://icon/...: on
        // this Niri/Quickshell build it rendered the missing-image checkerboard.
        var generic = gokkoIndexedIcon("application-x-executable");
        return generic !== "" ? "file://" + generic : "file://" + root.logoPath;
    }

    function cellIconSrc(item) {
        return gokkoIconSrc(item);
    }

    function trashCheck() {
        if (!trashCheckProc.running)
            trashCheckProc.running = true;

    }

    // otherwise the standard XDG trash folder is cleared directly. (gio is not used: without gvfs it "succeeds" without doing anything.)
    function emptyTrash() {
        Quickshell.execDetached(["sh", "-c", "command -v ktrash6 >/dev/null 2>&1 && ktrash6 --empty && exit 0; " + "command -v ktrash5 >/dev/null 2>&1 && ktrash5 --empty && exit 0; " + "d=\"${XDG_DATA_HOME:-$HOME/.local/share}/Trash\"; " + "chmod -R u+w \"$d/files\" 2>/dev/null; " + "find \"$d/files\" \"$d/info\" -mindepth 1 -delete 2>/dev/null; " + "rm -f \"$d/directorysizes\""]);
        trashAfterEmpty.restart();
        if (bar)
            bar.playSound("trash", 0.8);

    }

    // the window an unpinned app is represented by: the focused one, else the first
    function thumbWindow(key) {
        var w = windowsFor(key);
        for (var i = 0; i < w.length; i++) if (w[i].activated) {
            return w[i];
        }
        return w.length > 0 ? w[0] : null;
    }

    // MacShell's own windows all have the app id "org.quickshell": the Clock window counts as the Clock app
    function appOf(tl) {
        return (tl.appId === "org.quickshell" && tl.title === "Clock") ? "macshell-clock" : tl.appId;
    }

    function windowsFor(key) {
        var out = [];
        var tls = ToplevelManager.toplevels.values;
        for (var i = 0; i < tls.length; i++) {
            if (tls[i].appId && keyOf(appOf(tls[i])) === key)
                out.push(tls[i]);

        }
        return out;
    }

    function activate(item, forceNew) {
        if (item.kind === "win") {
            if (item.tl)
                item.tl.activate();

            return ;
        }
        if (item.special === "trash") {
            // the file manager first (Dolphin understands trash:/ natively); xdg-open only as the last resort
            Quickshell.execDetached(["sh", "-c", "if command -v dolphin >/dev/null 2>&1; then exec dolphin trash:/; fi; " + "for fm in nautilus thunar nemo pcmanfm-qt; do if command -v $fm >/dev/null 2>&1; then exec $fm trash:///; fi; done; " + "exec xdg-open trash:///"]);
            return ;
        }
        var wins = windowsFor(item.key);
        if (wins.length > 0 && !forceNew) {
            var idx = -1;
            for (var i = 0; i < wins.length; i++) if (wins[i].activated) {
                idx = i;
            }
            wins[(idx + 1) % wins.length].activate();
            return ;
        }
        if (item.entry || item.key) {
            var L = {
            };
            for (var k in launching) L[k] = launching[k]
            L[item.key] = Date.now();
            launching = L;
            // resolve the desktop entry again at click time: the one stored in the dock model can be a stale object
            // (after the app database reloads it turned into "TypeError ... execute is not a function", and Files never opened)
            var ent = null;
            var rid = item.appId || item.key;
            try {
                ent = DesktopEntries.byId(rid);
            } catch (err) {
                ent = null;
            }
            if (!ent) {
                try {
                    ent = DesktopEntries.heuristicLookup ? DesktopEntries.heuristicLookup(item.key) : null;
                } catch (err2) {
                    ent = null;
                }
            }
            var ok = false;
            if (ent && typeof ent.execute === "function") {
                try {
                    ent.execute();
                    ok = true;
                } catch (err3) {
                    ok = false;
                }
            }
            if (!ok) {
                var id = rid;
                console.log("[macdock] launching", id, "via gtk-launch (desktop entry unavailable)");
                Quickshell.execDetached(["sh", "-c", 'gtk-launch "$1" 2>/dev/null || gtk-launch "$1.desktop" 2>/dev/null || exec "$1"', "sh", id]);
            }
            pruneTimer.restart();
        }
    }

    function togglePin(item) {
        var out = [], found = false;
        for (var i = 0; i < pinned.length; i++) {
            var id = String(pinned[i]).replace(/\.desktop$/, "");
            if (id.toLowerCase() === item.key) {
                found = true;
                continue;
            }
            out.push(pinned[i]);
        }
        if (!found && item.entry)
            out.push(item.entry.id);

        pinned = out;
        store.setText(JSON.stringify(out, null, 2));
        rebuild();
    }

    function reorderPinned(from, to) {
        var vis = [];
        for (var i = 0; i < items.length; i++) {
            var it = items[i];
            if (it.kind === "app" && it.pinned && !it.special)
                vis.push(it);
            else
                break;
        }
        if (from < 0 || from >= vis.length)
            return ;

        var moved = vis.splice(from, 1)[0];
        vis.splice(Math.max(0, Math.min(to, vis.length)), 0, moved);
        var out = [], have = {
        };
        for (var v = 0; v < vis.length; v++) {
            out.push(vis[v].entry.id);
            have[vis[v].key] = true;
        }
        for (var p = 0; p < pinned.length; p++) {
            var id = String(pinned[p]).replace(/\.desktop$/, "");
            if (!have[id.toLowerCase()])
                out.push(pinned[p]);

        }
        pinned = out;
        store.setText(JSON.stringify(out, null, 2));
        rebuild();
    }

    function menuFor(item) {
        var m = [];
        if (item.kind === "win") {
            m.push({
                "kind": "item",
                "label": I18n.tr("Show"),
                "run": function() {
                    activate(item, false);
                }
            });
            m.push({
                "kind": "item",
                "label": I18n.tr("Close"),
                "run": function() {
                    if (item.tl)
                        item.tl.close();

                }
            });
            m.push({
                "kind": "sep"
            });
            m.push({
                "kind": "item",
                "label": I18n.tr("Settings\u2026"),
                "run": function() {
                    root.openPrefs();
                }
            });
            return m;
        }
        if (item.special === "trash") {
            m.push({
                "kind": "item",
                "label": I18n.tr("Open"),
                "run": function() {
                    activate(item, false);
                }
            });
            m.push({
                "kind": "item",
                "label": I18n.tr("Empty Trash"),
                "confirm": true,
                "disabled": !trashFull,
                "run": function() {
                    root.emptyTrash();
                }
            });
            m.push({
                "kind": "sep"
            });
            m.push({
                "kind": "item",
                "label": I18n.tr("Settings\u2026"),
                "run": function() {
                    root.openPrefs();
                }
            });
            return m;
        }
        var wins = windowsFor(item.key);
        if (wins.length > 0) {
            for (var i = 0; i < wins.length && i < 8; i++) {
                (function(w) {
                    var t = w.title && w.title.length > 0 ? w.title : item.name;
                    m.push({
                        "kind": "item",
                        "label": (w.activated ? "\u2713  " : "") + t,
                        "run": function() {
                            w.activate();
                        }
                    });
                })(wins[i]);
            }
            m.push({
                "kind": "sep"
            });
        }
        if (item.entry) {
            m.push({
                "kind": "item",
                "label": item.pinned ? I18n.tr("Remove from Dock") : I18n.tr("Keep in Dock"),
                "run": function() {
                    togglePin(item);
                }
            });
            m.push({
                "kind": "item",
                "label": wins.length > 0 ? I18n.tr("New Window") : I18n.tr("Open"),
                "run": function() {
                    activate(item, true);
                }
            });
        }
        if (wins.length > 0) {
            m.push({
                "kind": "sep"
            });
            m.push({
                "kind": "item",
                "label": I18n.tr("Quit"),
                "run": function() {
                    var ws = windowsFor(item.key);
                    for (var j = 0; j < ws.length; j++) ws[j].close()
                }
            });
        }
        m.push({
            "kind": "sep"
        });
        m.push({
            "kind": "item",
            "label": I18n.tr("Settings\u2026"),
            "run": function() {
                root.openPrefs();
            }
        });
        return m;
    }

    function rebuild() {
        if (!dockActive)
            return ;

        var tls = ToplevelManager.toplevels.values;
        var running = {
        };
        var runOrder = [];
        for (var i = 0; i < tls.length; i++) {
            var id = appOf(tls[i]);
            if (!id)
                continue;

            var k = keyOf(id);
            if (!running[k]) {
                running[k] = true;
                runOrder.push({
                    "key": k,
                    "appId": id
                });
            }
        }
        var L = {
        }, now = Date.now(), changed = false;
        for (var lk in launching) {
            if (!running[lk] && now - launching[lk] < 8000)
                L[lk] = launching[lk];
            else
                changed = true;
        }
        if (changed)
            launching = L;

        var list = [], seen = {
        };
        for (var p = 0; p < pinned.length; p++) {
            var e = DesktopEntries.byId(String(pinned[p]).replace(/\.desktop$/, ""));
            if (!e)
                continue;

            var ek = e.id.toLowerCase();
            if (seen[ek])
                continue;

            seen[ek] = true;
            list.push({
                "kind": "app",
                "key": ek,
                "appId": e.id,
                "name": e.name,
                "icon": e.icon,
                "entry": e,
                "running": !!running[ek],
                "pinned": true
            });
        }
        var extras = [];
        for (var r = 0; r < runOrder.length; r++) if (!seen[runOrder[r].key]) {
            extras.push(runOrder[r]);
        }
        if (extras.length > 0 && list.length > 0)
            list.push({
            "kind": "sep",
            "key": "sep:run"
        });

        for (var x = 0; x < extras.length; x++) {
            var e2 = lookup(extras[x].appId);
            var own = isShellApp(extras[x].appId);
            list.push({
                "kind": "app",
                "key": extras[x].key,
                "appId": e2 ? e2.id : extras[x].appId,
                "name": own ? "MacShell" : (e2 ? e2.name : extras[x].appId),
                "icon": own ? logoPath : (e2 ? e2.icon : extras[x].appId.toLowerCase()),
                "entry": e2,
                "running": true,
                "pinned": false
            });
        }
        // window previews: one cell per open window, in their own section next to the Trash
        var winItems = [], liveWins = [];
        // With capture disabled, icon-only previews duplicate the running app section.
        if (showThumbs && windowCapture) {
            for (var w = 0; w < tls.length; w++) {
                var tl = tls[w];
                if (!tl.appId || tl.title === "macshell Settings")
                    continue;

                // live capture off: a preview cell is only an app icon, so a pinned app (its icon is already in the Dock) gets none; unpinned apps keep theirs
                if (!windowCapture && seen[keyOf(appOf(tl))])
                    continue;

                var e3 = lookup(appOf(tl));
                var wid = winIdFor(tl);
                liveWins.push(tl);
                if (winAge(tl) < 200) {
                    if (!youngWin.running)
                        youngWin.start();

                    continue;
                } // no preview (= no capture) for brand-new windows
                var own3 = isShellApp(tl.appId);
                winItems.push({
                    "kind": "win",
                    "key": "win:" + wid,
                    "tl": tl,
                    "name": own3 ? (tl.title || "MacShell") : (e3 ? e3.name : tl.appId),
                    "icon": own3 ? logoPath : (e3 ? e3.icon : tl.appId.toLowerCase()),
                    "entry": null,
                    "running": false,
                    "pinned": false
                });
            }
        }
        var keep = [];
        for (var wi = 0; wi < winIdList.length; wi++) if (liveWins.indexOf(winIdList[wi].tl) >= 0) {
            keep.push(winIdList[wi]);
        }
        winIdList = keep;
        if (showTrash || winItems.length > 0) {
            list.push({
                "kind": "sep",
                "key": "sep:win"
            });
            for (var wj = 0; wj < winItems.length; wj++) list.push(winItems[wj])
        }
        if (showTrash && winItems.length > 0)
            list.push({
            "kind": "sep",
            "key": "sep:trash"
        });

        if (showTrash)
            list.push({
                "kind": "app",
                "key": "__trash",
                "name": "Trash",
                "icon": "user-trash",
                "entry": null,
                "running": false,
                "pinned": true,
                "special": "trash"
            });

        var firstBuild = (lastSig === "");
        // closed apps / windows don't vanish: they stay for a moment as "leaving" cells that shrink and fade out —
        // the opening animation played backwards — then are dropped by leaveTimer's rebuild
        var liveKeys = {
        };
        for (var lq = 0; lq < list.length; lq++) if (list[lq].key) {
            liveKeys[list[lq].key] = true;
        }
        var LV = {
        };
        for (var lk2 in leaving) if (!liveKeys[lk2] && now - leaving[lk2] < leaveMs) {
            LV[lk2] = leaving[lk2];
        }
        if (!firstBuild) {
            var prev = items || [];
            for (var pv = 0; pv < prev.length; pv++) {
                var po = prev[pv];
                if (!po.key || liveKeys[po.key])
                    continue;

                if (LV[po.key] === undefined) {
                    if (po.leaving)
                        continue;

                    LV[po.key] = now;
                }
                // put it back after the item that preceded it last time
                var at = 0;
                for (var pb = pv - 1; pb >= 0; pb--) {
                    var ix = -1;
                    for (var q = 0; q < list.length; q++) if (list[q].key === prev[pb].key) {
                        ix = q;
                        break;
                    }
                    if (ix >= 0) {
                        at = ix + 1;
                        break;
                    }
                }
                var cp = {
                };
                for (var f in po) cp[f] = po[f]
                cp.leaving = true;
                cp.leaveAt = LV[po.key];
                cp.fresh = false;
                cp.tl = null; // the window is gone: never capture a destroyed toplevel (that crashed the shell)
                list.splice(at, 0, cp);
            }
        }
        leaving = LV;
        var anyLeaving = false;
        for (var lk3 in LV) {
            anyLeaving = true;
            break;
        }
        if (anyLeaving)
            leaveTimer.restart();

        var nowKeys = {
        }, nA = 0, nS = 0, sig = [];
        for (var n = 0; n < list.length; n++) {
            var it = list[n];
            it.nA = nA;
            it.nS = nS;
            if (it.kind === "sep")
                nS++;
            else
                nA++;
            if (it.key && !it.leaving) {
                it.fresh = !firstBuild && !knownKeys[it.key];
                nowKeys[it.key] = true;
            }
            sig.push(it.kind + ":" + (it.key || "") + ":" + it.running + ":" + (it.icon || "") + (it.leaving ? ":L" : ""));
        }
        appCount = nA;
        sepCount = nS;
        knownKeys = nowKeys;
        var s = sig.join("|");
        if (s !== lastSig) {
            lastSig = s;
            var map = {
            };
            for (var mi = 0; mi < list.length; mi++) map[list[mi].key] = list[mi]
            itemMap = map;
            items = list;
            syncModel(list);
        }
    }

    function glassFailed() {
        glassState = "failed";
    }

    function startGlass() {
        if (dockGlassState === "idle" || dockGlassState === "failed") {
            dockGlassState = "building";
            dockQsbProc.running = true;
        }
        if (glassState === "ready" || glassState === "building")
            return ;

        glassState = "building";
        qsbProc.running = true;
        // Ryoku owns wallpaper refresh; no standalone hub.refreshWallpaper().
        refreshBusy();
    }

    function wallpaperFor(screenName) {
        var current = wallpaperMap["wallpaper.monitors." + screenName] || wallpaperMap["wallpaper.last"] || wallpaperMap["wallpaper.default"] || "";
        // Hosted Niri Dock always follows Ryogami; never restore the
        // saved MacDock background while its poster is being refreshed.
        var p = (hub && hub.nativeBackdrop) ? current : (wallpaperPath !== "" ? wallpaperPath : current);
        if (p.indexOf("~/") === 0)
            p = Quickshell.env("HOME") + p.substring(1);

        return p;
    }

    function fileUrl(p) {
        if (p === "")
            return "";

        if (p.indexOf("file://") === 0)
            return p;

        if (p.charAt(0) !== "/")
            return "";

        return "file://" + encodeURI(p).replace(/#/g, "%23").replace(/\?/g, "%3F");
    }

    function refreshBusy() {
        if (!dockActive)
            return ;

        if (!macWm.ready) {
            busyMonitors = ({
            });
            return ;
        }
        if (macWm.ready) {
            var busy = {
            }, mons = macWm.monitorRows, clients = macWm.clientRows;
            for (var i = 0; i < mons.length; i++) {
                var ws = String(mons[i].activeWorkspace.id);
                for (var j = 0; j < clients.length; j++) {
                    var c = clients[j];
                    if (c.monitor === i && String(c.workspace.id) === ws && !c.floating) {
                        busy[mons[i].name] = true;
                        break;
                    }
                }
            }
            busyMonitors = busy;
            return ;
        }
        if (monProc.running || clientProc.running) {
            refreshPending = true;
            return ;
        }
        monProc.running = true;
    }

    // Match the 0.3.0 method: recompute directly from hyprctl's monitor/client snapshot after each compositor event.
    function computeBusy(clients) {
        if (!Array.isArray(clients))
            clients = [];

        var busy = {
        };
        for (var m = 0; m < monData.length; m++) {
            var mon = monData[m];
            if (!mon || mon.id === undefined || !mon.name)
                continue;

            var ids = [mon.activeWorkspace && mon.activeWorkspace.id !== undefined ? mon.activeWorkspace.id : -999];
            if (mon.specialWorkspace && mon.specialWorkspace.id !== undefined && mon.specialWorkspace.id !== 0)
                ids.push(mon.specialWorkspace.id);

            for (var c = 0; c < clients.length; c++) {
                var cl = clients[c];
                if (!cl || cl.floating || !cl.mapped || cl.hidden)
                    continue;

                if (cl.monitor !== mon.id)
                    continue;

                if (!cl.workspace || cl.workspace.id === undefined)
                    continue;

                if (ids.indexOf(cl.workspace.id) >= 0) {
                    busy[mon.name] = true;
                    break;
                }
            }
        }
        busyMonitors = busy;
    }

    onFontFamilyChanged: {
        if (fontFamily.indexOf("Inter") === 0) {
            fontFamily = "Open Runde";
        }
    }
    onSettingsReadyChanged: {
        if (settingsReady && Quickshell.env("RYOKU_MACSHELL_PROBE"))
            Qt.callLater(function() {
            console.log("MACSHELL_DOCK_STATE style=" + root.dockStyle + " opacity=" + root.glassOpacity + " shader=" + root.glassState + " liquid=" + root.liquidActive);
        });

    }
    onSettingsSigChanged: {
        if (settingsReady) {
            saveTimer.restart();
        }
    }
    onShowTrashChanged: {
        rebuild();
        if (showTrash)
            trashCheck();

    }
    onShowThumbsChanged: rebuild()
    onWindowCaptureChanged: rebuild()
    onDockStyleChanged: {
        if (dockStyle === "liquid") {
            startGlass();
        }
    }
    onGlassStateChanged: console.log("[macdock-glass] state:", glassState)
    onDockGlassStateChanged: console.log("[gokko-niri] Dock-specific shader state:", dockGlassState)
    onWallpaperMapChanged: console.log("[macdock-glass] wallpaper sources:", JSON.stringify(wallpaperMap))
    Component.onCompleted: {
        Quickshell.execDetached(["mkdir", "-p", configDir]);
        if (dockActive) {
            rebuild();
            refreshBusy();
            trashCheck();
        }
    }

    MacParts.WmBridge {
        id: macWm
    }

    Component {
        id: settingsComponent

        SettingsWindow {
        }

    }

    Connections {
        function onDarkModeChanged() {
            if (root.darkMode !== root.bar.darkMode)
                root.darkMode = root.bar.darkMode;

        }

        function onAppearanceModeChanged() {
            if (root.appearanceMode !== root.bar.appearanceMode)
                root.appearanceMode = root.bar.appearanceMode;

        }

        target: root.bar
    }

    FileView {
        id: dispFile

        path: Quickshell.env("HOME") + "/.config/macshell/displays.json"
        printErrors: false
        onLoaded: {
            try {
                root.displays = JSON.parse(text());
            } catch (e) {
            }
        }
    }

    Connections {
        function onMonitorRowsChanged() {
            root.refreshMons();
        }

        function onReadyChanged() {
            root.refreshMons();
        }

        target: macWm
    }

    Process {
        id: monListProc

        command: ["hyprctl", "-j", "monitors"]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.monList = JSON.parse(text);
                } catch (e) {
                }
            }
        }

    }

    Timer {
        id: monRefreshSoon

        interval: 700
        onTriggered: root.refreshMons()
    }
    // change a monitor's mode; it reverts by itself after 15 s unless kept

    Timer {
        id: revertTimer

        interval: 1000
        repeat: true
        onTriggered: {
            root.revertLeft--;
            if (root.revertLeft <= 0)
                root.revertMode();

        }
    }

    Process {
        running: true
        command: ["sh", "-c", "n=$(getent passwd \"$USER\" | cut -d: -f5 | cut -d, -f1); printf '%s' \"${n:-$USER}\""]

        stdout: StdioCollector {
            onStreamFinished: {
                if (text.trim() !== "") {
                    root.userName = text.trim();
                }
            }
        }

    }

    ListModel {
        id: dockModel
    }

    Timer {
        id: leaveTimer

        interval: root.leaveMs + 30
        onTriggered: root.rebuild()
    }

    FileView {
        id: settingsStore

        path: root.configDir + "/settings.json"
        printErrors: false
        onLoaded: {
            try {
                root.applySettings(JSON.parse(text()));
            } catch (err) {
            }
            if (!root.captureSafetyApplied) {
                root.captureSafetyApplied = true;
                root.windowCapture = false;
                root.glassLive = false;
            }
            root.settingsReady = true;
            if (root.dockStyle === "liquid")
                root.startGlass();

        }
        onLoadFailed: {
            root.settingsReady = true;
            if (root.dockStyle === "liquid")
                root.startGlass();

        }
    }

    Timer {
        id: saveTimer

        interval: 400
        onTriggered: root.saveSettings()
    }

    Timer {
        id: youngWin

        interval: 250
        onTriggered: root.rebuild()
    }

    Process {
        id: trashCheckProc

        command: ["sh", "-c", "mkdir -p \"$1\"; if [ -n \"$(ls -A \"$1\" 2>/dev/null | head -n 1)\" ]; then s=1; else s=0; fi; " + "if command -v inotifywait >/dev/null 2>&1; then w=w; else w=p; fi; echo \"$s $w\"", "sh", root.trashDir]

        stdout: StdioCollector {
            onStreamFinished: {
                var t = text.trim().split(" ");
                root.trashFull = t[0] === "1";
                root.trashPoll = t[1] === "p";
                root.trashReady = true;
            }
        }

    }

    Process {
        id: trashWatch

        running: root.dockActive && root.showTrash && root.trashReady && !root.trashPoll
        command: ["inotifywait", "-m", "-q", "-e", "create", "-e", "delete", "-e", "moved_to", "-e", "moved_from", root.trashDir]

        stdout: SplitParser {
            onRead: (data) => {
                return trashDebounce.restart();
            }
        }

    }
    // Empty Trash: KDE's ktrash when it exists (it also cleans trashes on other drives and keeps Dolphin's trash icon in sync),

    Timer {
        id: trashAfterEmpty

        interval: 900
        onTriggered: root.trashCheck()
    }

    Timer {
        id: trashDebounce

        interval: 150
        onTriggered: root.trashCheck()
    }

    Timer {
        interval: 3000
        repeat: true
        running: root.dockActive && root.showTrash && root.trashPoll
        onTriggered: root.trashCheck()
    }

    Timer {
        id: tickDebounce

        interval: 120
        onTriggered: root.windowTick++
    }

    Process {
        id: qsbProc

        command: ["sh", "-c", "mkdir -p \"$(dirname \"$2\")\"; " + "for q in qsb qsb6 qsb-qt6 /usr/lib/qt6/bin/qsb /usr/lib64/qt6/bin/qsb /usr/lib/qt/bin/qsb; do " + "  if command -v \"$q\" >/dev/null 2>&1; then \"$q\" --qt6 -o \"$2\" \"$1\" && exit 0; fi; " + "done; " + "[ -f \"$1.qsb\" ] && cp \"$1.qsb\" \"$2\" && exit 0; " + "exit 1", "sh", root.glassShaderSrc, root.glassShaderOut]
        onExited: (code, status) => {
            return root.glassState = (code === 0 ? "ready" : "failed");
        }

        stderr: StdioCollector {
            onStreamFinished: {
                if (text.trim() !== "") {
                    console.log("[macdock-glass] qsb:", text.trim());
                }
            }
        }

    }

    Process {
        id: dockQsbProc

        command: ["sh", "-c", "mkdir -p \"$(dirname \"$2\")\"; " + "for q in qsb qsb6 qsb-qt6 /usr/lib/qt6/bin/qsb /usr/lib64/qt6/bin/qsb /usr/lib/qt/bin/qsb; do " + "  if command -v \"$q\" >/dev/null 2>&1; then \"$q\" --qt6 -o \"$2\" \"$1\" && exit 0; fi; " + "done; " + "[ -f \"$1.qsb\" ] && cp \"$1.qsb\" \"$2\" && exit 0; " + "exit 1", "sh", root.dockGlassSrc, root.dockGlassOut]
        onExited: (code, status) => {
            return root.dockGlassState = (code === 0 ? "ready" : "failed");
        }

        stderr: StdioCollector {
            onStreamFinished: {
                if (text.trim() !== "") {
                    console.log("[macdock-glass] dockglass qsb:", text.trim());
                }
            }
        }

    }

    Binding {
        target: root.hub
        property: "dockWantsWallpaper"
        value: root.liquidActive
    }

    Binding {
        target: root.hub
        property: "dockWantsGeo"
        value: root.liquidActive && (root.dockEnabled || prefsWindow.visible)
    }
    // window captures are admitted by the shared gate in shell.qml (hub.tlFor): 0.2 s after a window appears, one every 110 ms

    Process {
        id: monProc

        command: ["hyprctl", "-j", "monitors"]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.monData = JSON.parse(text);
                } catch (err) {
                    root.monData = [];
                }
                clientProc.running = true;
            }
        }

    }

    Process {
        id: clientProc

        command: ["hyprctl", "-j", "clients"]

        stdout: StdioCollector {
            onStreamFinished: {
                try {
                    root.computeBusy(JSON.parse(text));
                } catch (err) {
                    root.computeBusy([]);
                }
                if (root.refreshPending) {
                    root.refreshPending = false;
                    monProc.running = true;
                }
            }
        }

    }

    Connections {
        function onRawEvent(event) {
            busyDebounce.restart();
            tickDebounce.restart();
        }

        target: macWm
    }

    Timer {
        id: busyDebounce

        interval: 120
        onTriggered: root.refreshBusy()
    }

    FileView {
        id: store

        path: root.configDir + "/pinned.json"
        printErrors: false
        onLoaded: {
            try {
                var a = JSON.parse(text());
                if (Array.isArray(a)) {
                    root.pinned = a;
                    root.rebuild();
                }
            } catch (err) {
            }
        }
    }

    Connections {
        function onValuesChanged() {
            root.rebuild();
            settle.restart();
            tickDebounce.restart();
        }

        target: ToplevelManager.toplevels
    }

    Connections {
        function onValuesChanged() {
            root.rebuild();
        }

        target: DesktopEntries.applications
    }

    Timer {
        id: settle

        interval: 350
        onTriggered: root.rebuild()
    }

    Timer {
        id: pruneTimer

        interval: 8200
        onTriggered: root.rebuild()
    }

    // Runtime probe. Shader build success alone does not prove the Dock
    // glass layer has a usable image source or shader variant.
    Timer {
        interval: 2600
        repeat: false
        running: !!(root.hub && root.hub.nativeBackdrop) && root.settingsReady && root.dockEnabled
        onTriggered: console.log("[gokko-niri] Dock backend:", "style=" + root.dockStyle, "glassReady=" + root.liquidActive, "sharedShader=" + root.glassState, "dockShader=" + root.dockGlassState, "wallpaper=" + root.wallpaperFor(Quickshell.screens.length ? Quickshell.screens[0].name : ""))
    }

}

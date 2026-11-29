import gokko
import QtQuick
import shell.services as AuditTheme
import shell.barkit as HyperionShape
import QtQuick.Effects
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import "../lib/I18n.js" as I18n
import "../lib/Fonts.js" as Fonts
import gokko as MacParts

Window {
    // 1 · Connectivity
    // 2 · System
    // 3 · Desktop
    // 4 · Notifications & Sound
    // 5 · Security & Accounts
    // 6 · Input
    // 7 · Apps & About
    // ═════════════ PANES ═════════════
    // ── About ──
    // ═════════ macOS-style panes linked to the shell ═════════

    id: gokkoSettingsHost

    readonly property var macWm: controller.refMacWm
    required property var controller
    readonly property var currentPalette: pal
    readonly property var root: controller
    // ── navigation state ──
    property int cur: 0
    readonly property var currentPane: panes[cur] || panes.find(p => p.id === "general")
        || { id: "general", name: "General" }
    property var backStack: []
    property var fwdStack: []
    property string query: ""
    // grouped like macOS System Settings (sec = sidebar section; a gap is drawn between sections)
    readonly property var panes: [{
        "id": "wifi",
        "sec": 1,
        "name": "Wi-Fi",
        "wg": "wifi",
        "c1": "#3D9BFF",
        "c2": "#0A6CFF",
        "keys": "wireless network internet ssid join"
    }, {
        "id": "bluetooth",
        "sec": 1,
        "name": "Bluetooth",
        "wg": "bluetooth",
        "c1": "#3D9BFF",
        "c2": "#0A6CFF",
        "keys": "devices pair headphones mouse keyboard"
    }, {
        "id": "network",
        "sec": 1,
        "name": "Network",
        "wg": "ethernet",
        "c1": "#3D9BFF",
        "c2": "#0A6CFF",
        "keys": "ethernet ip address vpn tailscale connection"
    }, {
        "id": "general",
        "sec": 2,
        "name": "General",
        "glyph": "behavior",
        "c1": "#8E8E93",
        "c2": "#636366",
        "keys": "language shell enable disable dock menu bar panel show hide off on"
    }, {
        "id": "appearance",
        "sec": 2,
        "name": "Appearance",
        "glyph": "appearance",
        "c1": "#3A3A3C",
        "c2": "#1C1C1E",
        "keys": "theme dark light auto mode accent color glass liquid apple style translucency blur font spotlight top bar menus"
    }, {
        "id": "displays",
        "sec": 2,
        "name": "Displays",
        "wg": "sun",
        "c1": "#3D9BFF",
        "c2": "#0A6CFF",
        "keys": "brightness night shift monitor resolution refresh scale"
    }, {
        "id": "battery",
        "sec": 2,
        "name": "Battery",
        "wg": "bolt",
        "c1": "#4CD964",
        "c2": "#28A745",
        "keys": "power energy charge profile performance game mode gaming fullscreen"
    }, {
        "id": "dock",
        "sec": 3,
        "name": "Desktop & Dock",
        "glyph": "dock",
        "c1": "#2C2C2E",
        "c2": "#1C1C1E",
        "keys": "size icon magnification zoom spacing margin distance corner radius round square edge hide auto labels indicators bounce trash monitor preview app switcher alt tab"
    }, {
        "id": "menubar",
        "sec": 3,
        "name": "Menu Bar",
        "glyph": "menubar",
        "c1": "#3D9BFF",
        "c2": "#0A6CFF",
        "keys": "panel bar height clock date seconds 24 hour battery tray search spotlight week monday style liquid bluetooth screenshots"
    }, {
        "id": "launcher",
        "sec": 3,
        "name": "Spotlight",
        "glyph": "apps",
        "c1": "#3D9BFF",
        "c2": "#0A6CFF",
        "keys": "search apps launcher clipboard emoji paste"
    }, {
        "id": "controlcenter",
        "sec": 3,
        "name": "Control Center",
        "wg": "cc",
        "c1": "#8E8E93",
        "c2": "#636366",
        "keys": "modules tiles controls"
    }, {
        "id": "widgets",
        "sec": 3,
        "name": "Widgets",
        "glyph": "widgets",
        "c1": "#FF9F0A",
        "c2": "#FF7A00",
        "keys": "desktop widgets weather clock calendar player image photo add remove arrange edit size temperature fahrenheit celsius city location"
    }, {
        "id": "notifications",
        "sec": 4,
        "name": "Notifications",
        "wg": "bell",
        "c1": "#FF5E57",
        "c2": "#E8342A",
        "keys": "alerts banners popups do not disturb screenshot"
    }, {
        "id": "sound",
        "sec": 4,
        "name": "Sound",
        "wg": "speaker",
        "c1": "#FF5E7E",
        "c2": "#E8344F",
        "keys": "volume output input microphone speakers headphones effects ui sounds"
    }, {
        "id": "focus",
        "sec": 4,
        "name": "Focus",
        "wg": "moon",
        "c1": "#7D7AFF",
        "c2": "#5856D6",
        "keys": "do not disturb keep awake sleep"
    }, {
        "id": "users",
        "sec": 5,
        "name": "Users & Groups",
        "wg": "smile",
        "c1": "#3D9BFF",
        "c2": "#0A6CFF",
        "keys": "account user name picture avatar"
    }, {
        "id": "apps",
        "sec": 7,
        "name": "Applications",
        "glyph": "apps",
        "c1": "#FFB340",
        "c2": "#FF9500",
        "keys": "pinned apps keep remove reset dock"
    }, {
        "id": "about",
        "sec": 7,
        "name": "About",
        "glyph": "about",
        "c1": "#A7A7AD",
        "c2": "#7C7C82",
        "keys": "version reset config folder macdock macbar macshell"
    }].filter((p) => {
        const needsBar = ["wifi", "bluetooth", "network", "battery", "menubar", "controlcenter", "notifications", "sound", "focus"];
        if (needsBar.indexOf(p.id) >= 0 && !root.bar)
            return false;

        return p.id !== "widgets" || !!(root.hub && root.hub.widgets);
    })
    readonly property var filtered: {
        var q = query.trim().toLowerCase();
        var out = [];
        for (var i = 0; i < panes.length; i++) {
            var hay = (panes[i].name + " " + panes[i].keys).toLowerCase();
            if (q === "" || hay.indexOf(q) >= 0)
                out.push(i);

        }
        return out;
    }
    property int floatTries: 0
    readonly property int preferredWidth: 800
    readonly property int preferredHeight: 880

    function go(i) {
        if (i === cur)
            return ;

        backStack = backStack.concat([cur]);
        fwdStack = [];
        cur = i;
    }

    function back() {
        if (backStack.length === 0)
            return ;

        var b = backStack.slice();
        var p = b.pop();
        fwdStack = fwdStack.concat([cur]);
        backStack = b;
        cur = p;
    }

    function forward() {
        if (fwdStack.length === 0)
            return ;

        var f = fwdStack.slice();
        var p = f.pop();
        backStack = backStack.concat([cur]);
        fwdStack = f;
        cur = p;
    }

    title: "macshell Settings"
    width: 800
    height: 880
    minimumWidth: 560
    minimumHeight: 380
    visible: false
    color: "transparent"
    flags: Qt.Window | Qt.FramelessWindowHint
    onCurChanged: flick.contentY = 0
    // Settings always opens as a floating, centred window (no windowrule needed in hyprland.conf)
    onVisibleChanged: {
        if (visible) {
            showNormal();
            floatTries = 0;
            floatTimer.restart();
            if (root.glassState === "idle")
                root.startGlass();

        } else {
            Qt.callLater(function() {
                if (!gokkoSettingsHost.visible)
                    Runtime.settingsRequested = false;

            });
        }
    }

    // where this window sits on its monitor, for the glass sidebar's backdrop
    QtObject {
        id: prefsGlassGeo

        readonly property var g: {
            var cs = root.glassClients || [], ms = root.hub ? (root.hub.monData || []) : [];
            for (var i = 0; i < cs.length; i++) {
                var c = cs[i];
                if (c.title !== gokkoSettingsHost.title || !c.mapped)
                    continue;

                for (var j = 0; j < ms.length; j++) {
                    var mm = ms[j];
                    if (mm.id !== c.monitor)
                        continue;

                    var sc = mm.scale || 1;
                    return {
                        "x": c.at[0] - mm.x,
                        "y": c.at[1] - mm.y,
                        "mw": mm.width / sc,
                        "mh": mm.height / sc,
                        "mon": mm.name
                    };
                }
            }
            return null;
        }
        readonly property bool ok: g !== null
        readonly property real x: ok ? g.x : 0
        readonly property real y: ok ? g.y : 0
        readonly property real mw: ok ? g.mw : 1
        readonly property real mh: ok ? g.mh : 1
        readonly property string mon: ok ? g.mon : ""
    }

    Shortcut {
        sequences: ["Escape", "Ctrl+W"]
        onActivated: gokkoSettingsHost.visible = false
    }

    Timer {
        id: floatTimer

        interval: 140
        repeat: true
        onTriggered: {
            // the compositor maps the window a moment after it becomes visible: send the dispatches a few times
            var sel = 'window = "title:^(' + gokkoSettingsHost.title + ')$"';
            macWm.dispatch('hl.dsp.window.float({ action = "enable", ' + sel + ' })');
            // the window draws its own macOS-style edge: no Hyprland border, and Hyprland's rounding (used for its
            // shadow and the blur behind the sidebar) matches the window's own corner radius
            macWm.dispatch('hl.dsp.window.set_prop({ prop = "border_size", value = "0", ' + sel + ' })');
            macWm.dispatch('hl.dsp.window.set_prop({ prop = "rounding", value = "' + frame.radius + '", ' + sel + ' })');
            // Hyprland can remember an older floating size; reapply the compact size after mapping.
            if (gokkoSettingsHost.floatTries >= 1) {
                macWm.dispatch('hl.dsp.window.resize({ x = ' + gokkoSettingsHost.preferredWidth + ', y = ' + gokkoSettingsHost.preferredHeight + ', "exact", ' + sel + ' })');
                macWm.dispatch('hl.dsp.window.center({ ' + sel + ' })');
            }
            if (++gokkoSettingsHost.floatTries >= 4)
                stop();

        }
    }

    // ── palette ──
    QtObject {
        id: pal

        readonly property bool dark: root.darkMode
        readonly property string fam: root.fontFamily
        readonly property color accent: AuditTheme.Theme.primary
        readonly property bool glass: root.liquidActive
        readonly property color content: AuditTheme.Theme.surface
        readonly property color sidebar: AuditTheme.Theme.surfaceContainerLow
        // the pages are opaque (only the sidebar is translucent), so the cards are solid too
        readonly property color contentSolid: AuditTheme.Theme.surface
        readonly property color sidebarGlass: AuditTheme.Theme.surfaceContainerLow
        readonly property color card: AuditTheme.Theme.surfaceContainer
        readonly property color cardBorder: AuditTheme.Theme.outlineVariant
        readonly property color windowBorder: AuditTheme.Theme.outlineVariant
        // two-tone macOS window edge: a thin dark line outside, a soft highlight just inside it
        readonly property color edgeOuter: AuditTheme.Theme.outlineVariant
        readonly property color edgeInner: AuditTheme.Theme.outlineVariant
        readonly property color sep: AuditTheme.Theme.outlineVariant
        readonly property color text: AuditTheme.Theme.onSurface
        readonly property color text2: AuditTheme.Theme.onSurfaceVariant
        readonly property color text3: AuditTheme.Theme.onSurfaceVariant
        readonly property color track: AuditTheme.Theme.surfaceContainerHighest
        readonly property color switchOff: AuditTheme.Theme.surfaceContainerHighest
        readonly property color ctrl: AuditTheme.Theme.surfaceContainer
        readonly property color ctrlSel: AuditTheme.Theme.secondaryContainer
        readonly property color button: AuditTheme.Theme.surfaceContainerHigh
        readonly property color buttonPressed: AuditTheme.Theme.secondaryContainer
        readonly property color buttonBorder: AuditTheme.Theme.outlineVariant
        readonly property color field: AuditTheme.Theme.surfaceContainer
        readonly property color hover: AuditTheme.Theme.surfaceContainerHigh
        readonly property color selInactive: AuditTheme.Theme.secondaryContainer
        readonly property color lightOff: AuditTheme.Theme.surfaceContainerHighest
        readonly property color danger: AuditTheme.Theme.error

        function lightBorder(active, c) {
            return active ? Qt.darker(c, dark ? 1.12 : 1.22) : "transparent";
        }

    }

    NumberAnimation {
        id: fadeIn

        target: paneLoader
        property: "opacity"
        from: 0
        to: 1
        duration: 160
    }

    // ── frame ──
    HyperionShape.StyleRect {
        id: frame

        anchors.fill: parent
        radius: AuditTheme.Theme.designRadius(12, AuditTheme.Theme.cuts.small)
        // Niri paints its focus/border rectangle behind transparent windows.
        // The old transparent frame let that rectangle recolour the sidebar
        // whenever Settings gained or lost focus. Paint an opaque frame on
        // Niri, then let the existing translucent sidebar blend over THIS
        // stable colour rather than over Niri's changing focus ring.
        // Rounded corners remain transparent because the frame is rounded.
        color: root.hub && root.hub.nativeBackdrop ? pal.sidebar : "transparent"
        border.width: 1
        border.color: pal.edgeOuter

        // inner highlight (on top of everything, never takes the mouse)
        HyperionShape.StyleRect {
            anchors.fill: parent
            anchors.margins: 1
            radius: frame.radius - 1
            color: "transparent"
            border.width: 1
            border.color: pal.edgeInner
            z: 900
        }

        // opaque page area: from the sidebar's right edge to the window edge (rounded on the right only)
        HyperionShape.StyleRect {
            x: sidebar.x + sidebar.width
            y: 1
            width: parent.width - x - 1
            height: parent.height - 2
            radius: AuditTheme.Theme.designRadius(11, AuditTheme.Theme.cuts.small)
            color: pal.contentSolid

            Rectangle {
                anchors.left: parent.left
                width: 12
                height: parent.height
                color: parent.color
            }

        }

        // Native Wayland resize handles for this frameless window.
        MouseArea {
            x: 12
            y: 0
            width: parent.width - 24
            height: 6
            z: 1000
            cursorShape: Qt.SizeVerCursor
            onPressed: gokkoSettingsHost.startSystemResize(Qt.TopEdge)
        }

        MouseArea {
            x: 12
            y: parent.height - 6
            width: parent.width - 24
            height: 6
            z: 1000
            cursorShape: Qt.SizeVerCursor
            onPressed: gokkoSettingsHost.startSystemResize(Qt.BottomEdge)
        }

        MouseArea {
            x: 0
            y: 12
            width: 6
            height: parent.height - 24
            z: 1000
            cursorShape: Qt.SizeHorCursor
            onPressed: gokkoSettingsHost.startSystemResize(Qt.LeftEdge)
        }

        MouseArea {
            x: parent.width - 6
            y: 12
            width: 6
            height: parent.height - 24
            z: 1000
            cursorShape: Qt.SizeHorCursor
            onPressed: gokkoSettingsHost.startSystemResize(Qt.RightEdge)
        }

        MouseArea {
            x: 0
            y: 0
            width: 12
            height: 12
            z: 1001
            cursorShape: Qt.SizeFDiagCursor
            onPressed: gokkoSettingsHost.startSystemResize(Qt.TopEdge | Qt.LeftEdge)
        }

        MouseArea {
            x: parent.width - 12
            y: 0
            width: 12
            height: 12
            z: 1001
            cursorShape: Qt.SizeBDiagCursor
            onPressed: gokkoSettingsHost.startSystemResize(Qt.TopEdge | Qt.RightEdge)
        }

        MouseArea {
            x: 0
            y: parent.height - 12
            width: 12
            height: 12
            z: 1001
            cursorShape: Qt.SizeBDiagCursor
            onPressed: gokkoSettingsHost.startSystemResize(Qt.BottomEdge | Qt.LeftEdge)
        }

        MouseArea {
            x: parent.width - 12
            y: parent.height - 12
            width: 12
            height: 12
            z: 1001
            cursorShape: Qt.SizeFDiagCursor
            onPressed: gokkoSettingsHost.startSystemResize(Qt.BottomEdge | Qt.RightEdge)
        }

        // drag the window by its top strip
        Item {
            z: 3 // above the page scroller (which now reaches the top), below the sidebar with the traffic lights
            width: parent.width
            height: 52

            DragHandler {
                target: null
                onActiveChanged: {
                    if (active) {
                        gokkoSettingsHost.startSystemMove();
                    }
                }
            }

        }

        // ───────── sidebar ─────────
        HyperionShape.StyleRect {
            id: sidebar

            // the sidebar is the normal flat one, attached to the window edge (set floating to true for the inset glass card)
            readonly property bool floating: false

            z: 4
            x: sidebar.floating ? 8 : 1
            y: sidebar.floating ? 8 : 1
            width: sidebar.floating ? 224 : 232
            height: parent.height - (sidebar.floating ? 16 : 2)
            radius: sidebar.floating ? 18 : 11
            // frosted: a translucent pane over Hyprland's blur of what's behind the window (no Liquid Glass shader)
            color: sidebar.floating ? (pal.dark ? Qt.rgba(1, 1, 1, 0.06) : Qt.rgba(1, 1, 1, 0.35)) : "transparent"
            border.width: sidebar.floating ? 1 : 0
            border.color: pal.dark ? Qt.rgba(1, 1, 1, 0.1) : Qt.rgba(0, 0, 0, 0.08)

            // translucent fill, drawn as ONE layer so the rounded body and the square right edge don't add up to a darker band:
            // both shapes are opaque inside the layer, and the layer carries the translucency
            Item {
                visible: !sidebar.floating
                anchors.fill: parent
                z: -1
                layer.enabled: true
                opacity: pal.sidebarGlass.a

                HyperionShape.StyleRect {
                    anchors.fill: parent
                    radius: sidebar.radius
                    color: Qt.rgba(pal.sidebarGlass.r, pal.sidebarGlass.g, pal.sidebarGlass.b, 1)
                }

                Rectangle {
                    anchors.right: parent.right
                    width: 14
                    height: parent.height
                    color: Qt.rgba(pal.sidebarGlass.r, pal.sidebarGlass.g, pal.sidebarGlass.b, 1)
                }

            }

            Rectangle {
                visible: !sidebar.floating
                anchors.right: parent.right
                width: 1
                height: parent.height
                color: pal.sep
            }

            // the glass slab: refracts the wallpaper exactly where the window sits (Hyprland's blur is xray, so
            // that is also what the rest of the window shows, blurred)
            Loader {
                anchors.fill: parent
                z: -1
                active: false // Liquid Glass sidebar removed: Settings is plain transparent + frosted blur

                sourceComponent: Item {
                    id: sbg

                    readonly property real m: 64 // backdrop margin around the window (refraction reach)
                    readonly property real pad: 12 // shader padding (drop shadow)

                    Item {
                        id: prefsBackdrop

                        parent: frame
                        x: -sbg.m
                        y: -sbg.m
                        z: -100
                        width: frame.width + 2 * sbg.m
                        height: frame.height + 2 * sbg.m

                        Rectangle {
                            anchors.fill: parent
                            color: AuditTheme.Theme.surfaceContainer
                        }

                        Image {
                            x: sbg.m - prefsGlassGeo.x
                            y: sbg.m - prefsGlassGeo.y
                            width: prefsGlassGeo.mw
                            height: prefsGlassGeo.mh
                            source: root.fileUrl(root.wallpaperFor(prefsGlassGeo.mon))
                            sourceSize.width: prefsGlassGeo.mw
                            fillMode: Image.PreserveAspectCrop
                            asynchronous: true
                            smooth: true
                        }

                        MacParts.LiveWall {
                            x: sbg.m - prefsGlassGeo.x
                            y: sbg.m - prefsGlassGeo.y
                            width: prefsGlassGeo.mw
                            height: prefsGlassGeo.mh
                            video: root.bar ? root.bar.glassVideo : ""
                            live: root.glassLive && gokkoSettingsHost.visible
                            paused: !!root.bar && root.bar.gaming
                        }

                    }

                    ShaderEffectSource {
                        id: sbSrc

                        sourceItem: prefsBackdrop
                        hideSource: true
                        live: true
                        visible: false
                        textureSize: Qt.size(Math.round(prefsBackdrop.width / 2), Math.round(prefsBackdrop.height / 2))
                    }

                    MultiEffect {
                        id: sbBlurFx

                        source: sbSrc
                        width: sbSrc.textureSize.width
                        height: sbSrc.textureSize.height
                        blurEnabled: true
                        blurMax: 48
                        blur: Math.min(1, root.glassBlur * 1.4 * 0.5 / 48 + 0.25)
                        autoPaddingEnabled: false
                        visible: false
                    }

                    ShaderEffectSource {
                        id: sbBlur

                        sourceItem: sbBlurFx
                        live: true
                        mipmap: true
                        visible: false
                    }

                    ShaderEffect {
                        property variant src: sbBlur
                        property vector2d itemSize: Qt.vector2d(width, height)
                        property vector2d glassSize: Qt.vector2d(sidebar.width, sidebar.height)
                        property vector2d srcSize: Qt.vector2d(prefsBackdrop.width, prefsBackdrop.height)
                        property vector2d srcOffset: Qt.vector2d(sidebar.x - sbg.pad + sbg.m, sidebar.y - sbg.pad + sbg.m)
                        property real pad: sbg.pad
                        property real radius: sidebar.radius
                        property real bezel: 24
                        property real thickness: 30 * root.glassLiquid * 1.6
                        property real dispersion: 0.06 * root.glassLiquid * 1.3
                        property real magnify: 0.03 * root.glassLiquid
                        property real rim: Math.max(0.5, root.glassRim)
                        property real grain: root.glassGrain * 0.2
                        property real blurPx: 1.5
                        property real tintMix: root.glassOpacity * 0.5
                        property real saturation: 1.25
                        property real dark: root.dockDark ? 1 : 0
                        property real debug: 0
                        property real shadowAmt: 0.6
                        property real rimTint: 0
                        property real ringW: 0

                        x: -sbg.pad
                        y: -sbg.pad
                        width: sidebar.width + 2 * sbg.pad
                        height: sidebar.height + 2 * sbg.pad
                        fragmentShader: root.glassShaderUrl
                    }

                }

            }

            // traffic lights
            Item {
                id: lights

                x: 17
                y: 14
                width: 58
                height: 14

                Row {
                    scale: 0.93 // a touch smaller
                    transformOrigin: Item.TopLeft
                    spacing: 8

                    Repeater {
                        // minimize: not available (greyed out)

                        model: [{
                            "c": "#FF5F57",
                            "g": "\u00D7",
                            "on": true
                        }, {
                            "c": "#FEBC2E",
                            "g": "\u2212",
                            "on": false
                        }, {
                            "c": "#28C840",
                            "g": "↗",
                            "on": true
                        }]

                        delegate: HyperionShape.StyleRect {
                            required property var modelData

                            width: 14
                            height: 14
                            radius: AuditTheme.Theme.designRadius(7, AuditTheme.Theme.cuts.small)
                            color: (modelData.on && (gokkoSettingsHost.active || lightsMa.containsMouse)) ? modelData.c : pal.lightOff
                            border.width: 1
                            border.color: pal.lightBorder(modelData.on && (gokkoSettingsHost.active || lightsMa.containsMouse), modelData.c)

                            Canvas {
                                anchors.fill: parent
                                visible: lightsMa.containsMouse && parent.modelData.on
                                onVisibleChanged: {
                                    if (visible) {
                                        requestPaint();
                                    }
                                }
                                onPaint: {
                                    var ctx = getContext("2d");
                                    ctx.clearRect(0, 0, width, height);
                                    if (parent.modelData.g === "\u00D7") {
                                        ctx.strokeStyle = "rgba(0,0,0,0.58)";
                                        ctx.lineWidth = 1.1;
                                        ctx.lineCap = "round";
                                        ctx.beginPath();
                                        ctx.moveTo(4.9, 4.9);
                                        ctx.lineTo(9.1, 9.1);
                                        ctx.moveTo(9.1, 4.9);
                                        ctx.lineTo(4.9, 9.1);
                                        ctx.stroke();
                                    } else if (parent.modelData.g === "\u2212") {
                                        ctx.strokeStyle = "rgba(0,0,0,0.58)";
                                        ctx.lineWidth = 1.2;
                                        ctx.lineCap = "round";
                                        ctx.beginPath();
                                        ctx.moveTo(3.5, 7);
                                        ctx.lineTo(10.5, 7);
                                        ctx.stroke();
                                    } else if (parent.modelData.g === "↗") {
                                        ctx.fillStyle = "rgba(0,0,0,0.58)";
                                        ctx.beginPath();
                                        ctx.moveTo(6, 4);
                                        ctx.lineTo(10, 4);
                                        ctx.lineTo(10, 8);
                                        ctx.closePath();
                                        ctx.fill();
                                        ctx.beginPath();
                                        ctx.moveTo(8, 10);
                                        ctx.lineTo(4, 10);
                                        ctx.lineTo(4, 6);
                                        ctx.closePath();
                                        ctx.fill();
                                    }
                                }
                            }

                        }

                    }

                }

                MouseArea {
                    id: lightsMa

                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: (mouse) => {
                        // minimize is greyed out and does nothing

                        if (mouse.x < 22) {
                            gokkoSettingsHost.visible = false;
                        } else if (mouse.x < 44) {
                        } else if (mouse.x < 58) {
                            if (gokkoSettingsHost.visibility === Window.FullScreen)
                                gokkoSettingsHost.showNormal();
                            else
                                gokkoSettingsHost.showFullScreen();
                        }
                    }
                }

            }

            // search field
            HyperionShape.StyleRect {
                id: search

                x: 12
                y: 50
                width: parent.width - 24
                height: 28
                radius: AuditTheme.Theme.designRadius(7, AuditTheme.Theme.cuts.small)
                color: pal.field

                // focus ring
                HyperionShape.StyleRect {
                    anchors.fill: parent
                    anchors.margins: -2
                    radius: AuditTheme.Theme.designRadius(9, AuditTheme.Theme.cuts.small)
                    color: "transparent"
                    border.width: 3
                    border.color: Qt.rgba(pal.accent.r, pal.accent.g, pal.accent.b, 0.5)
                    visible: searchInput.activeFocus
                }

                // magnifier
                Item {
                    x: 9
                    anchors.verticalCenter: parent.verticalCenter
                    width: 14
                    height: 14

                    HyperionShape.StyleRect {
                        width: 9
                        height: 9
                        radius: AuditTheme.Theme.designRadius(4.5, AuditTheme.Theme.cuts.small)
                        color: "transparent"
                        border.width: 2
                        border.color: pal.text3
                    }

                    HyperionShape.StyleRect {
                        x: 8
                        y: 9
                        width: 5
                        height: 1.6
                        radius: AuditTheme.Theme.designRadius(0.8, AuditTheme.Theme.cuts.token)
                        color: pal.text3
                        rotation: 45
                        transformOrigin: Item.Left
                    }

                }

                TextInput {
                    id: searchInput

                    x: 30
                    width: parent.width - 54
                    anchors.verticalCenter: parent.verticalCenter
                    clip: true
                    selectByMouse: true
                    color: pal.text
                    selectionColor: pal.accent
                    font.family: root.fontForWeight(Font.Normal, pal.fam)
                    font.pixelSize: 13
                    onTextChanged: gokkoSettingsHost.query = text
                }

                Text {
                    x: 30
                    anchors.verticalCenter: parent.verticalCenter
                    visible: searchInput.text === ""
                    text: I18n.tr("Search")
                    color: pal.text3
                    font.family: root.fontForWeight(Font.Normal, pal.fam)
                    font.pixelSize: 13
                }
                // clear button

                HyperionShape.StyleRect {
                    visible: searchInput.text !== ""
                    anchors.right: parent.right
                    anchors.rightMargin: 7
                    anchors.verticalCenter: parent.verticalCenter
                    width: 14
                    height: 14
                    radius: AuditTheme.Theme.designRadius(7, AuditTheme.Theme.cuts.small)
                    color: pal.text3

                    Text {
                        anchors.centerIn: parent
                        anchors.verticalCenterOffset: -0.5
                        text: "\u00D7"
                        color: pal.sidebar
                        font.family: Fonts.forWeight((true ? Font.Bold : Font.Normal), pal.fam)
                        font.pixelSize: 12
                        font.bold: true
                    }

                    MouseArea {
                        anchors.fill: parent
                        onClicked: searchInput.text = ""
                    }

                }

            }

            // account card (macOS: your name + picture at the top of the sidebar) → Users & Groups
            HyperionShape.StyleRect {
                id: acct

                readonly property int idx: {
                    for (var i = 0; i < gokkoSettingsHost.panes.length; i++) if (gokkoSettingsHost.panes[i].id === "users") {
                        return i;
                    }
                    return 0;
                }

                x: 10
                y: 90
                width: parent.width - 20
                height: 52
                radius: AuditTheme.Theme.designRadius(10, AuditTheme.Theme.cuts.small)
                visible: gokkoSettingsHost.query === ""
                color: gokkoSettingsHost.cur === idx ? (gokkoSettingsHost.active ? pal.accent : pal.selInactive) : (acctMa.containsMouse ? pal.hover : "transparent")

                Item {
                    id: acctPic

                    x: 6
                    anchors.verticalCenter: parent.verticalCenter
                    width: 38
                    height: 38

                    Item {
                        id: acctMask

                        anchors.fill: parent
                        visible: false
                        layer.enabled: true

                        HyperionShape.StyleRect {
                            anchors.fill: parent
                            radius: width / 2
                            color: "black"
                        }

                    }

                    HyperionShape.StyleRect {
                        anchors.fill: parent
                        radius: width / 2
                        color: pal.ctrl
                    }

                    Image {
                        anchors.fill: parent
                        source: "file://" + Quickshell.env("HOME") + "/.face"
                        sourceSize: Qt.size(96, 96)
                        fillMode: Image.PreserveAspectCrop
                        cache: false
                        layer.enabled: true

                        layer.effect: MultiEffect {
                            maskEnabled: true
                            maskSource: acctMask
                            maskThresholdMin: 0.5
                            maskSpreadAtMin: 1
                        }

                    }

                }

                Column {
                    x: 52
                    anchors.verticalCenter: parent.verticalCenter

                    Text {
                        text: root.userName
                        color: gokkoSettingsHost.cur === acct.idx && gokkoSettingsHost.active ? AuditTheme.Theme.onPrimary : pal.text
                        font.family: root.fontForWeight(Font.DemiBold, pal.fam)
                        font.pixelSize: 13
                        font.weight: Font.DemiBold
                    }

                    Text {
                        text: I18n.tr("Local Account")
                        color: gokkoSettingsHost.cur === acct.idx && gokkoSettingsHost.active ? AuditTheme.Theme.onPrimary : pal.text2
                        font.family: root.fontForWeight(Font.Normal, pal.fam)
                        font.pixelSize: 11
                    }

                }

                MouseArea {
                    id: acctMa

                    anchors.fill: parent
                    hoverEnabled: true
                    onClicked: gokkoSettingsHost.go(acct.idx)
                }

            }

            // pane list (scrolls; sections separated by a gap, like System Settings)
            // feather: the list dissolves at the top / bottom edge wherever more rows are hidden beyond it
            Item {
                id: navFeather

                readonly property real size: 26
                readonly property real topFade: Math.max(0, Math.min(1, navFlick.contentY / 18))
                readonly property real bottomFade: Math.max(0, Math.min(1, (navFlick.contentHeight - navFlick.height - navFlick.contentY) / 18))

                visible: false
                layer.enabled: true
                width: navFlick.width
                height: navFlick.height

                Rectangle {
                    anchors.fill: parent

                    gradient: Gradient {
                        GradientStop {
                            position: 0
                            color: Qt.rgba(0, 0, 0, 1 - navFeather.topFade)
                        }

                        GradientStop {
                            position: Math.min(0.49, navFeather.size / Math.max(1, navFeather.height))
                            color: "black"
                        }

                        GradientStop {
                            position: Math.max(0.51, 1 - navFeather.size / Math.max(1, navFeather.height))
                            color: "black"
                        }

                        GradientStop {
                            position: 1
                            color: Qt.rgba(0, 0, 0, 1 - navFeather.bottomFade)
                        }

                    }

                }

            }

            Flickable {
                id: navFlick

                layer.enabled: true
                x: 10
                y: acct.visible ? 150 : 92
                width: parent.width - 20
                height: parent.height - y - 8
                contentHeight: navCol.height
                clip: true
                boundsBehavior: Flickable.StopAtBounds

                Column {
                    id: navCol

                    width: parent.width
                    spacing: 2

                    Repeater {
                        model: gokkoSettingsHost.filtered

                        delegate: Item {
                            id: navItem

                            required property int modelData
                            required property int index
                            readonly property bool gap: index > 0 && gokkoSettingsHost.panes[gokkoSettingsHost.filtered[index - 1]].sec !== gokkoSettingsHost.panes[modelData].sec

                            width: parent.width
                            height: 34 + (gap ? 12 : 0)

                            HyperionShape.StyleRect {
                                id: navRow

                                readonly property int modelData: navItem.modelData
                                readonly property var p: gokkoSettingsHost.panes[modelData]
                                readonly property bool sel: gokkoSettingsHost.cur === modelData

                                y: navItem.gap ? 12 : 0
                                width: parent.width
                                height: 34
                                radius: AuditTheme.Theme.designRadius(8, AuditTheme.Theme.cuts.small)
                                color: sel ? (gokkoSettingsHost.active ? pal.accent : pal.selInactive) : (navMa.containsMouse ? pal.hover : "transparent")

                                SGlyph {
                                    controller: gokkoSettingsHost.controller
                                    fam: pal.fam
                                    x: 8
                                    anchors.verticalCenter: parent.verticalCenter
                                    kind: navRow.p.glyph || ""
                                    wg: navRow.p.wg || ""
                                    c1: navRow.p.c1
                                    c2: navRow.p.c2
                                }

                                Text {
                                    x: 42
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: I18n.tr(navRow.p.name)
                                    color: (navRow.sel && gokkoSettingsHost.active) ? AuditTheme.Theme.onPrimary : pal.text
                                    font.family: root.fontForWeight(Font.Normal, pal.fam)
                                    font.pixelSize: 14
                                }

                                MouseArea {
                                    id: navMa

                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: gokkoSettingsHost.go(navRow.modelData)
                                }

                            }

                        }

                    }

                    Text {
                        visible: gokkoSettingsHost.filtered.length === 0
                        width: parent.width
                        topPadding: 14
                        horizontalAlignment: Text.AlignHCenter
                        text: I18n.tr("No Results")
                        color: pal.text2
                        font.family: root.fontForWeight(Font.Normal, pal.fam)
                        font.pixelSize: 12
                    }

                }

                layer.effect: MultiEffect {
                    maskEnabled: true
                    maskSource: navFeather
                }

            }

        }

        // ───────── toolbar ─────────
        Item {
            id: header

            z: 6
            x: sidebar.x + sidebar.width + 1
            width: parent.width - sidebar.x - sidebar.width - 2
            height: 52

            // Liquid Glass pill behind the back / forward buttons
            MacParts.GlassSlab {
                id: navPill

                x: 8
                anchors.verticalCenter: parent.verticalCenter
                width: 66
                height: 36
                cornerR: 18
                glass: root.settingsGlass
                shaderUrl: root.glassShaderUrl
                dark: pal.dark
                baseColor: AuditTheme.Theme.surfaceContainerHigh
                thickness: 14 // same glass as the Control Center buttons
                strengthMul: 0.6
                liquid: root.glassLiquid
                rim: root.glassRim * 0.25
                grain: root.glassGrain
                tint: root.glassOpacity
                shadowAmt: 0
                flatInner: 1
                onFailed: root.glassState = "failed"

                // Control Center border: thin, brighter shade of the wallpaper colour, fading at top-right / bottom-left
                MacParts.CornerBorder {
                    z: 2
                    anchors.fill: parent
                    cornerR: 18
                    dark: pal.dark
                    tint: root.bar ? root.bar.menuBorderColor : AuditTheme.Theme.outlineVariant
                    amount: 1
                    lineW: 0.8
                }

            }

            Row {
                x: 14
                anchors.verticalCenter: parent.verticalCenter
                spacing: 2

                Repeater {
                    model: [{
                        "g": "\u2039",
                        "dir": -1
                    }, {
                        "g": "\u203A",
                        "dir": 1
                    }]

                    delegate: Item {
                        id: navBtn

                        required property var modelData
                        readonly property bool ok: modelData.dir < 0 ? gokkoSettingsHost.backStack.length > 0 : gokkoSettingsHost.fwdStack.length > 0

                        width: 26
                        height: 28

                        // hover: the same faint light as the Control Center pills
                        HyperionShape.StyleRect {
                            anchors.fill: parent
                            radius: AuditTheme.Theme.designRadius(13, AuditTheme.Theme.cuts.mid)
                            color: (navBtn.ok && navMa.containsMouse) ? (pal.dark ? Qt.rgba(1, 1, 1, 0.07) : Qt.rgba(1, 1, 1, 0.5)) : "transparent"

                            Behavior on color {
                                ColorAnimation {
                                    duration: 200
                                    easing.type: Easing.OutCubic
                                }

                            }

                        }

                        Text {
                            anchors.centerIn: parent
                            anchors.verticalCenterOffset: -2
                            text: navBtn.modelData.g
                            font.family: Fonts.forWeight(Font.Normal, pal.fam)
                            font.pixelSize: 28
                            color: navBtn.ok ? pal.text : pal.text3
                            opacity: navBtn.ok ? 1 : 0.5
                            scale: (navBtn.ok && navMa.pressed) ? 0.86 : 1

                            Behavior on scale {
                                NumberAnimation {
                                    duration: 230
                                    easing.type: Easing.OutBack
                                    easing.overshoot: 3.2
                                }

                            }

                        }

                        MouseArea {
                            id: navMa

                            anchors.fill: parent
                            hoverEnabled: true
                            enabled: navBtn.ok
                            onClicked: {
                                if (navBtn.modelData.dir < 0)
                                    gokkoSettingsHost.back();
                                else
                                    gokkoSettingsHost.forward();
                            }
                        }

                    }

                }

            }

            Text {
                x: 90
                anchors.verticalCenter: parent.verticalCenter
                text: I18n.tr(gokkoSettingsHost.currentPane.name)
                color: pal.text
                font.family: root.fontForWeight(Font.DemiBold, pal.fam)
                font.pixelSize: 15
                font.weight: Font.DemiBold
            }

        }

        // ───────── scrolling content ─────────
        // feather: the page scrolls all the way up under the toolbar; what slides under it melts away. Same feather as the
        // lyrics in the Player widget: one smooth alpha mask over the scroller (switched on as the page starts to scroll).
        Item {
            id: flickFeather

            readonly property real fp: Math.min(0.32, 46 / Math.max(1, height)) // feather depth: 46 px
            readonly property real amt: Math.max(0, Math.min(1, flick.contentY / 18))

            function a(base) {
                return 1 - amt * (1 - base);
            }

            visible: false
            layer.enabled: true
            width: flick.width
            height: flick.height

            Rectangle {
                anchors.fill: parent

                gradient: Gradient {
                    GradientStop {
                        position: 0
                        color: Qt.rgba(0, 0, 0, flickFeather.a(0))
                    }

                    GradientStop {
                        position: flickFeather.fp * 0.25
                        color: Qt.rgba(0, 0, 0, flickFeather.a(0.04))
                    }

                    GradientStop {
                        position: flickFeather.fp * 0.5
                        color: Qt.rgba(0, 0, 0, flickFeather.a(0.3))
                    }

                    GradientStop {
                        position: flickFeather.fp * 0.75
                        color: Qt.rgba(0, 0, 0, flickFeather.a(0.72))
                    }

                    GradientStop {
                        position: flickFeather.fp
                        color: "black"
                    }

                    GradientStop {
                        position: 1
                        color: "black"
                    }

                }

            }

        }

        Flickable {
            id: flick

            layer.enabled: true
            x: sidebar.x + sidebar.width + 1
            y: 1
            width: parent.width - sidebar.x - sidebar.width - 2
            height: parent.height - 2
            contentWidth: width
            contentHeight: paneLoader.height + 36 + 52
            clip: true
            boundsBehavior: Flickable.StopAtBounds
            flickableDirection: Flickable.VerticalFlick

            Loader {
                id: paneLoader

                // nothing of Settings stays built while the window is closed
                active: gokkoSettingsHost.visible
                x: 22
                y: 58
                width: flick.width - 44
                sourceComponent: ({
                    "wifi": paneWifi,
                    "bluetooth": paneBt,
                    "network": paneNetwork,
                    "battery": paneBattery,
                    "general": paneGeneral,
                    "appearance": paneAppearance,
                    "controlcenter": paneCC,
                    "dock": paneDesktopDock,
                    "displays": paneDisplays,
                    "menubar": paneMenuBar,
                    "wallpaper": paneWallpaper,
                    "launcher": paneLauncher,
                    "notifications": paneNotif,
                    "sound": paneSound,
                    "focus": paneFocus,
                    "widgets": paneWidgets,
                    "users": paneUsers,
                    "apps": paneApps,
                    "about": paneAbout
                })[gokkoSettingsHost.currentPane.id]
                onLoaded: fadeIn.restart()
            }

            layer.effect: MultiEffect {
                maskEnabled: true
                maskSource: flickFeather
            }

        }
        // thin overlay scrollbar

        HyperionShape.StyleRect {
            visible: flick.contentHeight > flick.height + 1
            x: frame.width - 8
            y: 52 + flick.visibleArea.yPosition * (flick.height - 52)
            width: 4
            height: Math.max(28, flick.visibleArea.heightRatio * (flick.height - 52))
            radius: AuditTheme.Theme.designRadius(2, AuditTheme.Theme.cuts.token)
            color: pal.text3
            opacity: flick.moving ? 1 : 0

            Behavior on opacity {
                NumberAnimation {
                    duration: 300
                }

            }

        }

    }

    // ── General ──
    Component {
        id: paneGeneral

        GeneralPage {
            controller: gokkoSettingsHost.controller
            palette: gokkoSettingsHost.currentPalette
            navigation: gokkoSettingsHost
        }

    }

    Component {
        id: paneLauncher

        LauncherPage {
            controller: gokkoSettingsHost.controller
            palette: gokkoSettingsHost.currentPalette
            navigation: gokkoSettingsHost
        }

    }

    // ── Menu Bar ──
    Component {
        id: paneMenuBar

        MenuBarPage {
            controller: gokkoSettingsHost.controller
            palette: gokkoSettingsHost.currentPalette
            navigation: gokkoSettingsHost
        }

    }

    // ── Dock ──
    Component {
        id: paneDock

        DockPage {
            controller: gokkoSettingsHost.controller
            palette: gokkoSettingsHost.currentPalette
            navigation: gokkoSettingsHost
        }

    }

    // ── Appearance ──
    Component {
        id: paneAppearance

        AppearancePage {
            controller: gokkoSettingsHost.controller
            palette: gokkoSettingsHost.currentPalette
            navigation: gokkoSettingsHost
        }

    }

    // ── Behavior ──
    Component {
        id: paneBehavior

        BehaviorPage {
            controller: gokkoSettingsHost.controller
            palette: gokkoSettingsHost.currentPalette
            navigation: gokkoSettingsHost
        }

    }

    // ── Applications ──
    Component {
        id: paneApps

        AppsPage {
            controller: gokkoSettingsHost.controller
            palette: gokkoSettingsHost.currentPalette
            navigation: gokkoSettingsHost
        }

    }

    // ── Wi-Fi ──
    Component {
        id: paneWifi

        WifiPage {
            controller: gokkoSettingsHost.controller
            palette: gokkoSettingsHost.currentPalette
            navigation: gokkoSettingsHost
        }

    }

    // ── Bluetooth ── (uses the Menu Bar's Bluetooth backend, so pairing, scanning and errors behave like the Control Center)
    Component {
        id: paneBt

        BtPage {
            controller: gokkoSettingsHost.controller
            palette: gokkoSettingsHost.currentPalette
            navigation: gokkoSettingsHost
        }

    }

    // ── Network ──
    Component {
        id: paneNetwork

        NetworkPage {
            controller: gokkoSettingsHost.controller
            palette: gokkoSettingsHost.currentPalette
            navigation: gokkoSettingsHost
        }

    }

    // ── Battery ──
    Component {
        id: paneBattery

        BatteryPage {
            controller: gokkoSettingsHost.controller
            palette: gokkoSettingsHost.currentPalette
            navigation: gokkoSettingsHost
        }

    }

    // ── Control Center ──
    Component {
        id: paneCC

        CCPage {
            controller: gokkoSettingsHost.controller
            palette: gokkoSettingsHost.currentPalette
            navigation: gokkoSettingsHost
        }

    }

    // ── Desktop & Dock = Dock + Dock Behavior ──
    Component {
        id: paneDesktopDock

        DesktopDockPage {
            controller: gokkoSettingsHost.controller
            palette: gokkoSettingsHost.currentPalette
            navigation: gokkoSettingsHost
        }

    }

    // ── Widgets ──
    Component {
        id: paneWidgets

        WidgetsPage {
            controller: gokkoSettingsHost.controller
            palette: gokkoSettingsHost.currentPalette
            navigation: gokkoSettingsHost
        }

    }

    // ── Displays ──
    Component {
        id: paneDisplays

        DisplaysPage {
            controller: gokkoSettingsHost.controller
            palette: gokkoSettingsHost.currentPalette
            navigation: gokkoSettingsHost
        }

    }

    // ── Notifications ──
    Component {
        id: paneNotif

        NotifPage {
            controller: gokkoSettingsHost.controller
            palette: gokkoSettingsHost.currentPalette
            navigation: gokkoSettingsHost
        }

    }

    // ── Sound ──
    Component {
        id: paneSound

        SoundPage {
            controller: gokkoSettingsHost.controller
            palette: gokkoSettingsHost.currentPalette
            navigation: gokkoSettingsHost
        }

    }

    // ── Focus ──
    Component {
        id: paneFocus

        FocusPage {
            controller: gokkoSettingsHost.controller
            palette: gokkoSettingsHost.currentPalette
            navigation: gokkoSettingsHost
        }

    }

    // ── Users & Groups ──
    Component {
        id: paneUsers

        UsersPage {
            controller: gokkoSettingsHost.controller
            palette: gokkoSettingsHost.currentPalette
            navigation: gokkoSettingsHost
        }

    }

    // ── Wallpaper ──
    // Ryoku owns wallpapers through Ryogami. No independent gallery,
    // selection state, or setter should run inside the hosted Gokko style.
    Component {
        id: paneWallpaper

        WallpaperPage {
            controller: gokkoSettingsHost.controller
            palette: gokkoSettingsHost.currentPalette
            navigation: gokkoSettingsHost
        }

    }

    Component {
        id: paneAbout

        AboutPage {
            controller: gokkoSettingsHost.controller
            palette: gokkoSettingsHost.currentPalette
            navigation: gokkoSettingsHost
        }

    }

}

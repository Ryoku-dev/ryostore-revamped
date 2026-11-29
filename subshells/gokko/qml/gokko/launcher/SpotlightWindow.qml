import gokko
import QtQuick
import shell.services as AuditTheme
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.UPower
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import Quickshell.Services.Notifications
import shell.barkit as BarKit
import "../lib/EmojiData.js" as EmojiData
import "../lib/I18n.js" as I18n
import "../lib/Fonts.js" as Fonts
import gokko as MacParts

    PanelWindow {
    readonly property var pal: controller.refPal
    readonly property var panelPal: controller.refPanelPal

        id: spotWin
        required property var controller
        required property var modelData
        readonly property var root: controller

Item {
    id: ui
    property string pop: ""
    property string armed: ""
    // Spotlight state
    property string spMode: "home"          // home | actions | apps
    property string spQuery: ""
    // TextInput changes instantly; only the result model is coalesced.
    property string spPaintQuery: ""
    Timer {
        id: spResultDebounce
        interval: 65
        repeat: false
        onTriggered: ui.spPaintQuery = ui.spQuery
    }
    function spHomeItemsMeasured(q) {
        var start = Date.now();
        var result = root.homeItems(q);
        var elapsed = Date.now() - start;
        if (elapsed >= 40)
            console.warn("[gokko-spotlight] slow query: " + elapsed + "ms");
        return result;
    }
    property string spHoverLabel: ""
    property int spSel: 0
    property var spExpanded: ({})
    property bool clipMenu: false           // the round "..." menu of the Clipboard panel
    property bool spCalm: false             // Spotlight was opened by the clipboard / emoji shortcut: plain fade, no springy pop
    property bool wasOpen: false
    property int visibilityRequest: 0
    property bool spReqCalm: false
    property int emCat: 0                   // emoji category tab (0 = recents)
    property bool spHover: false            // spSel was just changed by the pointer, so lists must not scroll to it
    readonly property int emCols: 12
    readonly property bool spFull: spMode === "apps" || spMode === "clip" || spMode === "emoji"
    property var spResults: spMode === "actions" ? root.actionItems(spPaintQuery)
                            : (spMode === "clip" ? root.clipFiltered(spQuery)
                            : (spMode === "emoji" ? root.emojiItems(spQuery, emCat)
                            : (spPaintQuery.trim() === "" ? [] : spHomeItemsMeasured(spPaintQuery))))

    function spSetMode(m) {
        spMode = m; spQuery = ""; spPaintQuery = ""; spResultDebounce.stop(); spHoverLabel = ""; spSel = 0; armed = ""; clipMenu = false;
        spInput.text = ""; appsInput.text = ""; clipInput.text = ""; emojiInput.text = "";
        if (m === "clip") root.clipRefresh();
        if (m === "emoji") emCat = root.emojiRecent.length > 0 ? 0 : 1;
        spFocusTimer.restart();
    }
    function spEscape() {
        if (clipMenu) clipMenu = false;
        else if (spQuery !== "") { spInput.text = ""; appsInput.text = ""; clipInput.text = ""; emojiInput.text = ""; spQuery = ""; }
        else if (spMode !== "home") spSetMode("home");
        else pop = "";
    }
    function spMove(d) {
        var n = spResults.length;
        if (n > 0) spSel = (Math.min(spSel, n - 1) + d + n) % n;
    }
    function spActivate(i) {
        var it = spResults[i];
        if (!it) return;
        if (it.confirm === true && armed !== it.title) { armed = it.title; return; }
        pop = "";
        if (it.run) it.run();
    }
    function spEnter() {
        if (spMode === "apps") {
            var r = root.searchApps(spQuery);
            if (r.length > 0) { pop = ""; root.launchApp(r[0]); }
        } else if (spMode === "emoji") {
            var em = spResults[Math.min(spSel, spResults.length - 1)];
            if (em) { pop = ""; root.emojiPick(em); }
        } else spActivate(Math.min(spSel, spResults.length - 1));
    }
    function spKey(ev) {
        var k = ev.key, n = spResults.length;
        if (k === Qt.Key_Escape) { spEscape(); ev.accepted = true; }
        else if (spMode === "emoji" && (k === Qt.Key_Left || k === Qt.Key_Right || k === Qt.Key_Up || k === Qt.Key_Down)) {
            var d = k === Qt.Key_Left ? -1 : (k === Qt.Key_Right ? 1 : (k === Qt.Key_Up ? -emCols : emCols));
            if (n > 0) spSel = Math.max(0, Math.min(n - 1, Math.min(spSel, n - 1) + d));
            ev.accepted = true;
        }
        else if (spMode === "emoji" && (k === Qt.Key_Tab || k === Qt.Key_Backtab)) {
            if (spQuery.trim() === "") { emCat = (emCat + (k === Qt.Key_Tab ? 1 : 9)) % 10; spSel = 0; }
            ev.accepted = true;
        }
        else if (k === Qt.Key_Down) { spMove(1); ev.accepted = true; }
        else if (k === Qt.Key_Up) { spMove(-1); ev.accepted = true; }
        else if (spMode === "clip" && k === Qt.Key_Delete) {
            if (n > 0) root.clipDelete(spResults[Math.min(spSel, n - 1)]);
            ev.accepted = true;
        }
        else if (k === Qt.Key_Return || k === Qt.Key_Enter) {
            if (spMode === "clip" && (ev.modifiers & Qt.ShiftModifier) && n > 0) {
                var it = spResults[Math.min(spSel, n - 1)];
                pop = "";
                root.clipPick(it, false);       // Shift+Return: copy only, don't paste
            } else spEnter();
            ev.accepted = true;
        }
    }
    function spToggleSection(name) {
        var o = {};
        for (var k in spExpanded) o[k] = spExpanded[k];
        o[name] = !o[name];
        spExpanded = o;
    }

    onPopChanged: {
        if (pop === "spot") {
            spSetMode("home");
            spExpanded = ({});
        } else if (wasOpen) {
            root.launcherQuery = "";
            if (root.launcherOpenRequested) root.launcherDismissed();
        }
        wasOpen = pop === "spot";
    }
    onSpQueryChanged: root.launcherQuery = spQuery
    function syncVisibility() {
        const request = ++visibilityRequest;
        const matches = root.launcherMonitor === "" ? Quickshell.screens[0] === spotWin.modelData
            : root.launcherMonitor === spotWin.modelData.name;
        if (!root.launcherOpenRequested || !matches) {
            pop = "";
            return;
        }
        if (pop === "spot")
            return;
        const reveal = function() {
            if (request === ui.visibilityRequest && root.launcherOpenRequested) {
                ui.pop = "spot";
                ui.spSetMode(root.spotWant);
            }
        };
        if (root.nativeBackdrop && root.liquidActive)
            niriSpotSnap.captureFrame(reveal);
        else
            reveal();
    }
    Component.onCompleted: Qt.callLater(syncVisibility)
    Connections {
        target: root
        function onLauncherOpenRequestedChanged() { ui.syncVisibility(); }
        function onLauncherMonitorChanged() { ui.syncVisibility(); }
        function onSpotRequestChanged() {
            if (!root.launcherOpenRequested) return;
            ui.spSetMode(root.spotWant);
        }
    }
}

        screen: modelData
        // The Gokko bar no longer owns a Spotlight surface; the independent launcher is the only instance that maps it.
        // The empty mask releases input while the close animation finishes.
        visible: true
        readonly property bool openish: (ui.pop === "spot" || spot.vis > 0)
        onOpenishChanged: {
            root.popCount += (openish ? 1 : -1);
            if (openish && root.nativeBackdrop)
                Qt.callLater(function () {
                    if (spotWin && spotWin.openish && spSrc && spBlur) {
                        spSrc.scheduleUpdate();
                        spBlur.scheduleUpdate();
                    }
                });
        }     // keeps the window-geometry poller running while Spotlight is open
        mask: Region { item: spotWin.openish ? spotRoot : spotNoInput }
        Item { id: spotNoInput; width: 0; height: 0 }
        anchors { left: true; right: true; top: true; bottom: true }
        color: "transparent"
        exclusionMode: ExclusionMode.Ignore

        WlrLayershell.namespace: "macspot"
        BackgroundEffect.blurRegion: Region {
            x: spot.x; y: spot.y
            width: 0 // no compositor blur bridge between Spotlight controls
            height: spot.height
            radius: 24
        }
        WlrLayershell.layer: WlrLayer.Top
        WlrLayershell.keyboardFocus: ui.pop === "spot" ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None

        Item {
            id: spotRoot
            anchors.fill: parent

            // Niri Spotlight is a DIFFERENT PanelWindow from the main bar.
            // Its glass source must belong to this window's scene graph.
            // Capture the output before opening and freeze it while open,
            // so Spotlight never captures/refractions its own controls.
            OutputSnapshot {
                id: niriSpotSnap
                anchors.fill: parent
                opacity: 0
                captureSource: root.liquidActive && root.nativeBackdrop
                    ? spotWin.screen : null
                function grab() {
                    if (captureSource !== null && typeof captureFrame === "function")
                        captureFrame();
                }
                onHasContentChanged: if (root.nativeBackdrop)
                    console.log("[gokko-niri] Spotlight capture:", hasContent)
            }

            Loader {
                id: spotBackdrop
                // Keep the Hyprland backdrop; Niri now has an independent
                // output capture in this same Spotlight window.
                active: root.liquidActive && !(root.nativeBackdrop)          // stays loaded (warm) so the window opens on ready-made frames
                sourceComponent: Backdrop {
                    controller: spotWin.controller
                    modelData: spotWin.modelData
                    outputSnapshot: niriSpotSnap
                    panelsVisible: spotWin.openish
                }
                onLoaded: { item.hostShown = Qt.binding(function () { return !root.gaming; });
                            item.region = Qt.binding(function () { return Qt.rect(spot.x - 128, spot.y - 128, spot.width + 256, spot.height + 256); }); }
            }

            // a clipboard entry being dragged out of Spotlight
            Item {
                id: clipGhost
                z: 50
                property var en: null
                property real px: 0
                property real py: 0
                property real zoom: 1
                property real wob: 0
                property real homeX: 0
                property real homeY: 0
                visible: en !== null
                width: 220; height: en && en.kind === "image" ? 150 : 64
                x: px - width / 2; y: py - height / 2
                scale: zoom; rotation: wob
                function start(e) { en = e; zoom = 1.06; opacity = 1; homeX = px; homeY = py; wiggleClip.restart(); }
                function drop(out) {
                    wiggleClip.stop();
                    if (out) { clipLaunch.restart(); }
                    else { clipBack.restart(); }
                }
                BarKit.StyleRect {
                    anchors.fill: parent; radius: AuditTheme.Theme.designRadius(14, AuditTheme.Theme.cuts.mid)
                    color: AuditTheme.Theme.surfaceContainer
                    border.width: 1; border.color: AuditTheme.Theme.outlineVariant
                }
                Image {
                    visible: clipGhost.en && clipGhost.en.kind === "image"
                    anchors.fill: parent; anchors.margins: 6
                    source: clipGhost.en && clipGhost.en.thumb ? clipGhost.en.thumb : ""
                    fillMode: Image.PreserveAspectCrop; asynchronous: true
                }
                Text {
                    visible: !(clipGhost.en && clipGhost.en.kind === "image")
                    anchors.fill: parent; anchors.margins: 12
                    text: clipGhost.en ? clipGhost.en.text : ""
                    wrapMode: Text.Wrap; elide: Text.ElideRight; maximumLineCount: 2
                    color: AuditTheme.Theme.onSurface; font.family: root.fontForWeight(Font.Normal, root.fontFamily); font.pixelSize: 13
                }
                SequentialAnimation {
                    id: wiggleClip; loops: Animation.Infinite
                    NumberAnimation { target: clipGhost; property: "wob"; to: 3; duration: 90; easing.type: Easing.InOutSine }
                    NumberAnimation { target: clipGhost; property: "wob"; to: -3; duration: 180; easing.type: Easing.InOutSine }
                    NumberAnimation { target: clipGhost; property: "wob"; to: 0; duration: 90; easing.type: Easing.InOutSine }
                }
                SequentialAnimation {
                    id: clipLaunch
                    ParallelAnimation {
                        NumberAnimation { target: clipGhost; property: "zoom"; to: 2.2; duration: 460; easing.type: Easing.OutQuint }
                        NumberAnimation { target: clipGhost; property: "opacity"; to: 0; duration: 460; easing.type: Easing.OutCubic }
                        NumberAnimation { target: clipGhost; property: "wob"; to: 0; duration: 200 }
                    }
                    ScriptAction { script: { var e = clipGhost.en; clipGhost.en = null; ui.pop = ""; if (e) root.clipOpen(e); } }
                }
                SequentialAnimation {
                    id: clipBack
                    ParallelAnimation {
                        NumberAnimation { target: clipGhost; property: "px"; to: clipGhost.homeX; duration: 380; easing.type: Easing.OutQuint }
                        NumberAnimation { target: clipGhost; property: "py"; to: clipGhost.homeY; duration: 380; easing.type: Easing.OutQuint }
                        NumberAnimation { target: clipGhost; property: "wob"; to: 0; duration: 200 }
                        NumberAnimation { target: clipGhost; property: "opacity"; to: 0; duration: 380; easing.type: Easing.InCubic }
                    }
                    ScriptAction { script: clipGhost.en = null }
                }
            }

            // click outside Spotlight closes it
            MouseArea {
                anchors.fill: parent
                acceptedButtons: Qt.AllButtons
                onPressed: ui.pop = ""
            }

            // Backdrop capture + blur for Spotlight's glass. Deliberately NOT inside `spot`: as children they inherited
            // spot's opacity while it faded, so the glass refracted a half-transparent backdrop and turned into a milky
            // blob mid-fade (the fade looked broken). Out here they always produce the real backdrop.
            ShaderEffectSource {
                id: spSrc
                // Cross-window ShaderEffectSource from the menu bar is unreliable.
                // This source now stays inside the same spotlight PanelWindow.
                sourceItem: (root.nativeBackdrop)
                    ? (niriSpotSnap.hasContent ? niriSpotSnap : null)
                    : spotBackdrop.item
                hideSource: true
                // Niri screen capture is already frozen while the picker is
                // open. Prevent render-thread work on every text edit.
                live: !(root.nativeBackdrop) && spotWin.openish
                visible: false
                sourceRect: Qt.rect(spot.x - 128, spot.y - 128, spot.width + 256, 684)
            }
            MultiEffect {
                id: spBlurFx
                source: spSrc
                width: spSrc.sourceRect.width; height: spSrc.sourceRect.height
                blurEnabled: true
                blurMax: 6
                blur: Math.min(1.0, (spg.blur * spg.blurMul) * 1.4 / 6.0)
                autoPaddingEnabled: false
                visible: false
            }
            // real Gaussian pre-blur of the backdrop (Qt MultiEffect): the glass shader refracts THIS texture,
            // so there are no sampled copies of the background any more
            ShaderEffectSource {
                id: spBlur
                sourceItem: spBlurFx
                live: !(root.nativeBackdrop) && spotWin.openish
                visible: false
            }
            MultiEffect {
                id: spBlur2Fx
                source: spBlur
                width: spSrc.sourceRect.width; height: spSrc.sourceRect.height
                blurEnabled: true
                blurMax: 64
                blur: Math.max(0.0, Math.min(1.0, (spg.blur * spg.blurMul) * 1.4 / 64.0 - 1.0))
                autoPaddingEnabled: false
                visible: false
            }
            // second Gaussian pass: stacks on the first one so Spotlight can blur past a single pass's 64 px limit
            ShaderEffectSource {
                id: spBlur2
                sourceItem: spBlur2Fx
                live: spotWin.openish
                visible: false
            }
            GlassCtx { controller: spotWin.controller;
                id: spg
                src: spBlur2
                srcRect: spSrc.sourceRect
                frame: spotRoot
                // If Niri has no frame yet, use GGlass's honest fallback
                // rather than feeding an empty shader pipeline.
                liquid: root.liquidActive && (!(root.nativeBackdrop)
                    || niriSpotSnap.hasContent)
                shaderUrl: root.glassShaderUrl
                dark: root.panelDarkMode
                // Niri previously forced 0.86+ opaque tint, hiding the image entirely.
                tint: root.nativeBackdrop ? Math.min(0.42, root.glassOpacity * 0.70) : root.glassOpacity
                strength: root.glassLiquid               // full refraction, like the Dock / Control Center
                rim: root.glassRim                       // same wallpaper-coloured rim + border line as the top-bar menus
                rimTint: 1
                ringW: 0.9
                whiteEdge: false
                grain: root.glassGrain
                blur: 15                                // Spotlight has its own blur: it ignores the global blur slider
                blurMul: root.nativeBackdrop ? 2.25 : 10.0
                // Niri: preserve actual wallpaper detail in the search pill.
                debug: root.glassDebug
                onFailed: root.glassFailed()
            }

            // ═════════ Spotlight (Liquid Glass) ═════════
            Item {
                id: spot
                z: 10
                width: 640
                readonly property var curPanel: ui.spMode === "apps" ? appsPanel : (ui.spMode === "clip" ? clipPanel : emojiPanel)
                height: ui.spFull ? curPanel.height : (resPanel.visible ? resPanel.y + resPanel.height : spRow.height)
                x: Math.round((spotRoot.width - width) / 2)
                // the search pill sits a little above the vertical centre of the screen (0.4 of the height; 0.5 = dead centre); the Applications panel centres itself instead
                y: Math.round(spotRoot.height * 0.4 - (ui.spFull ? curPanel.height / 2 : 24))
                Behavior on y { enabled: spot.vis > 0.99; NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }
                // opens with a springy pop; dismiss: quick fade + shrink
                property real vis: 0
                opacity: vis
                visible: vis > 0.001
                scale: ui.spCalm ? 0.98 : 0.94
                transformOrigin: Item.Center
                states: State {
                    name: "open"
                    when: ui.pop === "spot"
                    PropertyChanges { target: spot; vis: 1; scale: 1 }
                }
                transitions: [
                    Transition {
                        from: ""; to: "open"
                        ParallelAnimation {
                            NumberAnimation { property: "vis"; duration: 260; easing.type: Easing.OutCubic }
                            NumberAnimation { property: "scale"; duration: ui.spCalm ? 240 : 300; easing.type: Easing.OutQuint }
                        }
                    },
                    Transition {
                        from: "open"; to: ""
                        ParallelAnimation {
                            NumberAnimation { property: "vis"; duration: 190; easing.type: Easing.OutCubic }
                            NumberAnimation { property: "scale"; to: 0.95; duration: 190; easing.type: Easing.OutCubic }
                        }
                    }
                ]

                Timer { id: spHoverClear; interval: 350; onTriggered: ui.spHoverLabel = "" }
                Timer {
                    id: spLagWatch
                    interval: 100
                    repeat: true
                    running: spotWin.openish
                    property double previousBeat: 0
                    onRunningChanged: previousBeat = 0
                    onTriggered: {
                        var now = Date.now();
                        if (previousBeat > 0 && now - previousBeat > 450)
                            console.warn("[gokko-spotlight] UI event-loop stall: "
                                + (now - previousBeat) + "ms mode=" + ui.spMode);
                        previousBeat = now;
                    }
                }
                Timer {
                    id: spFocusTimer
                    interval: 60
                    onTriggered: (ui.spMode === "apps" ? appsInput : (ui.spMode === "clip" ? clipInput : (ui.spMode === "emoji" ? emojiInput : spInput))).forceActiveFocus()
                }

                // ── search pill + the five round buttons ──
                Row {
                    id: spRow
                    spacing: 12
                    opacity: !ui.spFull ? 1 : 0
                    visible: opacity > 0
                    Behavior on opacity { NumberAnimation { duration: 150; easing.type: Easing.OutCubic } }

                    Item {
                        id: spPill
                        width: spot.width - 5 * 60
                        height: 48
                        GGlass { controller: spotWin.controller; anchors.fill: parent; gx: spg; cornerR: 24; thickness: 22; strengthMul: 1.0; shadowAmt: 0.08 }
                        HoverHandler { id: pillHover }
                        ContourGlow { controller: spotWin.controller; cornerR: 24; hovered: pillHover.hovered; at: pillHover.point.position; glowColor: root.panelDarkMode ? "white" : root.accent }
                        MacParts.MenuBorder { amount: 0.5; anchors.fill: parent; cornerR: 24; dark: root.panelDarkMode; tint: root.menuBorderColor }
                        Glyph { controller: spotWin.controller;
                            x: 18; anchors.verticalCenter: parent.verticalCenter
                            width: 18; height: 18
                            kind: "search"; color: panelPal.fg2
                        }
                        // placeholder: blur-morphs between "Spotlight Search" and the hovered button's name
                        MacParts.MorphText {
                            x: spInput.x + 3
                            width: spInput.width
                            anchors.verticalCenter: parent.verticalCenter
                            visible: spInput.text === ""
                            animateWidth: false
                            duration: 460
                            blurMax: 48
                            text: ui.spHoverLabel !== "" ? ui.spHoverLabel : I18n.tr("Spotlight Search")
                            color: panelPal.fg2
                            font.family: root.fontForWeight(Font.Normal, panelPal.fam); font.pixelSize: 17
                            elide: Text.ElideRight
                        }
                        TextInput {
                            id: spInput
                            x: 46
                            width: parent.width - 46 - 18
                            anchors.verticalCenter: parent.verticalCenter
                            clip: true
                            color: panelPal.fg
                            selectionColor: root.accent
                            selectedTextColor: AuditTheme.Theme.onPrimary
                            font.family: root.fontForWeight(Font.Normal, panelPal.fam); font.pixelSize: 17
                            horizontalAlignment: /[\u0590-\u08ff]/.test(text) ? Text.AlignRight : Text.AlignLeft
                            onTextChanged: { if (!ui.spFull) { ui.spQuery = text; ui.spSel = 0; ui.armed = ""; if (text === "") { ui.spPaintQuery = ""; spResultDebounce.stop(); } else spResultDebounce.restart(); if (/^(file|find)\s+/i.test(text)) root.updateFileSearch(text.replace(/^(file|find)\s+/i, "").trim()); } }
                            Keys.onPressed: event => ui.spKey(event)
                        }
                    }
                    Repeater {
                        model: [
                            { k: "appstore", id: "apps", label: I18n.tr("Apps") }, { k: "folder", id: "files", label: I18n.tr("Files") },
                            { k: "layers", id: "actions", label: I18n.tr("Actions") }, { k: "clipboard", id: "clip", label: I18n.tr("Clipboard") }, { k: "smile", id: "emoji", label: I18n.tr("Emoji") }
                        ]
                        delegate: CCBtn { controller: spotWin.controller;
                            required property var modelData
                            t: pal; gx: spg
                            d: 48
                            matchMenuBorder: true
                            bounce: true
                            shadow: 0.18
                            kind: modelData.k
                            on: ui.spMode === modelData.id
                            HoverHandler {
                                id: btnHover
                                // crossing the gap to the next button must not flash "Spotlight Search": only go back
                                // to it once the pointer has been off every button for 0.35 s
                                onHoveredChanged: {
                                    if (hovered) { spHoverClear.stop(); ui.spHoverLabel = modelData.label; }
                                    else if (ui.spHoverLabel === modelData.label) spHoverClear.restart();
                                }
                            }
                            ContourGlow { controller: spotWin.controller; cornerR: 24; hovered: btnHover.hovered; at: btnHover.point.position; glowColor: root.panelDarkMode ? "white" : root.accent }
                            onClicked: {
                                if (modelData.id === "apps") ui.spSetMode(ui.spMode === "apps" ? "home" : "apps");
                                else if (modelData.id === "actions") ui.spSetMode(ui.spMode === "actions" ? "home" : "actions");
                                else if (modelData.id === "files") { ui.pop = ""; root.sh("dolphin \"$HOME\""); }
                                else if (modelData.id === "clip") ui.spSetMode(ui.spMode === "clip" ? "home" : "clip");
                                else ui.spSetMode(ui.spMode === "emoji" ? "home" : "emoji");
                            }
                        }
                    }
                }

                // ── results under the pill ──
                Item {
                    id: resPanel
                    y: spRow.height + 10
                    width: spot.width
                    readonly property var items: ui.spFull ? [] : ui.spResults      // clipboard / emoji / apps have their own panels
                    property int keep: 1                         // last non-empty row count, so the panel shrinks while it fades out
                    onItemsChanged: if (items.length > 0) keep = items.length
                    readonly property int selIdx: Math.max(0, Math.min(ui.spSel, items.length - 1))
                    opacity: (!ui.spFull && items.length > 0) ? 1 : 0
                    visible: opacity > 0
                    Behavior on opacity { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                    height: (items.length > 0 ? items.length : keep) * 46 + 16
                    Behavior on height { NumberAnimation { duration: 320; easing.type: Easing.OutQuint } }
                    GGlass { controller: spotWin.controller; anchors.fill: parent; gx: spg; cornerR: 26; thickness: 26; strengthMul: 1.0; shadowAmt: 0.10 }
                    MacParts.MenuBorder { amount: 0.5; anchors.fill: parent; cornerR: 26; dark: root.panelDarkMode; tint: root.menuBorderColor }
                    Item {
                        x: 8; y: 8
                        width: parent.width - 16
                        height: parent.height - 16
                        clip: true
                        BarKit.StyleRect {
                            y: resPanel.selIdx * 46
                            width: parent.width; height: 46; radius: AuditTheme.Theme.designRadius(16, AuditTheme.Theme.cuts.mid)
                            color: (resPanel.items[resPanel.selIdx] && resPanel.items[resPanel.selIdx].confirm === true
                                    && ui.armed === resPanel.items[resPanel.selIdx].title) ? AuditTheme.Theme.error : root.accent
                            Behavior on y { NumberAnimation { duration: 140; easing.type: Easing.OutCubic } }
                            Behavior on color { ColorAnimation { duration: 120 } }
                        }
                    Column {
                        width: parent.width
                        Repeater {
                            model: resPanel.items
                            delegate: Item {
                                id: rr
                                required property var modelData
                                required property int index
                                readonly property string ico: (modelData && modelData.icon) ? String(modelData.icon) : ""
                                readonly property bool sel: index === Math.min(ui.spSel, resPanel.items.length - 1)
                                readonly property bool armedNow: modelData.confirm === true && ui.armed === modelData.title
                                width: parent.width
                                height: 46
                                Item {
                                    x: 12
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: 30; height: 30
                                    Image {
                                        visible: rr.ico !== ""
                                        anchors.fill: parent
                                        source: rr.ico
                                        sourceSize: Qt.size(64, 64)
                                        fillMode: Image.PreserveAspectFit
                                        asynchronous: true
                                        smooth: true
                                    }
                                    Glyph { controller: spotWin.controller;
                                        visible: rr.ico === ""
                                        anchors.centerIn: parent
                                        width: 20; height: 20
                                        kind: (rr.modelData && rr.modelData.glyph) ? rr.modelData.glyph : ""
                                        color: rr.sel ? AuditTheme.Theme.onPrimary : panelPal.fg
                                    }
                                }
                                Text {
                                    x: 54
                                    anchors.verticalCenter: parent.verticalCenter
                                    width: parent.width - 54 - 140
                                    elide: Text.ElideRight
                                    text: rr.armedNow ? I18n.tr("Press Return again to confirm") : (rr.modelData ? rr.modelData.title : "")
                                    color: rr.sel ? AuditTheme.Theme.onPrimary : panelPal.fg
                                    font.family: root.fontForWeight(Font.Normal, panelPal.fam); font.pixelSize: 14
                                }
                                Text {
                                    anchors.right: parent.right
                                    anchors.rightMargin: 16
                                    anchors.verticalCenter: parent.verticalCenter
                                    text: rr.modelData ? rr.modelData.sub : ""
                                    color: rr.sel ? AuditTheme.Theme.onPrimary : panelPal.fg2
                                    font.family: root.fontForWeight(Font.Normal, panelPal.fam); font.pixelSize: 12
                                }
                                MouseArea {
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onEntered: ui.spSel = rr.index
                                    onClicked: ui.spActivate(rr.index)
                                }
                            }
                        }
                    }
                    }
                }

                // ── Clipboard history panel (macOS Tahoe style) ──
                Item {
                    id: clipPanel
                    opacity: ui.spMode === "clip" ? 1 : 0
                    visible: opacity > 0
                    scale: ui.spMode === "clip" ? 1 : 0.96
                    transformOrigin: Item.Top
                    Behavior on opacity { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                    Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                    width: spot.width
                    readonly property var items: ui.spMode === "clip" ? ui.spResults : []
                    readonly property int rowH: 56
                    readonly property int shown: Math.min(items.length, 7)
                    readonly property string emptyTitle: root.clipState === "missing" ? "Clipboard history isn't set up"
                        : (!root.clipHistory ? "Clipboard history is off"
                        : (root.clipLoading && root.clipEntries.length === 0 ? "Loading\u2026"
                        : (ui.spQuery.trim() !== "" ? "No Results" : "Nothing copied yet")))
                    readonly property string emptySub: root.clipState === "missing" ? "Install cliphist and wl-clipboard, then open this tab again"
                        : (!root.clipHistory ? "Turn it on in System Settings \u2192 Menu Bar"
                        : (ui.spQuery.trim() === "" && !root.clipLoading ? "Copy some text or an image and it will show up here" : ""))
                    height: 64 + (items.length > 0 ? shown * rowH + 14 : 118)
                    Behavior on height { NumberAnimation { duration: 220; easing.type: Easing.OutCubic } }
                    GGlass { controller: spotWin.controller; anchors.fill: parent; gx: spg; cornerR: 32; thickness: 34; strengthMul: 1.0; shadowAmt: 0.22 }
                    MacParts.MenuBorder { amount: 0.5; anchors.fill: parent; cornerR: 32; dark: root.panelDarkMode; tint: root.menuBorderColor }

                    Item {
                        id: clipHeader
                        x: 20
                        width: parent.width - 40
                        height: 64
                        BarKit.StyleRect {
                            id: clipChip
                            anchors.verticalCenter: parent.verticalCenter
                            width: 34; height: 34; radius: AuditTheme.Theme.designRadius(10, AuditTheme.Theme.cuts.small)
                            color: root.accent
                            Glyph { controller: spotWin.controller; anchors.centerIn: parent; width: 20; height: 20; kind: "clipboard"; color: AuditTheme.Theme.onPrimary }
                        }
                        Text {
                            id: clipLabel
                            x: 46
                            anchors.verticalCenter: parent.verticalCenter
                            text: I18n.tr("Clipboard")
                            color: panelPal.fg
                            font.family: root.fontForWeight(Font.Medium, panelPal.fam); font.pixelSize: 24; font.weight: Font.Medium
                        }
                        TextInput {
                            id: clipInput
                            x: clipLabel.x + clipLabel.width + 14
                            width: parent.width - x - 48
                            anchors.verticalCenter: parent.verticalCenter
                            clip: true
                            color: panelPal.fg
                            selectionColor: root.accent
                            selectedTextColor: AuditTheme.Theme.onPrimary
                            font.family: root.fontForWeight(Font.Normal, panelPal.fam); font.pixelSize: 24
                            onTextChanged: { if (ui.spMode === "clip") { ui.spQuery = text; ui.spSel = 0; } }
                            Keys.onPressed: event => ui.spKey(event)
                        }
                        CCBtn { controller: spotWin.controller;
                            t: pal; gx: spg
                            d: 34
                            bounce: true
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            kind: "dots"
                            on: ui.clipMenu
                            onClicked: ui.clipMenu = !ui.clipMenu
                        }
                    }

                    ListView {
                        id: clipListView
                        x: 8; y: 64
                        width: parent.width - 16
                        height: clipPanel.shown * clipPanel.rowH
                        visible: clipPanel.items.length > 0
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        model: clipPanel.items
                        Connections {
                            target: ui
                            function onSpSelChanged() {
                                if (ui.spHover) { ui.spHover = false; return; }
                                if (ui.spMode === "clip" && clipPanel.items.length > 0)
                                    clipListView.positionViewAtIndex(Math.min(ui.spSel, clipPanel.items.length - 1), ListView.Contain);
                            }
                        }
                        delegate: Item {
                            id: cr
                            required property var modelData
                            required property int index
                            readonly property bool sel: index === Math.min(ui.spSel, clipPanel.items.length - 1)
                            width: ListView.view.width
                            height: clipPanel.rowH
                            BarKit.StyleRect {
                                anchors.fill: parent
                                anchors.topMargin: 2; anchors.bottomMargin: 2
                                radius: AuditTheme.Theme.designRadius(16, AuditTheme.Theme.cuts.mid)
                                color: root.accent
                                opacity: cr.sel ? 1 : 0
                                Behavior on opacity { NumberAnimation { duration: 90 } }
                            }
                            Item {
                                x: 14
                                anchors.verticalCenter: parent.verticalCenter
                                width: 36; height: 36
                                BarKit.StyleRect {
                                    visible: cr.modelData.kind === "text" || cr.modelData.kind === "url"
                                    anchors.fill: parent
                                    radius: AuditTheme.Theme.designRadius(10, AuditTheme.Theme.cuts.small)
                                    color: cr.sel ? Qt.rgba(1, 1, 1, 0.22) : (root.panelDarkMode ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(0, 0, 0, 0.06))
                                    Glyph { controller: spotWin.controller;
                                        anchors.centerIn: parent
                                        width: 20; height: 20
                                        kind: cr.modelData.kind === "url" ? "link" : "doc"
                                        color: cr.sel ? AuditTheme.Theme.onPrimary : panelPal.fg2
                                    }
                                }
                                BarKit.StyleRect {
                                    visible: cr.modelData.kind === "color"
                                    anchors.fill: parent
                                    radius: AuditTheme.Theme.designRadius(10, AuditTheme.Theme.cuts.small)
                                    color: cr.modelData.kind === "color" ? cr.modelData.color : "transparent"
                                    border.width: 1; border.color: Qt.rgba(0, 0, 0, 0.25)
                                }
                                Item {
                                    visible: cr.modelData.kind === "image"
                                    anchors.fill: parent
                                    BarKit.StyleRect { anchors.fill: parent; radius: AuditTheme.Theme.designRadius(10, AuditTheme.Theme.cuts.small); color: root.panelDarkMode ? Qt.rgba(1, 1, 1, 0.10) : Qt.rgba(0, 0, 0, 0.06) }
                                    Image {
                                        anchors.fill: parent
                                        source: cr.modelData.kind === "image" ? cr.modelData.thumb : ""
                                        sourceSize: Qt.size(72, 72)
                                        fillMode: Image.PreserveAspectCrop
                                        asynchronous: true
                                        layer.enabled: true
                                        layer.effect: MultiEffect {
                                            maskEnabled: true
                                            maskSource: thMask
                                            maskThresholdMin: 0.5
                                            maskSpreadAtMin: 1.0
                                        }
                                    }
                                    Item {
                                        id: thMask
                                        anchors.fill: parent
                                        visible: false
                                        layer.enabled: true
                                        BarKit.StyleRect { anchors.fill: parent; radius: AuditTheme.Theme.designRadius(10, AuditTheme.Theme.cuts.small); color: "black" }
                                    }
                                }
                            }
                            Text {
                                x: 62; y: 9
                                width: parent.width - 62 - 56
                                elide: Text.ElideRight
                                text: cr.modelData ? cr.modelData.title : ""
                                color: cr.sel ? AuditTheme.Theme.onPrimary : panelPal.fg
                                font.family: root.fontForWeight(Font.Normal, panelPal.fam); font.pixelSize: 14
                            }
                            Text {
                                x: 62; y: 31
                                width: parent.width - 62 - 56
                                elide: Text.ElideRight
                                text: cr.modelData ? cr.modelData.sub : ""
                                color: cr.sel ? AuditTheme.Theme.onPrimary : panelPal.fg2
                                font.family: root.fontForWeight(Font.Normal, panelPal.fam); font.pixelSize: 12
                            }
                            Glyph { controller: spotWin.controller;
                                visible: cr.sel
                                anchors.right: parent.right
                                anchors.rightMargin: 18
                                anchors.verticalCenter: parent.verticalCenter
                                width: 18; height: 18
                                kind: "return"; color: AuditTheme.Theme.onPrimary
                            }
                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                property point press: Qt.point(0, 0)
                                property bool dragged: false
                                onEntered: { if (ui.spSel !== cr.index) { ui.spHover = true; ui.spSel = cr.index; } }
                                onPressed: mouse => { press = mapToItem(spotRoot, mouse.x, mouse.y); dragged = false; }
                                onPositionChanged: mouse => {
                                    if (!pressed) return;
                                    var p = mapToItem(spotRoot, mouse.x, mouse.y);
                                    if (!dragged && Math.abs(p.x - press.x) + Math.abs(p.y - press.y) > 14) { dragged = true; clipGhost.start(cr.modelData); }
                                    if (dragged) { clipGhost.px = p.x; clipGhost.py = p.y; }
                                }
                                onReleased: mouse => {
                                    if (!dragged) return;
                                    var p = mapToItem(spotRoot, mouse.x, mouse.y);
                                    // outside Spotlight = on the desktop → open it; inside → it flies back
                                    var out = p.x < spot.x || p.x > spot.x + spot.width || p.y < spot.y || p.y > spot.y + spot.height;
                                    clipGhost.drop(out);
                                }
                                onClicked: if (!dragged) ui.spActivate(cr.index)
                            }
                        }
                    }

                    Column {
                        visible: clipPanel.items.length === 0
                        x: 20; y: 64
                        width: parent.width - 40
                        height: 118
                        spacing: 6
                        topPadding: 30
                        Text {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            text: clipPanel.emptyTitle
                            color: panelPal.fg
                            font.family: root.fontForWeight(Font.Medium, panelPal.fam); font.pixelSize: 15; font.weight: Font.Medium
                        }
                        Text {
                            width: parent.width
                            horizontalAlignment: Text.AlignHCenter
                            wrapMode: Text.WordWrap
                            text: clipPanel.emptySub
                            color: panelPal.fg2
                            font.family: root.fontForWeight(Font.Normal, panelPal.fam); font.pixelSize: 12
                        }
                    }

                    // the round "..." menu
                    MouseArea { anchors.fill: parent; z: 4; visible: ui.clipMenu; onClicked: ui.clipMenu = false }
                    Item {
                        id: clipMenuPop
                        z: 5
                        visible: ui.clipMenu
                        x: parent.width - width - 20
                        y: 58
                        width: 250
                        height: 3 * 40 + 12
                        GGlass { controller: spotWin.controller; anchors.fill: parent; gx: spg; cornerR: 20; thickness: 26; strengthMul: 1.0; shadowAmt: 0.26 }
                        MacParts.MenuBorder { amount: 0.5; anchors.fill: parent; cornerR: 20; dark: root.panelDarkMode; tint: root.menuBorderColor }
                        Column {
                            x: 6; y: 6
                            width: parent.width - 12
                            Repeater {
                                model: ["auto", "del", "clear"]
                                delegate: Item {
                                    id: cm
                                    required property string modelData
                                    width: parent.width; height: 40
                                    readonly property bool armedNow: modelData === "clear" && ui.armed === "clipclear"
                                    BarKit.StyleRect {
                                        anchors.fill: parent
                                        radius: AuditTheme.Theme.designRadius(14, AuditTheme.Theme.cuts.mid)
                                        color: cm.armedNow ? AuditTheme.Theme.error : root.accent
                                        opacity: cmMa.containsMouse ? 1 : 0
                                    }
                                    Glyph { controller: spotWin.controller;
                                        visible: cm.modelData === "auto" && root.clipAutoPaste
                                        x: 12; anchors.verticalCenter: parent.verticalCenter
                                        width: 16; height: 16
                                        kind: "check"; color: cmMa.containsMouse ? AuditTheme.Theme.onPrimary : panelPal.fg
                                    }
                                    Text {
                                        x: 38
                                        anchors.verticalCenter: parent.verticalCenter
                                        text: cm.modelData === "auto" ? I18n.tr("Paste Automatically")
                                              : (cm.modelData === "del" ? "Delete Selected"
                                              : (cm.armedNow ? "Click again to confirm" : "Clear History"))
                                        color: cmMa.containsMouse ? AuditTheme.Theme.onPrimary : ((cm.modelData === "clear") ? AuditTheme.Theme.error : panelPal.fg)
                                        font.family: root.fontForWeight(Font.Normal, panelPal.fam); font.pixelSize: 14
                                    }
                                    MouseArea {
                                        id: cmMa
                                        anchors.fill: parent
                                        hoverEnabled: true
                                        onClicked: {
                                            if (cm.modelData === "auto") root.clipAutoPaste = !root.clipAutoPaste;
                                            else if (cm.modelData === "del") {
                                                var n = clipPanel.items.length;
                                                if (n > 0) root.clipDelete(clipPanel.items[Math.min(ui.spSel, n - 1)]);
                                                ui.clipMenu = false;
                                            } else {
                                                if (ui.armed === "clipclear") { ui.armed = ""; root.clipClear(); ui.clipMenu = false; }
                                                else ui.armed = "clipclear";
                                            }
                                        }
                                    }
                                }
                            }
                        }
                    }
                }

                // ── Emoji panel ──
                Item {
                    id: emojiPanel
                    opacity: ui.spMode === "emoji" ? 1 : 0
                    visible: opacity > 0
                    scale: ui.spMode === "emoji" ? 1 : 0.96
                    transformOrigin: Item.Top
                    Behavior on opacity { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                    Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                    width: spot.width
                    readonly property int cell: 50
                    readonly property int gridRows: 6
                    readonly property var items: ui.spMode === "emoji" ? ui.spResults : []
                    readonly property var cur: items[Math.min(ui.spSel, items.length - 1)]
                    height: 64 + 42 + gridRows * cell + 46
                    GGlass { controller: spotWin.controller; anchors.fill: parent; gx: spg; cornerR: 32; thickness: 34; strengthMul: 1.0; shadowAmt: 0.22 }
                    MacParts.MenuBorder { amount: 0.5; anchors.fill: parent; cornerR: 32; dark: root.panelDarkMode; tint: root.menuBorderColor }

                    Item {
                        x: 20
                        width: parent.width - 40
                        height: 64
                        BarKit.StyleRect {
                            id: emojiChip
                            anchors.verticalCenter: parent.verticalCenter
                            width: 34; height: 34; radius: AuditTheme.Theme.designRadius(10, AuditTheme.Theme.cuts.small)
                            color: root.accent
                            Glyph { controller: spotWin.controller; anchors.centerIn: parent; width: 20; height: 20; kind: "smile"; color: AuditTheme.Theme.onPrimary }
                        }
                        Text {
                            id: emojiLabel
                            x: 46
                            anchors.verticalCenter: parent.verticalCenter
                            text: I18n.tr("Emoji")
                            color: panelPal.fg
                            font.family: root.fontForWeight(Font.Medium, panelPal.fam); font.pixelSize: 24; font.weight: Font.Medium
                        }
                        TextInput {
                            id: emojiInput
                            x: emojiLabel.x + emojiLabel.width + 14
                            width: parent.width - x
                            anchors.verticalCenter: parent.verticalCenter
                            clip: true
                            color: panelPal.fg
                            selectionColor: root.accent
                            selectedTextColor: AuditTheme.Theme.onPrimary
                            font.family: root.fontForWeight(Font.Normal, panelPal.fam); font.pixelSize: 24
                            onTextChanged: { if (ui.spMode === "emoji") { ui.spQuery = text; ui.spSel = 0; } }
                            Keys.onPressed: event => ui.spKey(event)
                        }
                    }

                    // category tabs
                    Row {
                        x: 20; y: 64
                        opacity: ui.spQuery.trim() === "" ? 1 : 0.35
                        Repeater {
                            model: ["\uD83D\uDD58", "\uD83D\uDE00", "\uD83E\uDDD1", "\uD83D\uDC3B", "\uD83C\uDF54", "\u2708\uFE0F", "\u26BD", "\uD83D\uDCA1", "\uD83D\uDD23", "\uD83C\uDFF3\uFE0F"]
                            delegate: Item {
                                id: tab
                                required property string modelData
                                required property int index
                                width: 60; height: 36
                                BarKit.StyleRect {
                                    anchors.centerIn: parent
                                    width: 48; height: 32; radius: AuditTheme.Theme.designRadius(12, AuditTheme.Theme.cuts.small)
                                    color: root.accent
                                    opacity: (ui.emCat === tab.index && ui.spQuery.trim() === "") ? 0.9 : (tabMa.containsMouse ? 0.25 : 0)
                                    Behavior on opacity { NumberAnimation { duration: 100 } }
                                }
                                Text {
                                    anchors.centerIn: parent
                                    text: tab.modelData
                                    font.family: root.emojiFont; font.pixelSize: 22
                                }
                                MouseArea {
                                    id: tabMa
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    onClicked: {
                                        emojiInput.text = "";
                                        ui.emCat = tab.index; ui.spSel = 0;
                                        emojiInput.forceActiveFocus();
                                    }
                                }
                            }
                        }
                    }

                    GridView {
                        id: emojiGrid
                        x: 20; y: 64 + 42
                        width: ui.emCols * emojiPanel.cell
                        height: emojiPanel.gridRows * emojiPanel.cell
                        cellWidth: emojiPanel.cell
                        cellHeight: emojiPanel.cell
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds
                        model: emojiPanel.items
                        Connections {
                            target: ui
                            function onSpSelChanged() {
                                if (ui.spHover) { ui.spHover = false; return; }
                                if (ui.spMode === "emoji" && emojiPanel.items.length > 0)
                                    emojiGrid.positionViewAtIndex(Math.min(ui.spSel, emojiPanel.items.length - 1), GridView.Contain);
                            }
                        }
                        delegate: Item {
                            id: ec
                            required property var modelData
                            required property int index
                            readonly property bool sel: index === Math.min(ui.spSel, emojiPanel.items.length - 1)
                            width: emojiPanel.cell; height: emojiPanel.cell
                            BarKit.StyleRect {
                                anchors.centerIn: parent
                                width: parent.width - 4; height: parent.height - 4
                                radius: AuditTheme.Theme.designRadius(14, AuditTheme.Theme.cuts.mid)
                                color: root.accent
                                opacity: ec.sel ? 1 : 0
                            }
                            Text {
                                anchors.centerIn: parent
                                text: ec.modelData ? ec.modelData[0] : ""
                                font.family: root.emojiFont; font.pixelSize: 36
                            }
                            MouseArea {
                                anchors.fill: parent
                                hoverEnabled: true
                                onEntered: { if (ui.spSel !== ec.index) { ui.spHover = true; ui.spSel = ec.index; } }
                                onClicked: { ui.pop = ""; root.emojiPick(ec.modelData); }
                            }
                        }
                    }
                    Text {
                        visible: emojiPanel.items.length === 0
                        x: 20; y: 64 + 42
                        width: parent.width - 40
                        height: emojiPanel.gridRows * emojiPanel.cell
                        horizontalAlignment: Text.AlignHCenter
                        verticalAlignment: Text.AlignVCenter
                        text: ui.spQuery.trim() !== "" ? I18n.tr("No Results") : I18n.tr("No recently used emoji")
                        color: panelPal.fg2
                        font.family: root.fontForWeight(Font.Normal, panelPal.fam); font.pixelSize: 14
                    }

                    // footer: name of the highlighted emoji
                    Item {
                        x: 20; y: parent.height - 46
                        width: parent.width - 40; height: 46
                        Rectangle { width: parent.width; height: 1; color: panelPal.sep }
                        Text {
                            x: 4
                            anchors.verticalCenter: parent.verticalCenter
                            width: parent.width - 180
                            elide: Text.ElideRight
                            text: emojiPanel.cur ? (emojiPanel.cur[0] + "  " + emojiPanel.cur[1]) : ""
                            color: panelPal.fg2
                            font.family: root.fontForWeight(Font.Normal, panelPal.fam); font.pixelSize: 13
                        }
                        Text {
                            anchors.right: parent.right
                            anchors.rightMargin: 4
                            anchors.verticalCenter: parent.verticalCenter
                            text: root.clipAutoPaste ? I18n.tr("Return to insert") : I18n.tr("Return to copy")
                            color: panelPal.fg3
                            font.family: root.fontForWeight(Font.Normal, panelPal.fam); font.pixelSize: 12
                        }
                    }
                }

                // ── Applications panel ──
                Item {
                    id: appsPanel
                    opacity: ui.spMode === "apps" ? 1 : 0
                    visible: opacity > 0
                    scale: ui.spMode === "apps" ? 1 : 0.96
                    transformOrigin: Item.Top
                    Behavior on opacity { NumberAnimation { duration: 240; easing.type: Easing.OutCubic } }
                    Behavior on scale { NumberAnimation { duration: 200; easing.type: Easing.OutCubic } }
                    width: spot.width
                    height: Math.min(64 + appsCol.height + 14, 520)
                    GGlass { controller: spotWin.controller; anchors.fill: parent; gx: spg; cornerR: 32; thickness: 34; strengthMul: 1.0; shadowAmt: 0.22 }
                    MacParts.MenuBorder { amount: 0.5; anchors.fill: parent; cornerR: 32; dark: root.panelDarkMode; tint: root.menuBorderColor }

                    Item {
                        id: appsHeader
                        x: 24
                        width: parent.width - 48
                        height: 64
                        Glyph { controller: spotWin.controller;
                            anchors.verticalCenter: parent.verticalCenter
                            width: 24; height: 24
                            kind: "appstore"; color: panelPal.fg2
                        }
                        Text {
                            x: 40 + 3
                            anchors.verticalCenter: parent.verticalCenter
                            visible: appsInput.text === ""
                            text: I18n.tr("Applications")
                            color: panelPal.fg3
                            font.family: root.fontForWeight(Font.Normal, panelPal.fam); font.pixelSize: 24
                        }
                        TextInput {
                            id: appsInput
                            x: 40
                            width: parent.width - 40 - 48
                            anchors.verticalCenter: parent.verticalCenter
                            clip: true
                            color: panelPal.fg
                            selectionColor: root.accent
                            selectedTextColor: AuditTheme.Theme.onPrimary
                            font.family: root.fontForWeight(Font.Normal, panelPal.fam); font.pixelSize: 24
                            onTextChanged: { if (ui.spMode === "apps") { ui.spQuery = text; ui.spSel = 0; } }
                            Keys.onPressed: event => ui.spKey(event)
                        }
                        CCBtn { controller: spotWin.controller;
                            t: pal; gx: spg
                            d: 34
                            bounce: true
                            anchors.right: parent.right
                            anchors.verticalCenter: parent.verticalCenter
                            kind: "dots"
                            onClicked: ui.spSetMode("home")
                        }
                    }

                    Flickable {
                        id: appsFlick
                        y: 64
                        width: parent.width
                        height: parent.height - 64 - 6
                        contentWidth: width
                        contentHeight: appsCol.height + 8
                        clip: true
                        boundsBehavior: Flickable.StopAtBounds

                        Column {
                            id: appsCol
                            x: 24
                            width: appsFlick.width - 48

                            Repeater {
                                id: appsRep
                                // Only instantiate an Apps grid while its panel is selected.
                                // Hidden QML Repeaters remain live otherwise and can block typing.
                                model: ui.spMode === "apps"
                                    ? (ui.spQuery.trim() === "" ? root.appSections : root.appSearchSection(ui.spQuery))
                                    : []
                                delegate: Column {
                                    id: sec
                                    required property var modelData
                                    readonly property bool searching: ui.spQuery.trim() !== ""
                                    readonly property bool expanded: searching || ui.spExpanded[modelData.name] === true
                                    readonly property int shown: expanded ? modelData.apps.length : Math.min(5, modelData.apps.length)
                                    width: appsCol.width

                                    Rectangle { width: parent.width; height: 1; color: panelPal.sep }
                                    Item {
                                        width: parent.width
                                        height: 38
                                        Text {
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: I18n.tr(sec.modelData.name)
                                            color: panelPal.fg
                                            font.family: root.fontForWeight(Font.Bold, panelPal.fam); font.pixelSize: 13; font.weight: Font.Bold
                                        }
                                        Text {
                                            visible: !sec.searching && sec.modelData.apps.length > 5
                                            anchors.right: parent.right
                                            anchors.verticalCenter: parent.verticalCenter
                                            text: sec.expanded ? I18n.tr("Show Less") : I18n.tr("Show More")
                                            color: root.accent
                                            font.family: root.fontForWeight(Font.Bold, panelPal.fam); font.pixelSize: 12; font.weight: Font.Bold
                                            MouseArea {
                                                anchors.fill: parent
                                                anchors.margins: -6
                                                onClicked: ui.spToggleSection(sec.modelData.name)
                                            }
                                        }
                                    }
                                    Grid {
                                        columns: 5
                                        Repeater {
                                            model: sec.shown
                                            delegate: Item {
                                                id: cell
                                                required property int index
                                                readonly property var e: sec.modelData.apps[index]
                                                width: appsCol.width / 5
                                                height: 96
                                                                                                                                                        BarKit.StyleRect {
                                                    anchors.fill: parent
                                                    anchors.margins: 2
                                                    radius: AuditTheme.Theme.designRadius(16, AuditTheme.Theme.cuts.mid)
                                                    color: cma.containsMouse ? panelPal.hover : "transparent"
                                                }
                                                Image {
                                                    anchors.horizontalCenter: parent.horizontalCenter
                                                    y: 10
                                                    width: 56; height: 56
                                                    source: root.iconSrc(cell.e.icon)
                                                    sourceSize: Qt.size(128, 128)
                                                    fillMode: Image.PreserveAspectFit
                                                    asynchronous: true
                                                    smooth: true
                                                }
                                                Text {
                                                    y: 72
                                                    width: parent.width - 8
                                                    x: 4
                                                    horizontalAlignment: Text.AlignHCenter
                                                    elide: Text.ElideRight
                                                    text: cell.e.name
                                                    color: panelPal.fg
                                                    font.family: root.fontForWeight(Font.Normal, panelPal.fam); font.pixelSize: 12
                                                }
                                                MouseArea {
                                                    id: cma
                                                    anchors.fill: parent
                                                    hoverEnabled: true
                                                    onClicked: { ui.pop = ""; root.launchApp(cell.e); }
                                                }
                                            }
                                        }
                                    }
                                    Item { width: 1; height: 10 }
                                }
                            }
                            Text {
                                visible: ui.spQuery.trim() !== "" && appsRep.count === 0
                                width: parent.width
                                height: 90
                                horizontalAlignment: Text.AlignHCenter
                                verticalAlignment: Text.AlignVCenter
                                text: I18n.tr("No Results")
                                color: panelPal.fg2
                                font.family: root.fontForWeight(Font.Normal, panelPal.fam); font.pixelSize: 14
                            }
                        }
                    }
                }
            }

        }
    }

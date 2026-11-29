import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as Host
import Ryoku.Ui.Singletons as Platform
import gokko as ItemTheme
Scope {
    id: test
    property var entries: []
    property bool unloaded: false
    property int initialStats: 0
    property int initialAudio: 0
    property var controls: []
    function walk(item, seen) {
        if (!item || seen.has(item)) return 0;
        seen.add(item);
        let total = String(item).indexOf("StyleRect_QMLTYPE") >= 0 ? 1 : 0;
        try {
            const list = item.children;
            if (list) for (let i=0; i<list.length; i++) total += walk(list[i],seen);
        } catch (error) {}
        for (const key of ["contentItem", "item", "surface"]) {
            try { if (item[key]) total += walk(item[key], seen); } catch (error) {}
        }
        return total;
    }
    function create(path, props) {
        const c = Qt.createComponent("file://" + path);
        if (c.status !== Component.Ready) throw new Error(c.errorString());
        const entry = c.createObject(test, props);
        if (!entry) throw new Error("Could not create " + path);
        entries.push(entry);
        return entry;
    }
    Component.onCompleted: {
        initialStats = Host.StatsFeed.owners.length;
        initialAudio = Host.AudioBars.activeOwners.length;
        Platform.Wm._apply({ready:true,provider:"niri",caps:{focusGrab:true},outputs:Quickshell.screens.map(s => ({name:s.name,width:s.width,height:s.height,scale:1,activeWorkspace:"1"})),focusedOutput:Quickshell.screens[0].name,windows:[],workspaces:[]});
        const root = Quickshell.env("ITEM_ROOT") + "/qml/";
        create(root + "Scene.qml", {modelData:Quickshell.screens[0]});
        create(root + "bar/Main.qml", {modelData:Quickshell.screens[0]});
        create(root + "dock/Main.qml", {screen:Quickshell.screens[0]});
        create(root + "launcher/Main.qml", {}).show(Quickshell.screens[0].name);
        create(root + "launcher/Preview.qml", {});
        controls = [
            create(root + "gokko/widgets/CalendarWidget.qml", {}),
            create(root + "gokko/widgets/WeatherWidget.qml", {}),
            create(root + "gokko/controls/GlassSwitch.qml", {}),
            create(root + "gokko/controls/GlassSlider.qml", {}),
            create(root + "gokko/controls/GlassSegmented.qml", {})
        ];
        console.log("APPEARANCE_READY");
    }
    IpcHandler {
        target: "appearance-test"
        function state(): string {
            return JSON.stringify({design:Host.Theme.design,subshellDesign:Host.Theme.subshellDesign,colours:Host.Theme.colours,contrast:Host.Theme.contrast,tint:Host.Theme.tint,dark:Host.Theme.dark,
                roles: test.unloaded ? true : (ItemTheme.Runtime.bar.accent == Host.Theme.primary && ItemTheme.Runtime.dock.accent == Host.Theme.primary && ItemTheme.Runtime.bar.darkMode == Host.Theme.dark && ItemTheme.Runtime.dock.darkMode == Host.Theme.dark && ItemTheme.Runtime.dock.dockDark == Host.Theme.dark && ItemTheme.Runtime.dock.cornerRadius == (Host.Theme.useSubshellDesign ? 18 : Host.Theme.cuts.mid)
                    && test.controls[0].radius == (Host.Theme.useSubshellDesign ? test.controls[0].radiusPx : Host.Theme.cuts.large)
                    && test.controls[0].fgSub == Host.Theme.onSurfaceVariant && test.controls[0].line == Host.Theme.outlineVariant
                    && test.controls[1].color == Host.Theme.surfaceContainerLow && test.controls[1].barTrack == Host.Theme.surfaceContainerHighest
                    && test.controls[2].accentColor == Host.Theme.primary && test.controls[2].offColor == Host.Theme.surfaceContainerHighest
                    && test.controls[3].labelColor == Host.Theme.onSurfaceVariant && test.controls[4].trackBorder == Host.Theme.outlineVariant),
                shapes:test.entries.reduce((n,e) => n + test.walk(e,new Set()),0),
                clean: test.unloaded && Host.StatsFeed.owners.length === test.initialStats && Host.AudioBars.activeOwners.length === test.initialAudio && (!ItemTheme.Runtime.bar && !ItemTheme.Runtime.dock && !ItemTheme.Runtime.launcher && !ItemTheme.Runtime.fullActive)});
        }
        function services(): bool {
            return true;
        }
        function unload(): void {
            for (const entry of test.entries) entry.destroy();
            test.entries = [];
            test.unloaded = true;
        }
    }
}

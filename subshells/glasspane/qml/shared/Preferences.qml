import QtQuick
import Quickshell
import Quickshell.Io
import shell.services as R
import "AppModel.js" as Apps

Item {
    id: root
    width: 0
    height: 0
    property alias value: data
    readonly property var apps: DesktopEntries.applications.values.filter(a => !a.noDisplay).sort((a,b) => a.name.localeCompare(b.name))
    readonly property var starter: Apps.starter(apps, [
        ["firefox","librewolf","zen","chromium","google-chrome"],
        ["org.gnome.Nautilus","thunar","org.kde.dolphin","pcmanfm"],
        ["ryoku-hub"],["ryostore","ryomarket"],["ryotunes"],
        ["vesktop","discord"],["steam"],["mpv"],["obs-studio","com.obsproject.Studio"],["kitty","foot","alacritty","ghostty"],
        ["org.pulseaudio.pavucontrol"]
    ])
    readonly property var taskPins: data.taskConfigured ? R.Dock.normalizedPins(data.taskPins) : R.Dock.normalizedPins(starter.slice(0,5))
    readonly property var startPins: data.startConfigured ? R.Dock.normalizedPins(data.startPins) : R.Dock.normalizedPins(starter)
    function set(key,value) {
        if (data[key]===value) return
        data[key]=value
        file.writeAdapter()
    }
    function togglePin(id, task) {
        const current = task ? taskPins : startPins
        const next = current.includes(R.Dock.canonicalId(id)) ? R.Dock.unpin(current,id) : R.Dock.pin(current,id)
        if (task) { data.taskConfigured = true; data.taskPins = next }
        else { data.startConfigured = true; data.startPins = next }
        file.writeAdapter()
    }
    function movePin(id, delta) {
        const next = Array.from(taskPins)
        const i = next.indexOf(id), j = i+delta
        if (i<0 || j<0 || j>=next.length) return
        next.splice(j,0,next.splice(i,1)[0])
        data.taskConfigured = true; data.taskPins = next; file.writeAdapter()
    }
    function launch(app) {
        if (!app) return
        const id=R.Dock.canonicalId(app.id)
        data.recent=Apps.recent(Array.from(data.recent),id)
        file.writeAdapter()
        R.AppLaunch.run(app)
    }
    FileView {
        id: file
        path: (Quickshell.env("XDG_CONFIG_HOME") || Quickshell.env("HOME")+"/.config")+"/ryoku/subshells/glasspane/settings.json"
        blockLoading: true
        watchChanges: true
        printErrors: false
        atomicWrites: true
        onFileChanged: reload()
        adapter: JsonAdapter {
            id: data
            property string appearance: "light"
            property string accentChoice: "blue"
            property bool translucent: true
            property bool centered: true
            property int taskbarHeight: 48
            property bool showSearch: true
            property bool showWorkspaces: true
            property bool showRecommended: true
            property bool animations: true
            property bool showTray: true
            property bool showCounter: true
            property bool hoverPreviews: true
            property int iconSize: 26
            property bool taskConfigured: false
            property bool startConfigured: false
            property var taskPins: []
            property var startPins: []
            property var recent: []
        }
    }
}

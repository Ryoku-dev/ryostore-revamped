import gokko
import QtQuick
import shell.barkit as HyperionShape
import QtQuick.Effects
import QtQuick.Controls
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.Pipewire
import Quickshell.Services.UPower
import shell.services as Ryoku
import "../../lib/I18n.js" as I18n
import "../../lib/Fonts.js" as Fonts
import gokko as MacParts

Column {
    required property var controller
    required property var palette
    required property var navigation
    readonly property var root: controller
    readonly property var pal: palette
    readonly property var prefsWindow: navigation
    readonly property var macWm: controller.refMacWm

    spacing: 10

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Liquid Glass bar")
            subtitle: I18n.tr("The menu bar strip itself is Liquid Glass, refracting the wallpaper and windows under it (needs Apple Liquid Glass style)")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.barGlass : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.barGlass = v;

                }
            }

        }

    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Menu Bar size")
            subtitle: I18n.tr("Scales the bar, its widgets, the menus and the Control Center; the left and right groups stay tucked into the screen corners")

            SSlider {
                controller: prefsWindow.controller
                t: pal
                from: 18
                to: 48
                stepSize: 1
                value: root.bar ? root.bar.barHeight : 28
                leftLabel: I18n.tr("Compact")
                rightLabel: I18n.tr("Large")
                onMoved: (v) => {
                    if (root.bar)
                        root.bar.barHeight = Math.round(v);

                }
            }

        }

    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Menu Bar logo")
            subtitle: I18n.tr("Automatically use the current distribution logo, or choose another")

            SSegmented {
                controller: prefsWindow.controller
                t: pal
                model: ["Auto", "Arch", "Apple", "Custom"]
                segWidth: 62
                current: Math.max(0, ["auto", "arch", "apple", "custom"].indexOf(root.bar ? root.bar.barLogoMode : "auto"))
                onPicked: (i) => {
                    if (root.bar)
                        root.bar.barLogoMode = ["auto", "arch", "apple", "custom"][i];

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            visible: root.bar && root.bar.barLogoMode === "custom"
            title: I18n.tr("Custom image path")
            subtitle: I18n.tr("Enter a local image path (PNG, SVG, or other supported format)")

            Row {
                spacing: 8

                HyperionShape.StyleRect {
                    width: 210
                    height: 26
                    radius: Ryoku.Theme.designRadius(6, Ryoku.Theme.cuts.small)
                    color: pal.ctrl
                    border.width: 1
                    border.color: pal.cardBorder

                    TextInput {
                        id: barLogoPathInput

                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        verticalAlignment: TextInput.AlignVCenter
                        clip: true
                        selectByMouse: true
                        color: pal.text
                        selectionColor: pal.accent
                        font.family: root.fontForWeight(Font.Normal, pal.fam)
                        font.pixelSize: 12
                        text: root.bar ? root.bar.barCustomLogoPath : ""
                        onTextEdited: {
                            if (root.bar)
                                root.bar.barCustomLogoPath = text;

                        }

                        Connections {
                            function onBarCustomLogoPathChanged() {
                                if (root.bar && barLogoPathInput.text !== root.bar.barCustomLogoPath)
                                    barLogoPathInput.text = root.bar.barCustomLogoPath;

                            }

                            target: root.bar
                        }

                    }

                    Text {
                        visible: barLogoPathInput.text === ""
                        x: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: "~/Pictures/logo.png"
                        color: pal.text3
                        font.family: root.fontForWeight(Font.Normal, pal.fam)
                        font.pixelSize: 12
                    }

                }

                SButton {
                    controller: prefsWindow.controller
                    t: pal
                    text: I18n.tr("Clear")
                    onClicked: {
                        if (root.bar)
                            root.bar.barCustomLogoPath = "";

                    }
                }

            }

        }

    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Bar background")
            subtitle: I18n.tr("A separate layer (macbarbg) so Hyprland can blur it. Needs: layerrule = blur, macbarbg")

            SSlider {
                controller: prefsWindow.controller
                t: pal
                from: 0
                to: 0.6
                stepSize: 0.01
                value: root.bar ? root.bar.barBgOpacity : 0.1
                leftLabel: I18n.tr("Hidden")
                rightLabel: I18n.tr("Tinted")
                onMoved: (v) => {
                    if (root.bar)
                        root.bar.barBgOpacity = v;

                }
            }

        }

    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("24-hour clock")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.use24h : false
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.use24h = v;

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Show date")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.showDate : false
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.showDate = v;

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Show seconds")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.showSeconds : false
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.showSeconds = v;

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Week starts on Monday")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.weekStartsMonday : false
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.weekStartsMonday = v;

                }
            }

        }

    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Battery percentage")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.showBatteryPercent : false
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.showBatteryPercent = v;

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Real-time glass")
            subtitle: I18n.tr("Keep window captures live so popovers, Spotlight and the Dock open on current pixels. Turn off to save GPU.")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.glassRealtime : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.glassRealtime = v;

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Animated wallpaper in glass")
            subtitle: I18n.tr("Play the animated wallpaper inside the Liquid Glass in real time. Off by default: the glass refracts a still frame and uses no video memory.")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.liveWallGlass : false
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.liveWallGlass = v;

                }
            }

        }

    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        header: true
        text: I18n.tr("Top Bar Widgets")
    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Apple menu")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.barWidgetEnabled("appleMenu") : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.setBarWidget("appleMenu", v);

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Application menus")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.barWidgetEnabled("appMenus") : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.setBarWidget("appMenus", v);

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Workspace switcher")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.barWidgetEnabled("workspaces") : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.setBarWidget("workspaces", v);

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("System tray")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.showTray : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.showTray = v;

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Volume")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.barWidgetEnabled("volume") : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.setBarWidget("volume", v);

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Bluetooth")
            subtitle: I18n.tr("Show the Bluetooth status icon, even while Bluetooth is off")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.barWidgetEnabled("bluetooth") : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.setBarWidget("bluetooth", v);

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Keyboard layout")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.barWidgetEnabled("keyboard") : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.setBarWidget("keyboard", v);

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Notifications")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.barWidgetEnabled("notifications") : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.setBarWidget("notifications", v);

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Wi-Fi and network")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.barWidgetEnabled("wifi") : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.setBarWidget("wifi", v);

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("App launcher")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.showSearch : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.showSearch = v;

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Privacy indicators")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.barWidgetEnabled("privacy") : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.setBarWidget("privacy", v);

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Control Center")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.barWidgetEnabled("controlCenter") : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.setBarWidget("controlCenter", v);

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Clock and calendar")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.barWidgetEnabled("clock") : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.setBarWidget("clock", v);

                }
            }

        }

    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Keep clipboard history")
            subtitle: I18n.tr("Spotlight \u2192 Clipboard (needs wl-clipboard and cliphist). Turn off to stop recording what you copy")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.clipHistory : false
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.clipHistory = v;

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Paste after choosing")
            subtitle: I18n.tr("Insert the chosen clipboard entry or emoji into the focused app (Shift+Return only copies)")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.clipAutoPaste : false
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.clipAutoPaste = v;

                }
            }

        }

    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        header: true
        text: I18n.tr("Screenshots")
    }

    SCard {
        controller: prefsWindow.controller
        t: pal

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Save to a folder")
            subtitle: I18n.tr("Press Print to select an area. Turn off to only copy it to the clipboard")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.screenshotSave : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.screenshotSave = v;

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Save location")
            subtitle: I18n.tr("Leave empty for ~/Pictures/Screenshots")

            Row {
                spacing: 8

                HyperionShape.StyleRect {
                    width: 200
                    height: 24
                    radius: Ryoku.Theme.designRadius(6, Ryoku.Theme.cuts.small)
                    color: pal.ctrl
                    border.width: 1
                    border.color: pal.cardBorder

                    TextInput {
                        id: shotDirInput

                        anchors.fill: parent
                        anchors.leftMargin: 8
                        anchors.rightMargin: 8
                        verticalAlignment: TextInput.AlignVCenter
                        clip: true
                        selectByMouse: true
                        color: pal.text
                        selectionColor: pal.accent
                        font.family: root.fontForWeight(Font.Normal, pal.fam)
                        font.pixelSize: 12
                        text: root.bar ? root.bar.screenshotDir : ""
                        onTextEdited: {
                            if (root.bar)
                                root.bar.screenshotDir = text;

                        }
                    }

                    Text {
                        visible: shotDirInput.text === ""
                        x: 8
                        anchors.verticalCenter: parent.verticalCenter
                        text: "~/Pictures/Screenshots"
                        color: pal.text3
                        font.family: root.fontForWeight(Font.Normal, pal.fam)
                        font.pixelSize: 12
                    }

                }

                SButton {
                    controller: prefsWindow.controller
                    t: pal
                    text: I18n.tr("Choose\u2026")
                    onClicked: shotPick.running = true
                }

            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Quick folders")

            SSegmented {
                property var dirs: ["~/Pictures/Screenshots", "~/Pictures", "~/Desktop", "~/Downloads"]

                controller: prefsWindow.controller
                t: pal
                model: ["Screenshots", "Pictures", "Desktop", "Downloads"]
                segWidth: 84
                current: {
                    var d = root.bar ? root.bar.screenshotDir.replace(/\/+$/, "") : "";
                    return dirs.indexOf(d === "" ? dirs[0] : d);
                }
                onPicked: (i) => {
                    if (root.bar)
                        root.bar.screenshotDir = dirs[i];

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Copy to clipboard")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.screenshotClipboard : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.screenshotClipboard = v;

                }
            }

        }

        SRow {
            controller: prefsWindow.controller
            t: pal
            title: I18n.tr("Show a notification")

            SSwitch {
                controller: prefsWindow.controller
                t: pal
                checked: root.bar ? root.bar.screenshotNotify : true
                onToggled: (v) => {
                    if (root.bar)
                        root.bar.screenshotNotify = v;

                }
            }

        }

    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        text: I18n.tr("Bind the Print key:  bind = , Print, exec, qs -c macbar ipc call screenshot region.  Choose\u2026 needs zenity, kdialog or yad; otherwise type the path. Screenshots need grim.")
    }

    Process {
        id: shotPick

        command: ["sh", "-c", "if command -v zenity >/dev/null 2>&1; then zenity --file-selection --directory --title='Screenshot folder' 2>/dev/null; " + "elif command -v kdialog >/dev/null 2>&1; then kdialog --getexistingdirectory \"$HOME\" 2>/dev/null; " + "elif command -v yad >/dev/null 2>&1; then yad --file --directory --title='Screenshot folder' 2>/dev/null; fi"]

        stdout: StdioCollector {
            onStreamFinished: {
                var d = text.trim();
                if (d !== "" && root.bar)
                    root.bar.screenshotDir = d;

            }
        }

    }

    SLabel {
        controller: prefsWindow.controller
        t: pal
        text: I18n.tr("Translucency, accent color, appearance and font are in Appearance. Commands (terminal, launcher, files, clipboard) can be edited in ~/.config/macbar/settings.json.")
    }

}

import QtQuick
import QtQuick.Layouts
import Quickshell
import "../.."
import "../services"
import "../common"
import "../common/widgets"

/**
 * The Style catalogue's root: light or dark and the colours, both handed to
 * Ryoku Settings › Style, and the way to the settings pages that hold the
 * rest. Wallpaper changes made through the catalogue are recorded in Edit
 * Mode's history (EditModeChromeSurface's style history).
 */
StyledFlickable {
    id: root

    contentHeight: column.implicitHeight
    clip: true

    readonly property var background: Config.options.background
    readonly property bool darkMode: Appearance.m3colors.darkmode

    // A separate light wallpaper, when there is one, goes with the mode;
    // otherwise light or dark is Ryoku's, in Settings › Style.
    function setDarkMode(dark) {
        if (dark === root.darkMode)
            return;
        if (root.background.useSeparateLightModeWallpaper) {
            const path = dark ? root.background.wallpaperPath : root.background.lightModeWallpaperPath;
            if (path && path !== "") {
                if (dark)
                    Wallpapers.apply(path, true);
                else
                    Wallpapers.applyLightModeWallpaper(path);
                return;
            }
        }
        MaterialThemeLoader.openStyleSettings();
    }

    ColumnLayout {
        id: column
        width: root.width
        spacing: 3

        // ── Colours ──────────────────────────────────────────────────────────
        EditOptionChips {
            Layout.topMargin: 10
            label: Translation.tr("Theme")
            compact: false
            currentValue: root.darkMode ? "dark" : "light"
            options: [
                { "displayName": Translation.tr("Light"), "icon": "light_mode", "value": "light" },
                { "displayName": Translation.tr("Dark"), "icon": "dark_mode", "value": "dark" }
            ]
            onSelected: value => root.setDarkMode(value === "dark")
        }

        EditPanelRow {
            Layout.fillWidth: true
            Layout.topMargin: 6
            first: true
            last: true
            symbol: "palette"
            title: Translation.tr("Colours")
            subtitle: Translation.tr("Ryoku Settings › Style")
            trailingKind: "chevron"
            onActivated: MaterialThemeLoader.openStyleSettings()
        }

        // App theming, scheduling, Wallpaper Engine, the online browser: pages
        // of forms, and Settings is where they belong.
        EditPanelRow {
            Layout.fillWidth: true
            Layout.topMargin: 10
            symbol: "settings"
            title: Translation.tr("Colours & Themes settings")
            subtitle: Translation.tr("Leaves Edit Mode")
            trailingKind: "chevron"
            onActivated: GlobalStates.openSettingsFromEditMode("colors")
        }

        Item {
            Layout.fillWidth: true
            implicitHeight: 8
        }
    }
}

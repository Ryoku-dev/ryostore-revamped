import QtQuick
import Quickshell
import "../"
import "../../"
import "ThemeCatalog.js" as Catalog

// Ryoku: upstream's ThemeTabState also holds the wallpaper folder, font, radius,
// opacity, blur, Matugen and custom-theme state. Ryoku owns wallpaper, fonts and
// colours (the tab's "Desktop appearance" row opens them), so what remains is the
// theme list: Serpantinum's themes from ThemeCatalog.js, filtered and revealed as
// upstream does, each applied as its store preset through Ryoku.
GuideTab {
    id: themeTabRoot

    property var systemPresets: Catalog.themes
    property var userPresets: []
    property string themeSearchText: ""

    // The active theme is the one Ryoku applied last (ThemeBackend.appliedPreset).
    readonly property string currentPreset: {
        for (let i = 0; i < systemPresets.length; i++) {
            let p = systemPresets[i];
            if (!p.isDivider && p.preset === ThemeBackend.appliedPreset) return p.name;
        }
        return "";
    }

    property var filteredUserPresets: []

    property var filteredSystemPresets: {
        let txt = themeSearchText.trim().toLowerCase();
        let result = [];
        let pendingDivider = false;
        for (let i = 0; i < themeTabRoot.systemPresets.length; i++) {
            let p = themeTabRoot.systemPresets[i];
            if (p.isDivider) {
                pendingDivider = true;
            } else {
                if (txt === "" || (p.name && p.name.toLowerCase().indexOf(txt) !== -1)) {
                    if (pendingDivider) {
                        result.push({ isDivider: true });
                        pendingDivider = false;
                    }
                    result.push(p);
                }
            }
        }
        return result;
    }

    readonly property int presetTotal: Math.max(filteredUserPresets.length, filteredSystemPresets.length)
    property int revealedCount: 0

    function restartReveal() {
        themeTabRoot.revealedCount = Math.min(themeTabRoot.presetTotal, 12);
        if (themeTabRoot.revealedCount < themeTabRoot.presetTotal) revealTimer.restart();
        else revealTimer.stop();
    }

    onFilteredSystemPresetsChanged: restartReveal()
    Component.onCompleted: restartReveal()

    FrameAnimation {
        id: revealTimer
        onTriggered: {
            themeTabRoot.revealedCount = Math.min(themeTabRoot.presetTotal, themeTabRoot.revealedCount + 8);
            if (themeTabRoot.revealedCount >= themeTabRoot.presetTotal) revealTimer.stop();
        }
    }

    function getCardBase(m) { return m.colors && m.colors.base ? m.colors.base : ThemeBackend.base; }
    function getCardText(m) { return m.colors && m.colors.text ? m.colors.text : ThemeBackend.text; }
    function getCardDots(m) {
        if (m.colors) return [m.colors.text || ThemeBackend.text, m.colors.blue || ThemeBackend.blue, m.colors.mauve || ThemeBackend.mauve, m.colors.peach || ThemeBackend.peach, m.colors.green || ThemeBackend.green, m.colors.red || ThemeBackend.red];
        return [];
    }

    // Ryoku applies the theme's preset (python-<theme>) to the whole desktop and keeps
    // "Restore my previous look" in Hub.
    function applyPreset(modelData) {
        if (!modelData || !modelData.preset) return;
        Quickshell.execDetached(["ryoku-shell", "shells", "apply", "python", modelData.preset]);
    }
}

import QtQuick
import Quickshell
import shell.services as Ryoku
pragma Singleton

// Ryoku adapter for minflair's Theme. Upstream generated its palette from the
// wallpaper with its own python pipeline and pushed it to every app; in Ryoku
// the palette, light/dark, contrast and wallpaper colours belong to Settings >
// Appearance > Style, so every colour here is read live from Ryoku's Theme and
// mapped onto minflair's slot names. The derived slots keep upstream's own
// formulas, so surfaces look as upstream draws them. The scheme functions open
// the Style page, where the user picks colours for the whole desktop.
QtObject {
    id: root

    property var themes: [{
        "name": "Default",
        "dark": {
            "name": "Default",
            "bg": '#030107',
            "fg": '#d1d1d1',
            "accent": '#a77ef5',
            "accentComplementary": '#f57eb6'
        },
        "light": {
            "name": "Default Light",
            "bg": '#e8dbff',
            "fg": '#1e1a2e',
            "accent": '#7040e8',
            "accentComplementary": '#e840a1'
        }
    }]
    readonly property string currentScheme: Ryoku.Theme.matchWallpaper ? "Wallpaper Theme" : "Ryoku"
    readonly property var schemeDark: themes[0].dark
    readonly property var schemeLight: themes[0].light
    readonly property real bgOpacity: Ryoku.Theme.windowOpacity
    readonly property color _rawBg: Ryoku.Theme.surface
    readonly property color opaqueBg: _rawBg
    readonly property color bg: Qt.rgba(_rawBg.r, _rawBg.g, _rawBg.b, bgOpacity)
    readonly property bool isDark: Ryoku.Theme.dark
    readonly property color overlayBase: isDark ? Qt.rgba(fg.r * 0.3 + accent.r * 0.7, fg.g * 0.3 + accent.g * 0.7, fg.b * 0.3 + accent.b * 0.7, 1) : accent
    readonly property color bgSecondary: Qt.rgba(overlayBase.r, overlayBase.g, overlayBase.b, isDark ? 0.06 : 0.1)
    readonly property color bgTertiary: Qt.rgba(overlayBase.r, overlayBase.g, overlayBase.b, isDark ? 0.02 : 0.04)
    readonly property color bgAccent: Qt.rgba(accent.r, accent.g, accent.b, isDark ? 0.15 : 0.3)
    readonly property color bgAccentComplementary: Qt.rgba(accentComplementary.r, accentComplementary.g, accentComplementary.b, isDark ? 0.15 : 0.3)
    readonly property color fg: Ryoku.Theme.onSurface
    readonly property color muted: Qt.rgba(fg.r, fg.g, fg.b, 0.4)
    readonly property color border: isDark ? Qt.rgba(fg.r, fg.g, fg.b, 0.1) : Qt.rgba(fg.r, fg.g, fg.b, 0.2)
    readonly property color accent: Ryoku.Theme.primary
    readonly property color accentComplementary: Ryoku.Theme.tertiary
    readonly property color shadow: isDark ? Qt.rgba(0, 0, 0, 0.75) : Qt.rgba(0, 0, 0, 0.45)
    readonly property color white: "#ffffff"
    readonly property color black: "#000000"
    readonly property bool generateFromWallpaper: Ryoku.Theme.matchWallpaper
    readonly property bool wallpaperIsDark: isDark
    // Ryoku derives one palette from the wallpaper; there are no alternative
    // accent candidates to choose from, so the variant list stays empty.
    readonly property var wallpaperColors: null
    readonly property var wallpaperVariants: []
    readonly property int wallpaperVariant: 0

    signal themeApplied()

    function openStyle() {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "style"]);
    }

    function requestThemeApply() {
        root.themeApplied();
    }

    function applyScheme(scheme, darkScheme, lightScheme) {
        openStyle();
    }

    function applyWallpaperTheme(isDark) {
        openStyle();
    }

    function selectWallpaperVariant(index) {
        openStyle();
    }

    function generateTheme(wallpaperPath) {
        openStyle();
    }

    onBgChanged: root.themeApplied()
    onAccentChanged: root.themeApplied()
}

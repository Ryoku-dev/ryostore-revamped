pragma Singleton
import QtQuick
import Quickshell
import shell.services as Ryoku

// Ryoku adapter for upstream's ThemeService: Tansu wears Ryoku's palette and
// Ryoku's light / dark choice, and never writes a theme of its own (no unit
// themes, no matugen, no GTK / Qt / KDE / Discord theming). Every colour role
// upstream's palettes carry is worked out here from Ryoku's Theme, so Theme,
// ThemeSet, LockPalette, PadPalette and ScrapbookTheme stay as upstream wrote
// them. A theme or mode change asked for from Tansu opens Ryoku Hub on its
// Style page, the one place the whole system's look is chosen.
//
// The roles (see upstream for what each colours):
//   border      a dark tinted neutral: outlines, shadows, dark text
//   A, B        the two accents (Ryoku primary, tertiary)
//   deep        the darkest neutral: dialogs, scrims, the dark surfaces
//   hoverTint   a pale accent wash
//   divider     a very light neutral: separators, light ink on dark
//   boardBg, boardDot   the wallpaper board's tray and its dot grid
//   rimHi, bezel, wallLight, wallMid, wallDark, hardware, lens, glint
//               the phone mock-up's plastics
// The roles keep the same lightness whatever the mode, like upstream's: the
// files that draw them already make the dark looks from them.
Singleton {
    id: root

    readonly property bool dark: Ryoku.Theme.dark
    readonly property bool darker: false
    readonly property string mode: root.dark ? "dark" : "light"

    // The darkest and lightest neutrals Ryoku has in either mode.
    readonly property color darkest: root.dark ? Ryoku.Theme.surface : Ryoku.Theme.inverseSurface
    readonly property color lightest: root.dark ? Ryoku.Theme.onSurface : Ryoku.Theme.surface
    readonly property color accentA: Ryoku.Theme.primary
    readonly property color accentB: Ryoku.Theme.tertiary

    // `a` moved `t` of the way towards `b`, as "#rrggbb".
    function mix(a, b, t) {
        const x = Qt.color(String(a))
        const y = Qt.color(String(b))
        return Qt.rgba(x.r + (y.r - x.r) * t, x.g + (y.g - x.g) * t, x.b + (y.b - x.b) * t, 1).toString()
    }

    readonly property var palette: ({
        border: root.mix(root.mix(root.darkest, root.lightest, 0.28), root.accentA, 0.14),
        A: String(root.accentA),
        B: String(root.accentB),
        deep: root.mix(root.darkest, root.accentA, 0.06),
        rimHi: root.mix(root.mix(root.darkest, root.lightest, 0.58), root.accentA, 0.12),
        bezel: root.mix(root.mix(root.darkest, root.lightest, 0.18), root.accentA, 0.08),
        wallLight: root.mix(root.mix(root.darkest, root.lightest, 0.72), root.accentA, 0.14),
        wallMid: root.mix(root.mix(root.darkest, root.lightest, 0.38), root.accentA, 0.30),
        wallDark: root.mix(root.mix(root.darkest, root.lightest, 0.22), root.accentA, 0.16),
        hardware: Qt.darker(Qt.color(root.mix(root.darkest, root.accentA, 0.04)), 1.25).toString(),
        divider: root.mix(root.lightest, root.accentA, 0.06),
        lens: root.mix(root.accentA, root.darkest, 0.35),
        glint: root.mix(root.accentA, root.lightest, 0.45),
        hoverTint: root.mix(root.lightest, root.accentA, 0.14),
        boardBg: root.mix(root.lightest, root.accentA, 0.04),
        boardDot: root.mix(root.lightest, root.accentA, 0.20),
        mono: false
    })

    // One theme: Ryoku's. (Project SEKAI's unit themes are not part of Tansu.)
    readonly property var baseGroups: [{ id: "ryoku", name: "Ryoku", c: root.palette }]
    readonly property var groups: root.baseGroups
    readonly property string current: "ryoku"
    readonly property string currentName: "Ryoku"
    readonly property bool themeLoaded: true
    readonly property bool touched: true
    readonly property var customColors: null
    readonly property var matugenPalette: null
    readonly property bool matugenInstalled: false
    readonly property var lockPalette: root.palette

    // The bar's dark-mode key waits for these on a first run upstream; Ryoku has
    // already chosen, so nothing is pending.
    readonly property bool firstDarkPending: false
    function firstDarkDone() {}

    // Ryoku's Hub writes the system colour scheme; nothing runs here.
    readonly property bool systemSync: false
    readonly property bool systemBusy: false
    readonly property var systemHints: []

    function has(id) {
        return root.groups.some(g => g.id === id)
    }

    function openStyle() {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "style"])
    }

    // ===== themes =====
    function themeFor(name) {
        return root.current
    }

    function hasScreenTheme(name) {
        return false
    }

    function paletteFor(name) {
        return root.palette
    }

    // A theme picked in Tansu (Settings, Edit Desktop): the look is Ryoku's, so
    // the pick is made in Hub.
    function pickTheme(name, id) {
        root.openStyle()
    }

    // Programmatic changes (a desktop preset, the Palette tool's undo) name a
    // theme Tansu does not have, or Ryoku's own: nothing to change.
    function setTheme(id) {
    }

    function togglePicker() {
        root.openStyle()
    }

    function openPicker() {
        root.openStyle()
    }

    function closePicker() {
    }

    // The Palette tool's Apply: colours are chosen in Hub.
    function applyPalette(colors) {
        root.openStyle()
        return false
    }

    // ===== light / dark =====
    // The bar calls this to follow the system colour scheme, which Ryoku already
    // follows itself; `dark` is Ryoku's, so there is nothing to store.
    function setDark(on) {
    }

    function setModeAndSystem(m) {
        if (m !== root.mode)
            root.openStyle()
    }

    function cycleModeAndSystem() {
        root.openStyle()
    }

    // ===== system colours (GTK / Qt / KDE) =====
    function checkSystem() {
    }

    function setSystemSync(on) {
        root.openStyle()
    }

    function runSystem(force) {
        root.openStyle()
    }
}

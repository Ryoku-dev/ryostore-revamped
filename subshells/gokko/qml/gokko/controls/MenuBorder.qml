import gokko
import QtQuick
import shell.services as AuditTheme
import shell.barkit as HyperionShape
import gokko as MacParts

// Extra edge detail for the top-bar dropdown menus, drawn over the glass (whose own shader draws the bright rim that
// follows the local wallpaper colour):
//   * a dark hairline just outside the menu, like the separator macOS draws between a menu and the desktop
//   * a very faint line in the wallpaper's dominant colour along the edge, so the whole border leans towards it
// `tint` animates, so the colour slides to the new one when the wallpaper changes.
Item {
    id: mb
    property color tint: AuditTheme.Theme.outlineVariant
    property bool dark: true
    property real cornerR: 14
    property real amount: 1             // overall strength of both lines (1 = menus, <1 = subtler)

    Behavior on tint { ColorAnimation { duration: 450; easing.type: Easing.OutCubic } }

    HyperionShape.StyleRect {                                         // dark hairline, just outside
        anchors.fill: parent
        anchors.margins: -1
        radius: mb.cornerR + 1
        color: "transparent"
        antialiasing: true
        border.width: 1
        border.color: AuditTheme.Theme.outlineVariant
    }
    HyperionShape.StyleRect {                                         // faint dominant-colour edge
        anchors.fill: parent
        radius: mb.cornerR
        color: "transparent"
        antialiasing: true
        border.width: 1.25
        border.color: AuditTheme.Theme.outlineVariant
    }
}

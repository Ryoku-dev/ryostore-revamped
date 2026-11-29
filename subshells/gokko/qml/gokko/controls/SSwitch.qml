import gokko
import QtQuick
import shell.services as AuditTheme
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

MacParts.GlassSwitch {
    property var controller
    readonly property var root: controller
    id: control

    required property var t
    accentColor: AuditTheme.Theme.primary
    offColor: t.switchOff
    knobColor: checked ? AuditTheme.Theme.onPrimary : AuditTheme.Theme.onSurfaceVariant
    dark: t.dark
    baseColor: AuditTheme.Theme.surfaceContainer
    glass: root.settingsGlass
    shaderUrl: root.glassShaderUrl
    glassLiquid: root.glassLiquid
    glassRim: root.glassRim
    glassGrain: root.glassGrain
    glassTint: root.glassOpacity
    borderTint: root.bar ? root.bar.menuBorderColor : AuditTheme.Theme.outlineVariant
    onGlassFailed: root.glassFailed()
}

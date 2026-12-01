import QtQuick
import "../../../services"
import "../../../modules/tansu/lock"

// Tansu's lock screen (upstream LockHost: the default face or the Calendar
// poster, Settings › General › Launcher & lock) inside Ryoku's lock process,
// once per lock surface. Ryoku keeps the session lock, PAM and unlocking;
// LockContext signs in only through the `lock` object Ryoku passes.
Item {
    id: root
    property var screen: null
    property var lock: null

    focus: true

    LockContext {
        id: ctx
        lock: root.lock
    }

    LockHost {
        id: host
        anchors.fill: parent
        focus: true
        context: ctx
        uiScale: ShellScale.forScreen(root.screen)
        screenName: root.screen ? root.screen.name : ""
        live: true
    }

    // Upstream draws its password field and types into LockContext itself.
    // This mirror is the field in TextInput form, which Ryoku's lock host
    // looks for before it trusts a lock design; it never takes input.
    TextInput {
        visible: false
        enabled: false
        echoMode: TextInput.Password
        text: ctx.currentText
    }
}

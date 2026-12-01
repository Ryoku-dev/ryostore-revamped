import QtQuick

// One component's hold on a shared upstream panel (see PanelHost): held while
// `active`, released when inactive or destroyed.
QtObject {
    id: claim

    required property string name
    // Relative to the item's qml/ folder.
    required property string path
    property bool active: true
    property var instance: null
    property bool held: false

    function sync() {
        if (claim.active && !claim.held) {
            claim.held = true;
            claim.instance = PanelHost.acquire(claim.name, claim.path);
        } else if (!claim.active && claim.held) {
            claim.held = false;
            claim.instance = null;
            PanelHost.release(claim.name);
        }
    }

    onActiveChanged: claim.sync()
    Component.onCompleted: claim.sync()
    Component.onDestruction: {
        if (claim.held)
            PanelHost.release(claim.name);
    }
}

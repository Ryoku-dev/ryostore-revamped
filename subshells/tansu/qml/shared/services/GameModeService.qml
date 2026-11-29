pragma Singleton
import QtQuick
import shell.services as Ryoku

QtObject {
    readonly property bool enabled: Ryoku.Flags.gameMode
    readonly property bool loaded: true
    readonly property bool busy: false
    function toggle() { Ryoku.Flags.gameMode = !Ryoku.Flags.gameMode; }
    function set(want) { Ryoku.Flags.gameMode = want === true; }
}

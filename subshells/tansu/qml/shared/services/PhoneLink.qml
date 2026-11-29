import Quickshell
pragma Singleton
import QtQuick
import shell.services as Ryoku
import "."

Singleton {
    id: root
    property var panel: null

    function openLauncher(screen) {
        if (root.panel) root.panel.dismissForSurface();
        const slice = screen ? Ryoku.ShellState.forScreen(screen) : Ryoku.ShellState.forActive();
        if (slice) slice.launcherOpen = true;
    }
}

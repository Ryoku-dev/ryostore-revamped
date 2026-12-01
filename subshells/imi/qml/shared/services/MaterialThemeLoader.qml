pragma Singleton

import QtQuick
import Quickshell

// The host theme daemon already applies the matugen palette to shell.services
// Theme, so there is nothing to load here. Light or dark, Ryoku or wallpaper
// colours and the scheme are Ryoku's: every control for them here opens
// Ryoku Settings › Appearance › Style instead.
Singleton {
    id: root

    function openStyleSettings() {
        Quickshell.execDetached(["ryoku-shell", "hub", "open", "style"]);
    }
}

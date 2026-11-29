pragma Singleton
import QtQuick
import shell.services as Ryoku
import Quickshell

QtObject {
    function lookup(appId) {
        if (!appId)
            return null;

        var e = DesktopEntries.byId(appId);
        if (!e && DesktopEntries.heuristicLookup)
            e = DesktopEntries.heuristicLookup(appId);

        return e;
    }

    function iconSrc(name) {
        return Ryoku.Icons.path(name, "application-x-executable");
    }

    function appKind(id) {
        function any(list) {
            for (var i = 0; i < list.length; i++) if (c.indexOf(list[i]) >= 0) {
                return true;
            }
            return false;
        }

        var c = (id || "").toLowerCase();
        if (any(["kitty", "alacritty", "foot", "wezterm", "ghostty", "konsole", "terminal", "xterm", "urxvt", "terminator", "tilix", "ptyxis"]))
            return "terminal";

        if (c === "zen" || any(["firefox", "chromium", "chrome", "brave", "zen-browser", "zen_browser", "vivaldi", "librewolf", "floorp", "waterfox", "opera", "epiphany", "falkon", "helium", "thorium", "microsoft-edge", "qutebrowser"]))
            return "browser";

        if (any(["nautilus", "dolphin", "thunar", "nemo", "pcmanfm", "caja", "krusader"]))
            return "files";

        if (any(["code", "codium", "cursor", "dev.zed", "kate", "gedit", "sublime", "geany", "neovide", "emacs", "jetbrains", "pycharm", "intellij", "clion", "webstorm"]))
            return "editor";

        return "";
    }

}

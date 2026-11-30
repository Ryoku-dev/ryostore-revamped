# Keybindings

Ryoku owns the global defaults. This package never installs an upstream compositor keymap.
Ported commands are available actions; custom chords must be added through Ryoku Settings > Windows > Keyboard shortcuts.
Unported definitions below are audit findings, not working shortcut claims.

| Chord | Command | Disposition | Reason |
| --- | --- | --- | --- |
| SUPER+W | ryogami wallpaper ui | platform | Owned by Ryoku; do not register or replace it in a subshell. |
| SUPER+V | ryoku-shell clipboard | platform | Owned by Ryoku; do not register or replace it in a subshell. |
| SUPER+ESCAPE | ryoku-shell quicksettings | platform | Owned by Ryoku; do not register or replace it in a subshell. |
| SUPER+COMMA | ryoku-shell hub open | platform | Owned by Ryoku; do not register or replace it in a subshell. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |

## Upstream definitions

### qml/gokko/models/BarModel.qml

- L127 `+ &quot;, touchpad = { natural_scroll = &quot; + b(tpNatural) + &quot;, tap_to_click = &quot; + b(tpTap) + &quot;, disable_while_typing = &quot; + b(tpDwt)`; keys: dynamic (2b1c69c391e7f05b)
- L764 `+ &quot;active=${rest##*:}; r2=${rest%:*}; type=${r2##*:}; name=${r2%:*}; &quot;`; keys: dynamic (0e3ee0b3026d9bed)
- L1023 `+ &quot;fail() { m=$(printf &#x27;%s\\n&#x27; \&quot;$1\&quot; \| grep -iE &#x27;fail\|error\|not available\|timeout\|rejected\|canceled&#x27; \| tail -n1); &quot;`; keys: dynamic (db6988bffc97e108)
- L1355 `+ &quot;else notify-send -a macbar &#x27;Screen Recording Failed&#x27; \&quot;$(grep -v &#x27;^\\s*$&#x27; \&quot;${XDG_RUNTIME_DIR:-/tmp}/macbar-recorder.log\&quot; 2&gt;/dev/null \| tail -n 2)\&quot;; fi&quot;, &quot;sh&quot;, root.recordFile]);`; keys: dynamic (7488dfba54c95c69)

### qml/gokko/widgets/DesktopWidgets.qml

- L301 `+ &quot;d=\&quot;$1/images\&quot;; mkdir -p \&quot;$d\&quot; \|\| { echo &#x27;ERR:cannot create the images folder&#x27;; exit 0; }; &quot;`; keys: dynamic (cde22fb01346b089)
- L481 `+ &quot;if [ -n \&quot;$gp\&quot; ]; then jq -nc --arg p \&quot;$gp\&quot; &#x27;{plainLyrics:$p}&#x27;; &quot;`; keys: dynamic (149ddc6095a474d9)
- L482 `+ &quot;elif [ -n \&quot;$r\&quot; ]; then printf &#x27;%s&#x27; \&quot;$r\&quot;; else printf &#x27;{}&#x27;; fi&quot;,`; keys: dynamic (a7c4fa601809e21c)

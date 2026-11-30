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
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Not a shortcut: a line of a shell command string that the pattern inventory matches. This file registers no global shortcut. |
| dynamic / unnamed | not ported | excluded | Window-local Qt Shortcut (Qt.WindowShortcut, enabled only while the Control Center is open) that opens its own search. It is never a global chord, so there is nothing to port to Ryoku&#x27;s keyboard settings. |
| CTRL+K | not ported | excluded | Window-local Qt Shortcut (Qt.WindowShortcut, enabled only while the Control Center is open) that opens its own search. It is never a global chord, so there is nothing to port to Ryoku&#x27;s keyboard settings. |

## Upstream definitions

### qml/Theme.qml

- L396 `+ JSON.stringify({ path: &quot;qsbar.layout&quot;, value: v }) + &quot;\n&quot;`; keys: dynamic (f8a0481f4f88c5eb)
- L1734 `+ &quot;f=/sys/devices/system/cpu/cpu0/cpufreq/cpuinfo_max_freq; [[ -r $f ]] &amp;&amp; { IFS= read -r v &lt; \&quot;$f\&quot;; [[ $v =~ ^[0-9]+$ ]] &amp;&amp; max=$((v / 1000)); }; &quot;`; keys: dynamic (d81c5d84947e8363)
- L1737 `+ &quot;f=/sys/devices/system/cpu/cpu0/thermal_throttle/package_throttle_count; [[ -r $f ]] &amp;&amp; { IFS= read -r v &lt; \&quot;$f\&quot;; [[ $v =~ ^[0-9]+$ ]] &amp;&amp; throttle=$v; }; &quot;`; keys: dynamic (8047496bd8dac19b)
- L1768 `+ &quot;for sensor in \&quot;${busy%/gpu_busy_percent}\&quot;/hwmon/hwmon*/temp1_input; do &quot;`; keys: dynamic (bf9a0f1125e8b15b)
- L1782 `+ &quot;label_file=${input%_input}_label; label=&#x27;&#x27;; [[ -r $label_file ]] &amp;&amp; IFS= read -r label &lt; \&quot;$label_file\&quot;; value=$((raw / 1000)); &quot;`; keys: dynamic (8efd210eab10756e)
- L1783 `+ &quot;case $label in &#x27;Package id 0&#x27;\|Tctl\|Tdie\|&#x27;CPU Package&#x27;\|CPU) cpu=$value; max_file=${input%_input}_max; crit_file=${input%_input}_crit; &quot;`; keys: dynamic (394e192fb758f588)
- L1784 `+ &quot;[[ -r $max_file ]] &amp;&amp; { IFS= read -r v &lt; \&quot;$max_file\&quot;; [[ $v =~ ^[0-9]+$ ]] &amp;&amp; cpu_max=$((v / 1000)); }; &quot;`; keys: dynamic (8623bf4f938333ca)
- L1785 `+ &quot;[[ -r $crit_file ]] &amp;&amp; { IFS= read -r v &lt; \&quot;$crit_file\&quot;; [[ $v =~ ^[0-9]+$ ]] &amp;&amp; cpu_crit=$((v / 1000)); };; &quot;`; keys: dynamic (67546b521ac50b6a)
- L1788 `+ &quot;input=${label_file%_label}_input; [[ -r $input ]] \|\| continue; IFS= read -r raw &lt; \&quot;$input\&quot;; [[ $raw =~ ^[0-9]+$ ]] \|\| continue; nvme=$((raw / 1000)); &quot;`; keys: dynamic (876990ff1806fbdf)
- L1789 `+ &quot;max_file=${input%_input}_max; crit_file=${input%_input}_crit; [[ -r $max_file ]] &amp;&amp; { IFS= read -r v &lt; \&quot;$max_file\&quot;; [[ $v =~ ^[0-9]+$ ]] &amp;&amp; nvme_max=$((v / 1000)); }; &quot;`; keys: dynamic (6cd2d8cde99620be)
- L1790 `+ &quot;[[ -r $crit_file ]] &amp;&amp; { IFS= read -r v &lt; \&quot;$crit_file\&quot;; [[ $v =~ ^[0-9]+$ ]] &amp;&amp; nvme_crit=$((v / 1000)); }; break; done;; &quot;`; keys: dynamic (1b304fa3fee9f6c1)
- L1795 `+ &quot;[[ $raw =~ ^[0-9]+$ ]] &amp;&amp; { cpu=$((raw / 1000)); break; };; esac; done; fi; &quot;`; keys: dynamic (ae96b53df28899b8)
- L2196 `+ &quot;gsr-cli -ipc \&quot;${XDG_RUNTIME_DIR:-/tmp}/ryoku-gsr.sock\&quot; status &gt;/dev/null 2&gt;&amp;1 \|\| exit 1; &quot;`; keys: dynamic (82d4f3dd705d4e0a)
- L2197 `+ &quot;cat \&quot;${RYOKU_STATE_PATH:-$HOME/.local/state/ryoku}/recorder-status.json\&quot; 2&gt;/dev/null&quot;]`; keys: dynamic (6edf01602be6326a)
- L3090 `+ JSON.stringify({ path: &quot;audio.boost&quot;, value: audioBoost }) + &quot;\n&quot;`; keys: dynamic (4ed59fca90aa3a87)

### qml/controlcenter/ControlCenter.qml

- L201 `Shortcut {`; keys: dynamic (fd6bd6b443bd97cc)
- L202 `sequence: &quot;Ctrl+K&quot;`; keys: CTRL+K (3f7ca63bf9edb941)

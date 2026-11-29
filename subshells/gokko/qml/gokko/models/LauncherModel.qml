import gokko
import QtQuick
import QtQuick.Effects
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Services.UPower
import Quickshell.Services.Pipewire
import Quickshell.Services.Mpris
import Quickshell.Services.Notifications
import shell.services as Shell
import shell.barkit as BarKit
import "../lib/EmojiData.js" as EmojiData
import "../lib/I18n.js" as I18n
import "../lib/Fonts.js" as Fonts
import gokko as MacParts

Appearance {
    id: root

    property string launcherMonitor: ""
    property bool launcherOpenRequested: false
    property string launcherQuery: ""
    property string spotWant: "home"
    property int spotRequest: 0
    readonly property bool use24h: Preferences.get("use24h", true)
    readonly property bool clipHistory: Preferences.get("clipHistory", true)
    readonly property bool clipAutoPaste: Preferences.get("clipAutoPaste", true)
    readonly property var appUsage: Preferences.get("appUsage", ({
    }))
    readonly property var emojiRecent: Preferences.get("emojiRecent", [])
    property string fileQuery: ""
    property string fileSearchFor: ""
    property bool fileSearchPending: false
    property var fileHits: []
    property string pendingWindow: ""
    readonly property var refPal: palette
    readonly property var refPanelPal: palette
    // ═════════════ CLIPBOARD HISTORY + EMOJI (Spotlight panels) ═════════════
    // History comes from cliphist; its `wl-paste --watch` watchers are started here (unless you already run them), and every
    // new entry also gets a timestamp in ~/.cache/macbar/clip-times so the list can say "Copied 4:11 pm".
    property string clipState: "unknown"
    // unknown | ok | external | missing
    property var clipEntries: []
    // newest first
    property bool clipLoading: false
    readonly property string clipDir: Quickshell.env("HOME") + "/.cache/macbar"
    // the system's default colour emoji font (asked from fontconfig); Noto Color Emoji until that answers
    property string emojiFont: "Noto Color Emoji"
    readonly property string clipStoreCmd: "cliphist store; id=$(cliphist list | head -n1 | cut -f1); t=\"$HOME/.cache/macbar/clip-times\"; " + "[ -n \"$id\" ] && [ \"$id\" != \"$(tail -n1 \"$t\" 2>/dev/null | cut -f1)\" ] && printf '%s\\t%s\\n' \"$id\" \"$(date +%s)\" >> \"$t\""
    readonly property string clipListCmd: ["if ! command -v cliphist >/dev/null 2>&1; then echo '@@MISSING@@'; exit 0; fi", "d=\"$HOME/.cache/macbar\"; mkdir -p \"$d/clip\"; t=\"$d/clip-times\"; touch \"$t\"", "l=$(mktemp); cliphist list 2>/dev/null | head -n 300 > \"$l\"", "awk -F'\\t' -v now=\"$(date +%s)\" 'FILENAME==ARGV[1]{s[$1]=1;next} !($1 in s){print $1\"\\t\"now}' \"$t\" \"$l\" >> \"$t\"", "tail -n 3000 \"$t\" > \"$t.tmp\" && mv \"$t.tmp\" \"$t\"", "awk -F'\\t' '$2 ~ /^\\[\\[ binary data/ {print $1}' \"$l\" | head -n 30 | while read -r id; do [ -s \"$d/clip/$id.img\" ] || cliphist decode \"$id\" > \"$d/clip/$id.img\" 2>/dev/null; done", "find \"$d/clip\" -type f -mtime +3 -delete 2>/dev/null", "cat \"$l\"; echo '@@TIMES@@'; cat \"$t\"; rm -f \"$l\""].join("\n")
    // paste into the app that had focus before Spotlight (terminals paste with Ctrl+Shift+V)
    property var pasteFn: null
    // emoji: search by name / keyword, categories, recents
    // Data comes from the system's own Unicode files when they exist (emoji-test.txt = every emoji with its official name and
    // category, CLDR annotations = search keywords), so it always matches your installed emoji font. EmojiData.js is the fallback.
    property var emojiList: EmojiData.list
    property string emojiSource: "bundled"
    property bool emojiTried: false
    readonly property var emojiIndex: {
        var m = {
        }, L = root.emojiList;
        for (var i = 0; i < L.length; i++) m[L[i][0]] = L[i]
        return m;
    }
    readonly property string emojiLoadCmd: ["t=''; for f in /usr/share/unicode/emoji/emoji-test.txt /usr/share/unicode/ucd/emoji/emoji-test.txt /usr/share/unicode-emoji/emoji-test.txt /usr/local/share/unicode/emoji/emoji-test.txt \"$HOME/.local/share/unicode/emoji-test.txt\"; do [ -r \"$f\" ] && { t=\"$f\"; break; }; done", "[ -z \"$t\" ] && t=$(find /usr/share /usr/local/share -maxdepth 6 -name emoji-test.txt 2>/dev/null | head -n1)", "[ -z \"$t\" ] && { echo '@@NONE@@'; exit 0; }", "echo '@@TEST@@'; grep -E '^(# (sub)?group:|[0-9A-F])' \"$t\"", "echo '@@CLDR@@'", "for d in annotations annotationsDerived; do f=''; for b in /usr/share/unicode/cldr/common /usr/share/unicode-cldr/common /usr/share/cldr/common /usr/share/unicode/cldr; do [ -r \"$b/$d/en.xml\" ] && { f=\"$b/$d/en.xml\"; break; }; done", "  [ -z \"$f\" ] && f=$(find /usr/share /usr/local/share -maxdepth 7 -path \"*/$d/en.xml\" 2>/dev/null | head -n1)", "  [ -n \"$f\" ] && grep -h '<annotation ' \"$f\"; done; true"].join("\n")
    readonly property var appList: {
        var vals = DesktopEntries.applications.values, out = [];
        for (var i = 0; i < vals.length; i++) if (!vals[i].noDisplay) {
            out.push(vals[i]);
        }
        out.sort(function(a, b) {
            return a.name.localeCompare(b.name);
        });
        return out;
    }
    readonly property var appCats: [["Game", "Games"], ["Office", "Productivity & Finance"], ["Finance", "Productivity & Finance"], ["Network", "Internet & Social"], ["WebBrowser", "Internet & Social"], ["Development", "Developer Tools"], ["Graphics", "Graphics & Design"], ["AudioVideo", "Music & Video"], ["Audio", "Music & Video"], ["Video", "Music & Video"], ["Education", "Education & Science"], ["Science", "Education & Science"], ["Settings", "System"], ["System", "System"], ["Utility", "Utilities"]]
    readonly property var catOrder: ["Games", "Productivity & Finance", "Internet & Social", "Developer Tools", "Graphics & Design", "Music & Video", "Education & Science", "Utilities", "System"]
    readonly property var appSections: {
        var list = appList, usage = appUsage, i, j;
        var used = list.filter(function(e) {
            return (usage[e.id] || 0) > 0;
        });
        used.sort(function(a, b) {
            return (usage[b.id] || 0) - (usage[a.id] || 0);
        });
        var sug = used.slice(0, 10);
        for (i = 0; i < list.length && sug.length < 5; i++) {
            var dup = false;
            for (j = 0; j < sug.length; j++) if (sug[j].id === list[i].id) {
                dup = true;
                break;
            }
            if (!dup)
                sug.push(list[i]);

        }
        var map = {
        };
        for (i = 0; i < list.length; i++) {
            var cat = appCategory(list[i]);
            if (!map[cat])
                map[cat] = [];

            map[cat].push(list[i]);
        }
        var secs = [{
            "name": "Suggestions",
            "apps": sug
        }];
        for (i = 0; i < catOrder.length; i++) if (map[catOrder[i]]) {
            secs.push({
            "name": catOrder[i],
            "apps": map[catOrder[i]]
        });
        }
        return secs;
    }

    signal launcherDismissed()

    function lookup(id) {
        return Applications.lookup(id);
    }

    function iconSrc(name) {
        return Applications.iconSrc(name);
    }

    function sh(cmd) {
        Quickshell.execDetached(["sh", "-c", cmd]);
    }

    function openSettings() {
        if (hub)
            hub.openSettings("launcher");

    }

    function lockScreen() {
        Shell.SessionActions.run("lock");
    }

    function sleepMachine() {
        Shell.SessionActions.run("suspend");
    }

    function logOut() {
        Shell.SessionActions.run("logout");
    }

    function updateFileSearch(q) {
        fileQuery = q;
        fileHits = [];
        fileSearchPending = true;
        fileDebounce.restart();
    }

    function clipStart() {
        clipWatchText.running = false;
        clipWatchImg.running = false;
    }

    function clipRefresh() {
        if (clipLoading)
            return ;

        clipLoading = true;
        clipListProc.running = true;
    }

    function clipWhen(ts) {
        if (!ts)
            return "";

        var d = new Date(ts * 1000), n = new Date();
        var tm = Qt.formatDateTime(d, root.use24h ? "HH:mm" : "h:mm ap");
        var today = new Date(n.getFullYear(), n.getMonth(), n.getDate()).getTime();
        var day = new Date(d.getFullYear(), d.getMonth(), d.getDate()).getTime();
        if (day === today)
            return "Copied " + tm;

        if (day === today - 8.64e+07)
            return "Copied Yesterday, " + tm;

        return I18n.tr("Copied ") + I18n.locale().toString(d, "d MMM") + ", " + tm;
    }

    function clipEntry(id, txt, ts) {
        var en = {
            "id": id,
            "text": txt,
            "kind": "text",
            "title": txt,
            "label": I18n.tr("Text"),
            "host": "",
            "thumb": "",
            "color": ""
        };
        var m = /^\[\[ binary data ([\d.]+ \w+) (\w+) (\d+x\d+) \]\]$/.exec(txt);
        if (m) {
            en.kind = "image";
            en.title = "Image " + m[3].replace("x", "\u00D7");
            en.label = "Image \u2022 " + m[2].toUpperCase() + " \u2022 " + m[1];
            en.thumb = "file://" + clipDir + "/clip/" + id + ".img";
        } else if (/^(https?|ftp):\/\/\S+$/i.test(txt) || /^www\.\S+\.\S+$/i.test(txt)) {
            en.kind = "url";
            en.host = txt.replace(/^[a-z]+:\/\//i, "").split(/[\/?#]/)[0];
            en.label = "URL \u2022 " + en.host;
        } else if (/^#([0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})$/i.test(txt)) {
            en.kind = "color";
            en.color = txt;
            en.label = "Color";
        }
        var w = clipWhen(ts);
        en.sub = en.label + (w !== "" ? " \u2022 " + w : "");
        return en;
    }

    function clipParse(out) {
        var parts = out.split("@@TIMES@@\n");
        var lines = parts[0].split("\n"), tl = (parts[1] || "").split("\n"), times = {
        }, res = [], i;
        for (i = 0; i < tl.length; i++) {
            var p = tl[i].split("\t");
            if (p.length >= 2)
                times[p[0]] = parseInt(p[1]);

        }
        for (i = 0; i < lines.length; i++) {
            var tab = lines[i].indexOf("\t");
            if (tab < 1)
                continue;

            var id = lines[i].substring(0, tab);
            res.push(clipEntry(id, lines[i].substring(tab + 1), times[id] || 0));
        }
        return res;
    }

    function clipRunner(en) {
        return function() {
            root.clipPick(en, undefined);
        };
    }

    function clipFiltered(q) {
        q = (q || "").trim().toLowerCase();
        var src = clipEntries, out = [];
        for (var i = 0; i < src.length && out.length < 150; i++) {
            var en = src[i];
            if (q !== "" && en.text.toLowerCase().indexOf(q) < 0 && en.label.toLowerCase().indexOf(q) < 0)
                continue;

            var it = {
            };
            for (var k in en) it[k] = en[k]
            it.confirm = false;
            it.run = clipRunner(en);
            out.push(it);
        }
        return out;
    }

    function clipPick(en, paste) {
        var id = parseInt(en.id);
        if (isNaN(id))
            return ;

        sh("cliphist decode " + id + " | wl-copy");
        if (paste === undefined ? clipAutoPaste : paste)
            pasteSoon();

    }

    // a clipboard entry dropped on the desktop: open it (image → viewer, URL → browser, text → editor)
    function clipOpen(en) {
        var id = parseInt(en.id);
        if (isNaN(id))
            return ;

        if (en.kind === "url") {
            Quickshell.execDetached(["xdg-open", /^www\./i.test(en.text) ? "https://" + en.text : en.text]);
            return ;
        }
        var ext = en.kind === "image" ? (/(png|jpe?g|webp|gif|bmp)/i.exec(en.label) || ["png"])[0].toLowerCase() : "txt";
        Quickshell.execDetached(["sh", "-c", 'd="${XDG_RUNTIME_DIR:-/tmp}/macshell-clip"; mkdir -p "$d"; f="$d/clip-$1.$2"; cliphist decode "$1" > "$f" && exec xdg-open "$f"', "sh", String(id), ext]);
    }

    function clipDelete(en) {
        if (!en)
            return ;

        var id = parseInt(en.id);
        if (isNaN(id))
            return ;

        clipEntries = clipEntries.filter(function(x) {
            return x.id !== en.id;
        });
        sh("printf '%s\\t\\n' " + id + " | cliphist delete; rm -f \"$HOME/.cache/macbar/clip/" + id + ".img\"");
    }

    function clipClear() {
        clipEntries = [];
        sh("cliphist wipe; rm -f \"$HOME/.cache/macbar/clip-times\" \"$HOME/.cache/macbar/clip/\"*");
    }

    function pasteSoon() {
        const focused = macWm.focusedClient;
        const terminal = focused && Applications.appKind(focused["class"]) === "terminal";
        pasteFn = function pasteFn() {
            const command = ["wtype", "-M", "ctrl"];
            if (terminal)
                command.push("-M", "shift");

            command.push("-k", "v");
            if (terminal)
                command.push("-m", "shift");

            command.push("-m", "ctrl");
            Quickshell.execDetached(command);
        };
        pasteTimer.restart();
    }

    function emojiEnsure() {
        if (emojiTried)
            return ;

        emojiTried = true;
        emojiLoadProc.running = true;
    }

    function emojiLoad(out) {
        function unesc(x) {
            return x.replace(/&quot;/g, "\"").replace(/&apos;/g, "'").replace(/&lt;/g, "<").replace(/&gt;/g, ">").replace(/&amp;/g, "&");
        }

        var iT = out.indexOf("@@TEST@@\n"), iC = out.indexOf("@@CLDR@@\n");
        if (iT < 0 || iC < iT)
            return ;
 // no emoji-test.txt on this system: keep EmojiData.js
        var testTxt = out.substring(iT + 9, iC), cldrTxt = out.substring(iC + 9), m, i;
        var kw = {
        }, re = /<annotation cp="([^"]+)"( type="tts")?>([^<]*)<\/annotation>/g;
        while ((m = re.exec(cldrTxt)) !== null) {
            if (m[2])
                continue;

            var key = m[1].replace(/\uFE0F/g, "");
            kw[key] = (kw[key] ? kw[key] + " | " : "") + unesc(m[3]);
        }
        var cats = {
            "Smileys & Emotion": 0,
            "People & Body": 1,
            "Animals & Nature": 2,
            "Food & Drink": 3,
            "Travel & Places": 4,
            "Activities": 5,
            "Objects": 6,
            "Symbols": 7,
            "Flags": 8
        };
        var cat = -1, list = [], lines = testTxt.split("\n");
        for (i = 0; i < lines.length; i++) {
            var ln = lines[i];
            if (ln.charAt(0) === "#") {
                m = /^# group: (.+)$/.exec(ln);
                if (m)
                    cat = cats[m[1].trim()] !== undefined ? cats[m[1].trim()] : -1;
 // "Component" (skin tones, hair) -> skipped
                continue;
            }
            if (cat < 0)
                continue;

            m = /^[0-9A-F ]+;\s*(\S+)\s*#\s*(\S+)\s+E\d+(?:\.\d+)?\s+(.+)$/.exec(ln);
            if (!m || m[1] !== "fully-qualified")
                continue;

            var name = m[3].trim();
            if (name.indexOf("skin tone") >= 0)
                continue;
 // tone variants would triple the grid; the base emoji is kept
            var extra = (kw[m[2].replace(/\uFE0F/g, "")] || "").replace(/ \| /g, " ");
            list.push([m[2], name, extra, cat, (name + " " + extra).toLowerCase()]);
        }
        if (list.length < 800)
            return ;
 // looks wrong, keep the bundled list
        root.emojiList = list;
        root.emojiSource = "system";
    }

    function emojiItems(q, cat) {
        var L = root.emojiList, out = [], i;
        q = (q || "").trim().toLowerCase();
        if (q !== "") {
            var hits = [];
            for (i = 0; i < L.length; i++) {
                var p = L[i][4].indexOf(q);
                if (p < 0)
                    continue;

                var nm = L[i][1].toLowerCase();
                // exact name, name starts with it, exact keyword (e.g. "smile" -> grinning face), a word of the name, anything else
                hits.push([nm === q ? 0 : (nm.indexOf(q) === 0 ? 1 : ((" " + L[i][2] + " ").indexOf(" " + q + " ") >= 0 ? 2 : (nm.indexOf(" " + q) >= 0 ? 3 : (p === 0 ? 4 : 5)))), i]);
            }
            hits.sort(function(a, b) {
                return a[0] - b[0] || a[1] - b[1];
            });
            for (i = 0; i < hits.length && i < 240; i++) out.push(L[hits[i][1]])
            return out;
        }
        if (cat === 0) {
            for (i = 0; i < emojiRecent.length; i++) if (emojiIndex[emojiRecent[i]]) {
                out.push(emojiIndex[emojiRecent[i]]);
            }
            return out;
        }
        for (i = 0; i < L.length; i++) if (L[i][3] === cat - 1) {
            out.push(L[i]);
        }
        return out;
    }

    function emojiPick(en) {
        if (!en)
            return ;

        var r = [en[0]];
        for (var i = 0; i < emojiRecent.length && r.length < 24; i++) if (emojiRecent[i] !== en[0]) {
            r.push(emojiRecent[i]);
        }
        Preferences.update({
            "emojiRecent": r
        });
        Quickshell.execDetached(["sh", "-c", "printf %s \"$1\" | wl-copy", "sh", en[0]]);
        if (clipAutoPaste)
            pasteSoon();

    }

    function appCategory(e) {
        var c = e.categories || [];
        for (var i = 0; i < appCats.length; i++) for (var j = 0; j < c.length; j++) if (c[j] === appCats[i][0]) {
            return appCats[i][1];
        }
        return "Utilities";
    }

    function searchApps(q) {
        q = (q || "").trim().toLowerCase();
        if (q === "")
            return [];

        var list = appList, hits = [];
        for (var i = 0; i < list.length; i++) {
            var e = list[i], n = e.name.toLowerCase(), sc = 0;
            if (n === q) {
                sc = 100;
            } else if (n.indexOf(q) === 0) {
                sc = 80;
            } else if (n.indexOf(" " + q) >= 0) {
                sc = 60;
            } else if (n.indexOf(q) >= 0) {
                sc = 40;
            } else if ((e.genericName || "").toLowerCase().indexOf(q) >= 0) {
                sc = 25;
            } else if ((e.comment || "").toLowerCase().indexOf(q) >= 0) {
                sc = 10;
            } else {
                var kw = e.keywords || [];
                for (var k = 0; k < kw.length; k++) if (String(kw[k]).toLowerCase().indexOf(q) >= 0) {
                    sc = 15;
                    break;
                }
            }
            if (sc > 0)
                hits.push({
                "e": e,
                "s": sc + Math.min(appUsage[e.id] || 0, 20)
            });

        }
        hits.sort(function(a, b) {
            return b.s - a.s;
        });
        return hits.map(function(h) {
            return h.e;
        });
    }

    function appSearchSection(q) {
        // A single-letter search can match hundreds of desktop entries.
        // Rendering every matching icon in a QML Repeater stalls input.
        var r = searchApps(q);
        if (r.length > 48)
            r = r.slice(0, 48);

        return r.length > 0 ? [{
            "name": "Top Hits",
            "apps": r
        }] : [];
    }

    function launchApp(e) {
        var u = {
        };
        for (var k in appUsage) u[k] = appUsage[k]
        u[e.id] = (u[e.id] || 0) + 1;
        Preferences.update({
            "appUsage": u
        });
        e.execute();
    }

    function appRunner(e) {
        return function() {
            launchApp(e);
        };
    }

    function appItems(q, limit) {
        var r = searchApps(q), out = [];
        for (var i = 0; i < r.length && i < limit; i++) out.push({
            "title": r[i].name,
            "sub": r[i].genericName || I18n.tr("Application"),
            "icon": iconSrc(r[i].icon),
            "glyph": "",
            "confirm": false,
            "run": appRunner(r[i])
        })
        return out;
    }

    function actionItems(q) {
        var all = [{
            "title": I18n.tr("Lock Screen"),
            "glyph": "lock",
            "run": function() {
                root.lockScreen();
            }
        }, {
            "title": I18n.tr("Sleep"),
            "glyph": "moon",
            "run": function() {
                root.sleepMachine();
            }
        }, {
            "title": I18n.tr("System Settings\u2026"),
            "glyph": "gear",
            "run": function() {
                openSettings();
            }
        }, {
            "title": I18n.tr("Log Out"),
            "glyph": "logout",
            "confirm": true,
            "run": function() {
                root.logOut();
            }
        }, {
            "title": I18n.tr("Restart"),
            "glyph": "restart",
            "confirm": true,
            "run": function() {
                Shell.SessionActions.run("reboot");
            }
        }, {
            "title": I18n.tr("Shut Down"),
            "glyph": "power",
            "confirm": true,
            "run": function() {
                Shell.SessionActions.run("shutdown");
            }
        }];
        var s = (q || "").trim().toLowerCase(), out = [];
        for (var i = 0; i < all.length; i++) {
            if (s !== "" && all[i].title.toLowerCase().indexOf(s) < 0)
                continue;

            out.push({
                "title": all[i].title,
                "sub": I18n.tr("Action"),
                "icon": "",
                "glyph": all[i].glyph,
                "confirm": all[i].confirm === true,
                "run": all[i].run
            });
        }
        return out;
    }

    function calcValue(expr) {
        function ws() {
            while (i < t.length && /\s/.test(t[i]))i++
        }

        function atom() {
            ws();
            if (t[i] === "+") {
                i++;
                return atom();
            }
            if (t[i] === "-") {
                i++;
                return -atom();
            }
            if (t[i] === "(") {
                i++;
                var v = sum();
                ws();
                if (t[i] !== ")")
                    throw 0;

                i++;
                return v;
            }
            var m = t.substring(i).match(/^(?:\d+(?:\.\d*)?|\.\d+)/);
            if (!m)
                throw 0;

            i += m[0].length;
            return Number(m[0]);
        }

        function term() {
            var v = atom();
            for (; ; ) {
                ws();
                var op = t[i];
                if (op !== "*" && op !== "/" && op !== "%")
                    break;

                i++;
                var r = atom();
                if ((op === "/" || op === "%") && r === 0)
                    throw 0;

                v = op === "*" ? v * r : (op === "/" ? v / r : v % r);
            }
            return v;
        }

        function sum() {
            var v = term();
            for (; ; ) {
                ws();
                var op = t[i];
                if (op !== "+" && op !== "-")
                    break;

                i++;
                var r = term();
                v = op === "+" ? v + r : v - r;
            }
            return v;
        }

        var t = String(expr || "").replace(/[xX×]/g, "*").replace(/÷/g, "/");
        if (!/^[0-9+\-*/%.()\s]+$/.test(t) || !/[0-9]/.test(t))
            return null;

        var i = 0;
        try {
            var v = sum();
            ws();
            return i === t.length && isFinite(v) ? v : null;
        } catch (e) {
            return null;
        }
    }

    function conversion(q) {
        var m = (q || "").trim().match(/^(-?\d+(?:\.\d+)?)\s*([a-z°]+)\s+(?:to|in)\s+([a-z°]+)$/i);
        if (!m)
            return null;

        var val = Number(m[1]), a = m[2].toLowerCase(), b = m[3].toLowerCase();
        var units = {
            "mm": ["len", 0.001],
            "cm": ["len", 0.01],
            "m": ["len", 1],
            "km": ["len", 1000],
            "in": ["len", 0.0254],
            "ft": ["len", 0.3048],
            "mi": ["len", 1609.34],
            "g": ["mass", 0.001],
            "kg": ["mass", 1],
            "lb": ["mass", 0.453592],
            "oz": ["mass", 0.0283495],
            "ml": ["vol", 0.001],
            "l": ["vol", 1],
            "gal": ["vol", 3.78541],
            "ms": ["time", 0.001],
            "s": ["time", 1],
            "min": ["time", 60],
            "h": ["time", 3600],
            "c": ["temp", 1],
            "°c": ["temp", 1],
            "f": ["temp", 1],
            "°f": ["temp", 1]
        };
        if (!units[a] || !units[b] || units[a][0] !== units[b][0])
            return null;

        var result;
        if (units[a][0] === "temp")
            result = (a === "f" || a === "°f") ? (val - 32) * 5 / 9 : val, result = (b === "f" || b === "°f") ? result * 9 / 5 + 32 : result;
        else
            result = val * units[a][1] / units[b][1];
        return {
            "title": Number(result.toPrecision(7)) + " " + b,
            "sub": I18n.tr("Unit conversion"),
            "glyph": "link",
            "run": function() {
                Quickshell.execDetached(["wl-copy", String(result)]);
            }
        };
    }

    function windowItems(q) {
        var out = [], s = (q || "").trim().toLowerCase();
        if (!s)
            return out;

        var ts = macWm.toplevels.values;
        for (var i = 0; i < ts.length && out.length < 4; i++) {
            var t = ts[i], o = t.lastIpcObject || {
            }, title = String(o.title || t.title || ""), cls = String(o["class"] || t.appId || ""), app = root.lookup(cls), label = title || app && app.name || cls;
            if ((label + " " + cls + " " + (app ? app.name : " ")).toLowerCase().indexOf(s) < 0)
                continue;

            var addr = String(o.address || t.address || "");
            (function(win, addr, workspace, cl, name, icon) {
                out.push({
                    "title": name,
                    "sub": I18n.tr("Open Window"),
                    "icon": icon || "",
                    "glyph": "layers",
                    "run": function() {
                        root.pendingWindow = win.address;
                        focusWindow.restart();
                    }
                });
            })(t, addr, o.workspace && o.workspace.id > 0 ? o.workspace.id : 0, cls, label, app ? root.iconSrc(app.icon) : "");
        }
        return out;
    }

    function fileItems(q) {
        var out = [];
        for (var i = 0; i < fileHits.length && out.length < 5; i++) {
            var path = fileHits[i];
            out.push({
                "title": path.substring(path.lastIndexOf("/") + 1) || path,
                "sub": path,
                "glyph": "folder",
                "run": (function(p) {
                    return function() {
                        Quickshell.execDetached(["xdg-open", p]);
                    };
                })(path)
            });
        }
        return out;
    }

    function homeItems(q) {
        var out = [], s = (q || "").trim().toLowerCase();
        if (s.indexOf("file ") === 0 || s.indexOf("find ") === 0) {
            var fq = s.replace(/^(file|find)\s+/, "").trim();
            if (fq !== "" && fileQuery !== fq)
                updateFileSearch(fq);

            out = fileItems(fq);
            if (out.length === 0)
                out.push({
                "title": fileSearchPending ? I18n.tr("Searching files…") : I18n.tr("No matching files"),
                "sub": I18n.tr("Files"),
                "glyph": "folder",
                "run": function() {
                }
            });

            return out;
        }
        if (s.length > 0)
            out = appItems(q, 4);

        var cv = conversion(s);
        if (cv) {
            out.unshift(cv);
        } else {
            var expr = s.replace(/^=\s*/, "");
            var v = calcValue(expr);
            if (v !== null && (s.charAt(0) === "=" || /[+*/%xX×÷()]/.test(s)))
                out.unshift({
                "title": String(Number(v.toPrecision(10))),
                "sub": I18n.tr("Calculator · Return to copy"),
                "glyph": "search",
                "run": function() {
                    Quickshell.execDetached(["wl-copy", String(v)]);
                }
            });

        }
        var wins = windowItems(q);
        for (var j = 0; j < wins.length && out.length < 6; j++) out.push(wins[j])
        var acts = actionItems(q);
        for (var k = 0; k < acts.length && out.length < 6; k++) if (acts[k].title.toLowerCase().indexOf(s) === 0) {
            out.push(acts[k]);
        }
        if (s.length > 0 && out.length < 7)
            out.push({
            "title": I18n.tr("Search the web for “") + q.trim() + "”",
            "sub": I18n.tr("Web Search · Return to open"),
            "glyph": "search",
            "run": function() {
                Quickshell.execDetached(["xdg-open", "https://search.brave.com/search?q=" + encodeURIComponent(q.trim())]);
            }
        });

        return out.slice(0, 8);
    }

    Component.onCompleted: emojiEnsure()
    onClipHistoryChanged: clipStart()

    WmBridge {
        id: macWm
    }

    Timer {
        id: focusWindow

        interval: 60
        onTriggered: macWm.focusWindow(root.pendingWindow)
    }

    SearchPalette {
        id: palette

        appearance: root
    }

    Process {
        id: fileSearchProc

        command: ["sh", "-c", "find \"$HOME\" -type f -iname \"*$1*\" -not -path '*/.cache/*' -not -path '*/.local/share/Trash/*' 2>/dev/null | head -n 8", "sh", root.fileQuery]
        onExited: {
            if (root.fileSearchFor !== root.fileQuery) {
                fileDebounce.restart();
            }
        }

        stdout: StdioCollector {
            onStreamFinished: {
                var a = text.trim().split("\n").filter(function(x) {
                    return x !== "";
                });
                if (root.fileSearchFor === root.fileQuery) {
                    root.fileHits = a;
                    root.fileSearchPending = false;
                } else {
                    fileDebounce.restart();
                }
            }
        }

    }

    Timer {
        id: fileDebounce

        interval: 260
        onTriggered: {
            if (root.fileQuery.length > 0 && !fileSearchProc.running) {
                root.fileSearchFor = root.fileQuery;
                root.fileSearchPending = true;
                fileSearchProc.running = true;
            }
        }
    }

    Process {
        running: true
        command: ["sh", "-c", "fc-match -f '%{family[0]}|%{color}' emoji 2>/dev/null"]

        stdout: StdioCollector {
            onStreamFinished: {
                var p = text.trim().split("|");
                if (p.length === 2 && p[0] !== "" && p[1].toLowerCase() === "true")
                    root.emojiFont = p[0];

            }
        }

    }

    Process {
        // look at real wl-paste processes only (`pgrep -f` also matched this very shell, so it always answered "external"
        // and the watchers below never started)

        id: clipProbe

        command: ["sh", "-c", "if ! command -v wl-paste >/dev/null 2>&1 || ! command -v cliphist >/dev/null 2>&1; then echo missing; exit 0; fi; " + "mkdir -p \"$HOME/.cache/macbar/clip\"; " + "ext=0; for p in $(pgrep -x wl-paste 2>/dev/null); do " + "if tr '\\0' ' ' < /proc/$p/cmdline 2>/dev/null | grep -q cliphist; then ext=1; fi; done; " + "if [ $ext = 1 ]; then echo external; else echo ok; fi"]

        stdout: StdioCollector {
            onStreamFinished: {
                root.clipState = text.trim();
                if (root.clipState === "ok") {
                    clipWatchText.running = true;
                    clipWatchImg.running = true;
                }
            }
        }

    }

    Process {
        id: clipWatchText

        command: ["wl-paste", "--type", "text", "--watch", "sh", "-c", root.clipStoreCmd, "sh"]
    }

    Process {
        id: clipWatchImg

        command: ["wl-paste", "--type", "image", "--watch", "sh", "-c", root.clipStoreCmd, "sh"]
    }

    Process {
        id: clipListProc

        command: ["sh", "-c", root.clipListCmd]

        stdout: StdioCollector {
            onStreamFinished: {
                root.clipLoading = false;
                if (text.indexOf("@@MISSING@@") === 0) {
                    root.clipState = "missing";
                    root.clipEntries = [];
                    return ;
                }
                root.clipEntries = root.clipParse(text);
            }
        }

    }

    Timer {
        id: pasteTimer

        interval: 230
        onTriggered: {
            if (root.pasteFn) {
                root.pasteFn();
            }
        }
    }

    Process {
        id: emojiLoadProc

        command: ["sh", "-c", root.emojiLoadCmd]

        stdout: StdioCollector {
            onStreamFinished: root.emojiLoad(text)
        }

    }

}

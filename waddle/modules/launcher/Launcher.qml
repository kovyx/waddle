import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.services
import qs.widgets
import "../../services/fuzzy.js" as F
import "../../services/calc.js" as Calc

Panel {
    id: win
    name: "launcher"
    floating: Config.o.launcher.position === "center"
    align: "left"
    boxWidth: th.px(Config.o.launcher.width)
    readonly property real rowH: th.px(52)
    readonly property real head: th.px(118)
    readonly property real listMax: rowH * Config.o.launcher.visibleRows
    maxHeight: head + listMax + th.px(14)
    boxHeight: head + (emoji ? listMax : Math.max(rowH * 2, Math.min(listMax, results.length * rowH))) + th.px(14)

    readonly property var modes: [
        { id: "apps", key: "", icon: "apps", name: "Apps", hint: "Search apps, or type a sum" },
        { id: "calc", key: "=", icon: "calculate", name: "Calculator", hint: "2^10, 15% * 80, sqrt(2) * pi" },
        { id: "clip", key: ";", icon: "content_paste", name: "Clipboard", hint: "Search what you copied" },
        { id: "emoji", key: ":", icon: "mood", name: "Emoji", hint: "penguin, sparkles, coffee" },
        { id: "run", key: ">", icon: "terminal", name: "Command", hint: "Run a command, Shift+Enter in a terminal" },
        { id: "do", key: "/", icon: "bolt", name: "Actions", hint: "Lock, dark mode, screenshot" },
        { id: "files", key: "~", icon: "folder", name: "Files", hint: "Find a file, Shift+Enter opens its folder" },
        { id: "win", key: "#", icon: "select_window", name: "Windows", hint: "Jump to an open window" },
        { id: "todo", key: "+", icon: "add_task", name: "To-do", hint: "Call mum tomorrow 17:30" },
        { id: "timer", key: "@", icon: "timer", name: "Timer", hint: "8m pizza" },
        { id: "web", key: "?", icon: "travel_explore", name: "Web", hint: "Search the web" }
    ]
    property string query: ""
    readonly property var mode: modes.find(m => m.key && query.startsWith(m.key)) ?? modes[0]
    readonly property bool emoji: mode.id === "emoji"
    readonly property string term: mode.key ? query.slice(1).trim() : query.trim()
    function setMode(m: var): void { field.text = m.key + (mode.key ? query.slice(1) : query); query = field.text; field.input.forceActiveFocus(); field.input.cursorPosition = field.text.length; }

    onOpened: { if (Panels.arg) { field.text = Panels.arg; query = Panels.arg; } field.input.forceActiveFocus(); }
    onModeChanged: if (mode.id === "clip") Clip.refresh();

    property var emojis: []
    FileView { id: emojiFile; path: win.emoji || win.emojis.length ? Quickshell.shellPath("assets/emoji.json") : ""; onLoaded: win.emojis = JSON.parse(text()) }

    property var found: []
    readonly property bool filing: mode.id === "files"
    onTermChanged: if (filing) seek.restart()
    onFilingChanged: { found = []; if (filing) seek.restart(); }
    Timer { id: seek; interval: 160; onTriggered: { rgp.running = false; if (win.term.length > 1) Qt.callLater(() => rgp.running = true); else win.found = []; } }
    Process { id: rgp; command: ["sh", "-c", 'd=$1; p=$2; { find "$d" -maxdepth 4 -type d -not -path "*/.*" 2>/dev/null | grep -iE -- "$p[^/]*$" | head -12 | sed "s|$|/|"; rg --files "$d" 2>/dev/null | grep -iE -- "$p[^/]*$" | head -60; }', "sh", Config.expand(Config.o.launcher.files), win.term.split(/\s+/).map(w => w.replace(/[.*+?^${}()|[\]\\]/g, "\\$&")).join("[^/]*")]
        stdout: StdioCollector { onStreamFinished: win.found = text.split("\n").filter(l => l) } }
    function fileIcon(f: string): string { return f.endsWith("/") ? "folder" : /\.(png|jpe?g|webp|gif|svg)$/i.test(f) ? "image" : /\.(mp4|mkv|webm|mov)$/i.test(f) ? "movie" : /\.(mp3|flac|ogg|opus|wav|m4a)$/i.test(f) ? "music_note" : /\.pdf$/i.test(f) ? "picture_as_pdf" : /\.(zip|tar|gz|xz|zst|7z)$/i.test(f) ? "folder_zip" : /\.(sh|py|js|ts|c|cpp|h|rs|go|lua|qml|html|css|json)$/i.test(f) ? "code" : "description"; }
    function sh(cmd: string, term: bool): void { Quickshell.execDetached(term ? [Config.o.launcher.terminal, "-e", "sh", "-c", cmd + '; echo; printf "[done, Enter closes] "; read -r _'] : ["sh", "-c", cmd]); }
    function calcRow(q: string): var {
        const v = Calc.units(q) ?? Calc.run(q);
        return v === null ? null : { glyph: "equal", title: v, sub: q + "  ·  Enter copies it", big: true, run: () => Quickshell.clipboardText = v };
    }
    readonly property var results: {
        const q = term;
        switch (mode.id) {
        case "calc": { const r = calcRow(q); return r ? [r] : []; }
        case "clip": return Clip.items.filter(i => !q || F.words(q, i.text) > 60).map(i => ({ glyph: i.image ? "image" : "notes", clip: i, title: i.image ? "Picture" : i.text, sub: i.image ? i.text.replace(/^\[\[ binary data | \]\]$/g, "") : "", run: () => Clip.copy(i) }));
        case "emoji": {
            if (!q) { const rec = Config.list(Store.s.recentEmoji), top = emojis.filter(e => rec.includes(e[0])).sort((a, b) => rec.indexOf(a[0]) - rec.indexOf(b[0])); return top.concat(emojis.filter(e => !rec.includes(e[0]))); }
            return emojis.map(e => [e, F.words(q, e[1])]).filter(x => x[1] > 0).sort((a, b) => b[1] - a[1]).slice(0, 160).map(x => x[0]);
        }
        case "run": return q ? [{ glyph: "terminal", title: q, sub: "Run it", run: () => sh(q, false), alt: () => sh(q, true) }, { glyph: "web_asset", title: "Run in " + Config.o.launcher.terminal, sub: q, run: () => sh(q, true) }] : [];
        case "do": return Actions.all.map(a => [a, q ? Math.max(F.words(q, a.name), F.words(q, a.words) * 0.7) : 1]).filter(x => x[1] > 0).sort((a, b) => b[1] - a[1]).map(x => ({ glyph: x[0].icon, title: x[0].name, sub: "", act: x[0], run: x[0].run }));
        case "files": return found.map(f => { const n = f.replace(/\/$/, ""); return { glyph: fileIcon(f), title: n.split("/").pop(), sub: n.slice(0, n.lastIndexOf("/")).replace(Config.home, "~"), run: () => Quickshell.execDetached(["xdg-open", n]), alt: () => Quickshell.execDetached(["xdg-open", n.slice(0, n.lastIndexOf("/"))]) }; });
        case "win": return Hypr.toplevels.map(t => [t, q ? Math.max(F.words(q, t.title ?? ""), F.words(q, t.wayland?.appId ?? "")) : 1]).filter(x => x[1] > 0).sort((a, b) => b[1] - a[1]).map(x => ({ app: x[0], icon: Apps.iconFor(x[0].wayland?.appId ?? ""), title: x[0].title, sub: "Workspace " + (x[0].workspace?.name ?? "?") + "  ·  Shift+Enter closes it", run: () => Hypr.focusWindow(x[0]), alt: () => Hypr.closeWindow(x[0]) }));
        case "todo": { const l = Notes.tasks.filter(t => !t.done).map(t => ({ glyph: "radio_button_unchecked", title: t.text, sub: "Enter ticks it off", run: () => Notes.toggle(t.id) })); if (q) { const d = Notes.when(q); l.unshift({ glyph: "add_task", title: d.text || q, sub: d.at ? "Remind me " + Qt.formatDateTime(new Date(d.at), "ddd d MMM, HH:mm") : "Add to the list", run: () => Notes.addTask(q) }); } return l; }
        case "timer": { const p = Timers.parse(q); return p.s ? [{ glyph: "timer", title: Timers.clock(p.s) + (p.name ? "  " + p.name : ""), sub: "Start this timer", big: true, run: () => Timers.count(p.s, p.name) }] : [{ glyph: "self_improvement", title: Timers.pomo ? "Stop the focus timer" : "Start the focus timer", sub: Config.o.timers.work + " minutes of work, " + Config.o.timers.rest + " of rest", run: () => Timers.pomo ? Timers.stop() : Timers.start() }].concat(Timers.counting ? [{ glyph: "timer_off", title: "Stop the timer", sub: Timers.clock(Timers.countLeft) + " left", run: () => Timers.stopCount() }] : []); }
        case "web": return q ? [{ glyph: "travel_explore", title: "Search for “" + q + "”", sub: Config.o.launcher.search.replace(/^https?:\/\//, "").split("/")[0], run: () => Qt.openUrlExternally(Config.o.launcher.search.replace("%s", encodeURIComponent(q))) }] : [];
        }
        const apps = Apps.search(q).map(e => ({ app: e, icon: e.icon, title: e.name, sub: Config.o.launcher.descriptions ? e.comment || e.genericName : "", run: () => Apps.launch(e) }));
        if (q && Config.o.launcher.inlineCalc && (Calc.looksLike(q) || Calc.units(q))) { const r = calcRow(q); if (r) apps.unshift(r); }
        if (q && apps.length < 4) for (const a of Actions.all) if (F.words(q, a.name) > 200) apps.push({ glyph: a.icon, title: a.name, sub: "Waddle", run: a.run });
        if (q && !apps.length) apps.push({ glyph: "travel_explore", title: "Search the web for “" + q + "”", sub: "Nothing here goes by that name", run: () => Qt.openUrlExternally(Config.o.launcher.search.replace("%s", encodeURIComponent(q))) });
        return apps;
    }
    onResultsChanged: { list.currentIndex = 0; grid.currentIndex = 0; }

    function go(r: var, alt: bool): void { if (!r) return; Panels.close(); (alt && r.alt ? r.alt : r.run)(); }
    function useEmoji(e: var): void {
        if (!e) return;
        Quickshell.clipboardText = e[0];
        Store.s.recentEmoji = [e[0], ...Config.list(Store.s.recentEmoji).filter(x => x !== e[0])].slice(0, 24);
        Panels.close();
        Quickshell.execDetached(["sh", "-c", 'sleep 0.25; printf %s "$1" | wl-copy; command -v wtype >/dev/null && wtype -- "$1"', "waddle", e[0]]);
    }
    function key(ev: var): void {
        const view = emoji ? grid : list, ctrl = ev.modifiers & Qt.ControlModifier, step = d => { view.currentIndex = Math.max(0, Math.min(view.count - 1, view.currentIndex + d)); };
        if (ev.key === Qt.Key_Down || (ctrl && (ev.key === Qt.Key_J || ev.key === Qt.Key_N))) step(emoji ? grid.cols : 1);
        else if (ev.key === Qt.Key_Up || (ctrl && (ev.key === Qt.Key_K || ev.key === Qt.Key_P))) step(emoji ? -grid.cols : -1);
        else if (emoji && ev.key === Qt.Key_Right) step(1);
        else if (emoji && ev.key === Qt.Key_Left) step(-1);
        else if (ev.key === Qt.Key_PageDown) step(emoji ? grid.cols * 4 : 6);
        else if (ev.key === Qt.Key_PageUp) step(emoji ? -grid.cols * 4 : -6);
        else if (ev.key === Qt.Key_Tab || ev.key === Qt.Key_Backtab) { const i = modes.indexOf(mode), n = modes.length; setMode(modes[(i + (ev.key === Qt.Key_Tab ? 1 : n - 1)) % n]); }
        else if (ev.key === Qt.Key_Return || ev.key === Qt.Key_Enter) { if (emoji) useEmoji(results[grid.currentIndex]); else go(results[list.currentIndex], !!(ev.modifiers & Qt.ShiftModifier)); }
        else if (ev.key === Qt.Key_Delete && mode.id === "clip" && (ev.modifiers & Qt.ShiftModifier)) { const i = list.currentIndex, r = results[i]; if (r) { Clip.remove(r.clip); list.currentIndex = Math.min(i, list.count - 1); } }
        else return;
        ev.accepted = true;
    }

    Field {
        id: field
        x: th.px(14); y: th.px(14); width: parent.width - th.px(28); height: th.px(50)
        icon: win.mode.icon; placeholder: win.mode.hint; fontSize: 16
        color: th.card
        onEdited: t => win.query = t
        input.Keys.onPressed: ev => win.key(ev)
    }
    Flow {
        id: chips
        x: th.px(14); y: th.px(74); width: parent.width - x * 2; spacing: th.px(6)
        Repeater {
            model: win.modes
            Tap {
                id: chip
                required property var modelData
                active: win.mode.id === modelData.id
                width: r.implicitWidth + th.px(18); height: th.px(30); radius: th.corner("chip", height / 2, height)
                onClicked: win.setMode(modelData)
                Row {
                    id: r; anchors.centerIn: parent; spacing: th.px(5)
                    Icon { icon: chip.modelData.icon; size: 16; fill: chip.active; color: chip.active ? th.accentInk : th.sub; anchors.verticalCenter: parent.verticalCenter }
                    Txt { visible: chip.active || win.boxWidth > th.px(700); text: chip.modelData.name; size: 12; font.weight: Font.DemiBold; color: chip.active ? th.accentInk : th.sub; anchors.verticalCenter: parent.verticalCenter }
                    Txt { visible: chip.modelData.key !== "" && !chip.active; text: chip.modelData.key; mono: true; size: 12; color: th.faint; anchors.verticalCenter: parent.verticalCenter }
                }
            }
        }
    }
    ListView {
        id: list
        visible: !win.emoji
        x: th.px(8); y: win.head; width: parent.width - th.px(16); height: Math.max(0, parent.height - y - th.px(8))
        clip: true; model: win.emoji ? [] : win.results
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: Math.max(1, Motion.fast); highlightMoveVelocity: -1; highlightResizeDuration: 0
        highlight: Rectangle { radius: th.corner("selection", th.radiusM, height); color: th.cardHover; Rectangle { width: th.px(3); height: parent.height * 0.44; radius: th.corner("marks", 2, width); color: th.accent; anchors.verticalCenter: parent.verticalCenter; x: th.px(3) } }
        delegate: Item {
            id: row
            required property var modelData
            required property int index
            readonly property bool current: ListView.isCurrentItem
            width: list.width; height: win.rowH
            property string pic: ""
            Component.onCompleted: if (modelData.clip?.image) Clip.thumb(modelData.clip, p => row.pic = p)
            Loader {
                id: ic
                x: th.px(14); anchors.verticalCenter: parent.verticalCenter; width: th.px(34); height: width
                sourceComponent: row.modelData.app ? appIcon : glyph
                Component { id: appIcon; AppIcon { size: 34; icon: row.modelData.icon; name: row.modelData.title; scale: row.current && Motion.moves ? 1.1 : 1; Behavior on scale { enabled: Motion.moves; Anim {} } } }
                Component { id: glyph; Rectangle { radius: th.corner("glyph", th.radiusS, height); color: row.current ? th.accent : th.card; Behavior on color { CFade {} } Icon { anchors.centerIn: parent; icon: row.modelData.glyph ?? "bolt"; size: 20; fill: row.current; color: row.current ? th.accentInk : th.text } Image { anchors.fill: parent; source: row.pic; visible: row.pic !== ""; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(96, 96); asynchronous: true } } }
            }
            Column {
                anchors { left: ic.right; leftMargin: th.px(12); right: parent.right; rightMargin: th.px(14); verticalCenter: parent.verticalCenter }
                spacing: 1
                Txt { width: parent.width; text: (row.modelData.title ?? "").replace(/\s+/g, " "); size: row.modelData.big ? 22 : 14; display: !!row.modelData.big; font.weight: row.modelData.big ? Font.Normal : Font.Medium }
                Txt { width: parent.width; visible: text !== ""; text: row.modelData.sub ?? ""; size: 11.5; color: th.sub }
            }
            MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onPositionChanged: list.currentIndex = row.index; onClicked: win.go(row.modelData, false) }
        }
        ScrollMark { flick: list }
    }
    GridView {
        id: grid
        visible: win.emoji
        readonly property int cols: Math.max(1, Math.floor(width / cellWidth))
        x: th.px(12); y: win.head; width: parent.width - th.px(24); height: Math.max(0, parent.height - y - th.px(8))
        cellWidth: Math.floor(width / Math.max(1, Math.floor(width / th.px(54)))); cellHeight: th.px(52)
        clip: true; model: win.emoji ? win.results : []
        boundsBehavior: Flickable.StopAtBounds
        highlightMoveDuration: Math.max(1, Motion.fast)
        highlight: Rectangle { radius: th.corner("emoji", th.radiusM, height); color: th.accentDim }
        delegate: Item {
            id: em
            required property var modelData
            required property int index
            width: grid.cellWidth; height: grid.cellHeight
            Text { anchors.centerIn: parent; text: em.modelData[0] ?? ""; font.pixelSize: th.px(27); font.family: "Noto Color Emoji"; scale: em.GridView.isCurrentItem && Motion.moves ? 1.22 : 1; Behavior on scale { enabled: Motion.moves; Anim {} } }
            MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onEntered: grid.currentIndex = em.index; onClicked: win.useEmoji(em.modelData) }
        }
        ScrollMark { flick: grid }
        WheelScroll { flick: grid }
    }
    Empty {
        visible: !win.results.length
        anchors.horizontalCenter: parent.horizontalCenter; y: win.head + th.px(10)
        width: parent.width - th.px(60)
        title: win.mode.id === "clip" ? (Clip.available ? "Nothing copied yet" : "cliphist is not installed") : win.mode.id === "calc" ? "Type a sum" : win.mode.hint
        Component.onCompleted: children[0].visible = false
    }
}

pragma Singleton
import QtQuick
import Quickshell
import qs.config
// Customise mode: which thing is picked, what may be changed about it, undo and redo.
// Styles live in skins.styles, one entry per surface or part ("controls", "controls/tiles/wifi"), with only what differs.
Singleton {
    id: root
    property bool on: false
    property bool right: false          // side of the screen the editor sits on
    property bool folded: false
    readonly property real room: folded ? 0 : Theme.px(372) + Theme.gap * 2
    property string target: "controls"
    property string kind: ""            // sort of element that was clicked last: button, slider…
    property string tab: "look"
    property string copied: ""
    readonly property string surface: target.split("/")[0]
    readonly property bool all: target === "all"

    // --- what there is
    readonly property var surfaces: [
        { id: "all", name: "Everything", icon: "select_all" },
        { id: "bar", name: "Bar", icon: "toolbar" },
        { id: "island", name: "Living island", icon: "pill" },
        { id: "dock", name: "Dock", icon: "dock_to_bottom" },
        { id: "controls", name: "Control centre", icon: "tune", panel: true },
        { id: "launcher", name: "Launcher", icon: "search", panel: true },
        { id: "notifications", name: "Notification centre", icon: "notifications", panel: true },
        { id: "calendar", name: "Calendar", icon: "calendar_month", panel: true },
        { id: "media", name: "Media player", icon: "album", panel: true },
        { id: "dash", name: "Dashboard", icon: "dashboard", panel: true },
        { id: "widget", name: "Desktop widgets", icon: "widgets" },
        { id: "popup", name: "Notification popups", icon: "chat_bubble", sample: true },
        { id: "osd", name: "Volume popup", icon: "volume_up", sample: true },
        { id: "menu", name: "Menus", icon: "menu_open", sample: true },
        { id: "tooltip", name: "Tooltips", icon: "tooltip", sample: true },
        { id: "session", name: "Power menu", icon: "power_settings_new", panel: true },
        { id: "overview", name: "Overview", icon: "overview_key", panel: true },
        { id: "radial", name: "Radial menu", icon: "donut_large", panel: true },
        { id: "switcher", name: "Window switcher", icon: "select_window", panel: true },
        { id: "lyrics", name: "Lyrics", icon: "lyrics", panel: true },
        { id: "wallpaper", name: "Wallpaper picker", icon: "wallpaper", panel: true },
        { id: "keys", name: "Shortcut list", icon: "keyboard", panel: true },
        { id: "arcade", name: "Arcade", icon: "sports_esports", panel: true },
        { id: "lock", name: "Lock screen", icon: "lock", sample: true },
        { id: "settings", name: "Settings window", icon: "settings" }
    ]
    readonly property var kinds: [
        { id: "tile", name: "Tiles", icon: "grid_view", corner: "tile", on: true },
        { id: "button", name: "Buttons", icon: "smart_button", corner: "button", on: true },
        { id: "iconButton", name: "Icon buttons", icon: "radio_button_checked", corner: "iconButton", on: true },
        { id: "bigSlider", name: "Big sliders", icon: "linear_scale", corner: "sliderThick", on: true, size: true },
        { id: "slider", name: "Thin sliders", icon: "sliders", corner: "slider", on: true, size: true },
        { id: "toggle", name: "Switches", icon: "toggle_on", corner: "toggle", on: true },
        { id: "segments", name: "Choice bars", icon: "view_week", corner: "segments", on: true },
        { id: "field", name: "Text fields", icon: "text_fields", corner: "field", on: true },
        { id: "row", name: "Rows and the rest", icon: "table_rows", corner: "row", on: true }
    ]
    readonly property var blockNames: ({
        controls: { me: "Name and buttons", tiles: "Tiles", shortcuts: "Shortcuts", sliders: "Sliders", music: "Music", line: "Line", space: "Empty space" },
        calendar: { clock: "Clock", month: "Month", plans: "Plans" }, media: { song: "Song", seek: "Position", players: "Other players" },
        session: { lock: "Lock", suspend: "Sleep", logout: "Log out", reboot: "Restart", shutdown: "Shut down" },
        dash: { hello: "Greeting", music: "Music", weather: "Weather", todo: "To-do", system: "System", focus: "Focus timer", fun: "Fun and handy" } })
    property var barNames: ({})         // filled in by the bar, so services don't depend on it
    property var widgetNames: ({})
    function title(id: string): string {
        const p = id.split("/"), s = surfaces.find(x => x.id === p[0]);
        if (p.length === 1) return s?.name ?? id;
        const last = p[p.length - 1];
        if (p[0] === "bar") return barNames[last] ?? last;
        if (p[0] === "widget") return widgetNames[last] ?? last;
        if (last.startsWith("a:")) return Actions.get(last.slice(2))?.short ?? Actions.get(last.slice(2))?.name ?? last;
        if (last.startsWith("w:")) return widgetNames[last.split(":")[1]] ?? last;
        return blockNames[p[0]]?.[last] ?? Quick.all.find(t => t.id === last)?.name ?? Actions.get(last)?.short ?? last;
    }
    // Parts of the picked surface that can have a style of their own
    readonly property var parts: {
        const l = p => Config.list(Config.get(p)), s = surface;
        return s === "controls" ? [...l("parts.controls").filter(b => b !== "line" && b !== "space").map(b => s + "/" + b), ...(l("parts.controls").includes("tiles") ? l("parts.tiles").map(t => s + "/tiles/" + t) : [])]
             : s === "calendar" || s === "media" || s === "session" ? l("parts." + s).map(b => s + "/" + b)
             : s === "dash" ? l("parts.dashHome").map(b => s + "/" + b)
             : s === "bar" ? [...l("bar.left"), ...l("bar.center"), ...l("bar.right")].map(b => s + "/" + b)
             : s === "widget" ? Array.from(new Set(l("widgets.items").map(w => w.t))).map(t => s + "/" + t) : [];
    }

    // --- in and out
    function start(id: string): void {
        if (!on) { _last = snap(); undos = []; redos = []; _first = _last; on = true; }
        pick(id || target, "");
    }
    function stop(): void { if (!on) return; on = false; if (surface === "widget") Modes.editDesk = false; Panels.close(); }
    function cancel(): void { const f = _first; stop(); Config.importText(f); }
    function toggle(): void { if (on) stop(); else start(Panels.current && surfaces.some(s => s.id === Panels.current) ? Panels.current : ""); }
    function pick(id: string, k: string): void {
        const was = surface; target = id; kind = k;
        if (k) tab = "parts"; else if (tab === "parts" && was !== surface) tab = "look";
        show();
    }
    // Put the real thing on the screen
    function show(): void {
        const s = surfaces.find(x => x.id === surface);
        if (surface === "all") { if (!Panels.current) Panels.open("controls", -1, null, ""); }
        else if (s?.panel) { if (Panels.current !== surface) Panels.open(surface, -1, null, ""); }
        else Panels.close();
        Modes.editDesk = surface === "widget";
        if (surface === "settings") Panels.settingsOpen = true;
    }
    Connections { target: Modes; function onEditDeskChanged() { if (root.on && root.surface === "widget" && !Modes.editDesk) root.stop(); } }
    Connections { target: Lock; function onLockedChanged() { if (Lock.locked) root.stop(); } }

    // --- undo: every quiet moment after a change is one step
    readonly property var watched: ["appearance", "skins", "parts", "corners", "motion", "bar", "island", "dock", "launcher", "notifications", "osd", "lock", "widgets"]
    property var undos: []
    property var redos: []
    property string _last: ""
    property string _first: ""
    readonly property bool changed: on && (undos.length > 0 || now !== _last)
    function snap(): string { const out = {}; for (const s of watched) { out[s] = {}; for (const k of Config.keysOf(Config.o[s])) out[s][k] = Config.o[s][k]; } return JSON.stringify(out); }
    readonly property string now: on ? snap() : ""
    onNowChanged: if (on) settle.restart()
    Timer { id: settle; interval: 380; onTriggered: root.step() }
    function step(): void { settle.stop(); if (!on || now === _last) return; undos = [...undos.slice(-60), _last]; redos = []; _last = now; }
    function undo(): void { step(); if (!undos.length) return; const s = undos[undos.length - 1]; undos = undos.slice(0, -1); redos = [...redos, _last]; _last = s; Config.importText(s); }
    function redo(): void { step(); if (!redos.length) return; const s = redos[redos.length - 1]; redos = redos.slice(0, -1); undos = [...undos, _last]; _last = s; Config.importText(s); }

    // --- reading and writing. "Everything" writes the normal settings where there are any.
    readonly property var plain: ({ opacity: "appearance.opacity", cardOpacity: "appearance.cardOpacity", radius: "appearance.radius", size: "appearance.scale", mode: "appearance.mode", font: "appearance.fontUi", fontDisplay: "appearance.fontDisplay", tint: "appearance.tint" })
    readonly property string mine: Theme.dark ? "appearance.ownDark" : "appearance.ownLight"
    readonly property var style: Skins.styles[target] ?? ({})
    readonly property QtObject th: all ? Theme : Skins.of(target)
    function spot(key: string): var {
        if (!all) return null;
        if (plain[key]) return { path: plain[key] };
        if (key.startsWith("colors.")) return { path: mine, key: key.slice(7) };
        if (key.startsWith("corners.")) return { path: key };
        return null;
    }
    function own(key: string): var {
        const p = spot(key);
        if (p) { const v = Config.get(p.path); return p.key ? v?.[p.key] : Config.same(v, Config.def(p.path)) ? undefined : v; }
        let o = style; for (const k of key.split(".")) { o = o?.[k]; if (o === undefined) return undefined; }
        return o;
    }
    // What it looks like now, whoever decided that
    function seen(key: string, fallback: var): var {
        const v = own(key); if (v !== undefined) return v;
        if (all && plain[key]) return Config.get(plain[key]);
        if (key === "opacity") return th.glassAlpha;
        if (key === "radius") return th.rad;
        if (key.startsWith("colors.")) { const c = key.slice(7); return c === "card" ? th.pal.card ?? th.raised : th[c]; }
        if (key.startsWith("corners.")) return th.cornerOf(key.slice(8));
        if (key.startsWith("kinds.")) { const [, a, b] = key.split("."); return th.kind(a)[b] ?? fallback; }
        if (["cardOpacity", "textScale", "letter", "caps", "tint"].includes(key)) return th[key];
        return th.look[key] ?? fallback;
    }
    function put(key: string, v: var): void {
        const p = spot(key);
        if (p && !p.key) { if (v === undefined) Config.reset(p.path); else Config.set(p.path, v); return; }
        if (p) { const m = Object.assign({}, Config.get(p.path)); if (v === undefined) delete m[p.key]; else m[p.key] = v; Config.set(p.path, m); return; }
        write(target, key, v);
    }
    function write(id: string, key: string, v: var): void {
        const m = JSON.parse(JSON.stringify(Skins.styles)), s = m[id] ?? {}, way = key.split("."), end = way.pop(), trail = [];
        let o = s;
        for (const k of way) { trail.push([o, k]); o = o[k] ?? (o[k] = {}); }
        if (v === undefined) delete o[end]; else o[end] = v;
        for (const [a, k] of trail.reverse()) if (!Object.keys(a[k]).length) delete a[k];
        if (Object.keys(s).length) m[id] = s; else delete m[id];
        Config.set("skins.styles", m);
    }
    function merge(set: var, wipe: bool): void {
        const m = JSON.parse(JSON.stringify(Skins.styles)), layout = ["size", "width", "place", "entrance"], s = m[target] ?? {}, keep = {};
        if (wipe) { for (const k of layout) if (s[k] !== undefined) keep[k] = s[k]; }
        const got = Object.assign({}, wipe ? keep : s, JSON.parse(JSON.stringify(set)));
        if (all) { for (const k in plain) if (got[k] !== undefined) { if (k !== "size") Config.set(plain[k], got[k]); delete got[k]; }
                   if (got.preset) { Config.set("appearance.source", "preset"); Config.set("appearance.preset", got.preset); delete got.preset; }
                   if (got.colors) { Config.set(mine, got.colors); delete got.colors; } else if (wipe) Config.set(mine, {}); }
        if (Object.keys(got).length) m[target] = got; else delete m[target];
        Config.set("skins.styles", m);
    }
    readonly property bool touched: { if (all) return Skins.has("all") || Object.keys(Config.get(mine) ?? {}).length > 0; for (const k in Skins.styles) if (k === target || k.startsWith(target + "/")) return true; return false; }
    function clear(): void {
        const m = JSON.parse(JSON.stringify(Skins.styles)); for (const k in m) if (k === target || k.startsWith(target + "/")) delete m[k];
        Config.set("skins.styles", m); if (all) { Config.set("appearance.ownDark", {}); Config.set("appearance.ownLight", {}); }
    }
    function copy(): void { copied = JSON.stringify(style); }
    function paste(): void { if (copied) merge(JSON.parse(copied), true); }

    // --- ready-made ones, and luck
    readonly property var ready: [
        { name: "Clear", icon: "water_drop", set: { opacity: 0.12, cardOpacity: 0.06, border: 1, sheen: 1.6 } },
        { name: "Solid", icon: "square", set: { opacity: 1, border: 0, sheen: 0 } },
        { name: "Neon", icon: "bolt", set: { mode: "dark", colors: { bg: "#07070d", accent: "#ff2e97", accent2: "#19e3ff" }, opacity: 0.82, border: 2, line: "two", spin: 0.25, glow: 18, glowColor: "#ff2e97", glowBeat: true, sheen: 0 } },
        { name: "Aurora", icon: "gradient", set: { mode: "dark", colors: { bg: "#0b1020", accent: "#7ff0c4", accent2: "#8f7bff" }, opacity: 0.6, pattern: "aurora", patternAmount: 0.6, border: 1 } },
        { name: "RGB", icon: "looks", set: { mode: "dark", colors: { bg: "#0c0c10" }, opacity: 0.88, border: 3, line: "rainbow", spin: 0.3, glow: 14, glowBeat: true } },
        { name: "Candy", icon: "cake", set: { colors: { bg: "#ffd9ec", accent: "#e0408f", accent2: "#5a7dff" }, fill: "gradient", color2: "#cfe3ff", angle: 120, opacity: 0.86, radius: 28, border: 0 } },
        { name: "Sunset", icon: "wb_twilight", set: { colors: { bg: "#3b1140", accent: "#ffb35c", accent2: "#ff6d8a" }, fill: "gradient", color2: "#c4472f", angle: 160, opacity: 0.84, border: 0, sheen: 0.4 } },
        { name: "Paper", icon: "article", set: { colors: { bg: "#f4eee0", text: "#2d2a26", accent: "#a8442a", accent2: "#3d6b5e" }, opacity: 0.97, pattern: "grain", patternAmount: 0.25, patternMove: false, radius: 6, border: 1, sheen: 0 } },
        { name: "Terminal", icon: "terminal", set: { mode: "dark", colors: { bg: "#050a06", text: "#7dff9a", accent: "#35e065", accent2: "#c9ff5c" }, opacity: 0.9, pattern: "scan", patternAmount: 0.35, radius: 0, border: 1, line: "accent", font: "JetBrainsMono Nerd Font", sheen: 0 } },
        { name: "Night sky", icon: "nights_stay", set: { mode: "dark", colors: { bg: "#0a0d24", accent: "#a9b8ff", accent2: "#ffd98a" }, opacity: 0.78, pattern: "stars", patternAmount: 1, border: 1 } },
        { name: "Ocean", icon: "waves", set: { mode: "dark", colors: { bg: "#052330", accent: "#4fd6e8", accent2: "#8affc9" }, opacity: 0.7, pattern: "waves", patternAmount: 0.7, border: 0 } },
        { name: "Comic", icon: "format_paint", set: { colors: { bg: "#ffe14d", text: "#111111", accent: "#e8272c", accent2: "#1763d6" }, opacity: 1, pattern: "dots", patternAmount: 0.22, patternMove: false, border: 3, line: "own", lineColor: "#111111", radius: 4, sheen: 0 } }
    ]
    function luck(): void {
        const r = Math.random, one = l => l[Math.floor(r() * l.length)], hex = (l, c, h) => "" + Theme.mix(l, c, h), h = r() * 360, h2 = h + one([40, 120, 160, 200]), dark = r() < 0.65;
        const s = { colors: { bg: dark ? hex(0.17 + r() * 0.1, 0.03 + r() * 0.06, h) : hex(0.9 + r() * 0.07, 0.02 + r() * 0.06, h), accent: dark ? hex(0.8, 0.15, h2) : hex(0.52, 0.17, h2), accent2: dark ? hex(0.84, 0.13, h2 + 90) : hex(0.56, 0.15, h2 + 90) }, opacity: 0.4 + r() * 0.55, radius: one([0, 4, 10, 16, 22, 30]), border: one([0, 1, 1, 2, 3]), line: one(["soft", "accent", "two", "two", "rainbow"]), spin: one([0, 0, 0.15, 0.3]), glow: one([0, 0, 12, 20]), pattern: one(["none", "none", "grain", "dots", "stripes", "waves", "aurora", "stars", "grid"]), patternAmount: 0.2 + r() * 0.5 };
        if (r() < 0.45) { s.fill = one(["gradient", "round"]); s.color2 = dark ? hex(0.3 + r() * 0.15, 0.1, h2) : hex(0.85, 0.09, h2); s.angle = Math.round(r() * 8) * 45; }
        merge(s, true);
    }

    // --- order of things: blocks, tiles, shortcuts, bar items
    function move(path: string, id: string, to: string, at: int): void {
        const from = Config.list(Config.get(path)), i = from.indexOf(id); if (i < 0) return;
        from.splice(i, 1);
        if (path === to) { from.splice(at, 0, id); Config.set(path, from); return; }
        const l = Config.list(Config.get(to)); if (l.includes(id)) return;
        l.splice(at, 0, id); Config.set(path, from); Config.set(to, l);
    }
    function drop(path: string, id: string): void { Config.set(path, Config.list(Config.get(path)).filter(x => x !== id)); if (target.endsWith("/" + id)) target = target.slice(0, target.lastIndexOf("/")); }
    function add(path: string, id: string): void { const l = Config.list(Config.get(path)); if (!l.includes(id)) Config.set(path, [...l, id]); }
    function resize(key: string, v: real): void { const m = Object.assign({}, Config.o.parts.sizes); m[key] = v; Config.set("parts.sizes", m); }
}

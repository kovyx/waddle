pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// User settings, kept in ~/.config/waddle/settings.json. Edits from the app or by hand apply right away.
Singleton {
    id: root
    readonly property alias o: schema
    readonly property string home: Quickshell.env("HOME")
    readonly property string dir: Quickshell.env("WADDLE_CONFIG_DIR") || ((Quickshell.env("XDG_CONFIG_HOME") || home + "/.config") + "/waddle")
    readonly property string file: dir + "/settings.json"
    readonly property bool firstRun: _firstRun
    property bool _firstRun: false
    property double _savedAt: 0
    property var _defaults: null
    property bool ready: false      // the shell waits for this, so it never starts with default settings
    signal imported()

    function expand(p: string): string { return p.startsWith("~") ? home + p.slice(1) : p; }

    function sections(): var {
        return ["appearance", "skins", "parts", "corners", "motion", "bar", "island", "windows", "dock", "launcher", "notifications", "widgets", "pet", "effects", "weather", "lyrics", "timers", "extras", "osd", "clock", "audio", "wallpaper", "night", "idle", "lock", "login", "screenshot", "system"];
    }
    function keysOf(obj: var): var {
        const out = [];
        for (const k in obj) if (k !== "objectName" && typeof obj[k] !== "function") out.push(k);
        return out;
    }
    function defaults(): var {
        if (!_defaults) _defaults = defaultsComponent.createObject(root);
        return _defaults;
    }
    function get(path: string): var { const [s, k] = path.split("."); return schema[s][k]; }
    Component.onCompleted: _defaults = defaultsComponent.createObject(root)
    function def(path: string): var { const [s, k] = path.split("."); return defaults()[s][k]; }
    function set(path: string, value: var): void {
        const [s, k] = path.split(".");
        if (!schema[s] || schema[s][k] === undefined) { console.warn("no such setting:", path); return; }
        schema[s][k] = value;
    }
    function same(a: var, b: var): bool {
        if (typeof a === "number" && typeof b === "number") return Math.abs(a - b) < 1e-6;
        return JSON.stringify(a) === JSON.stringify(b);
    }
    function reset(path: string): void { set(path, def(path)); }
    function resetSection(s: string): void { for (const k of keysOf(schema[s])) schema[s][k] = defaults()[s][k]; }
    function resetAll(): void { for (const s of sections()) resetSection(s); }

    function exportText(): string {
        const out = { version: schema.version };
        for (const s of sections()) { out[s] = {}; for (const k of keysOf(schema[s])) out[s][k] = schema[s][k]; }
        return JSON.stringify(out, null, 4);
    }
    // Takes only settings that exist and have the right type, so a broken file can't break the shell.
    function importText(text: string): int {
        let data, n = 0;
        try { data = JSON.parse(text); } catch (e) { return -1; }
        if (!data || typeof data !== "object") return -1;
        for (const s of sections()) {
            if (!data[s] || typeof data[s] !== "object") continue;
            for (const k of keysOf(schema[s])) {
                const v = data[s][k], d = defaults()[s][k];
                if (v === undefined || v === null || typeof v !== typeof d || Array.isArray(v) !== Array.isArray(d)) continue;
                if (typeof v === "number" && !isFinite(v)) continue;
                schema[s][k] = v; n++;
            }
        }
        if (n > 0) imported();
        return n;
    }
    // Settings from before the big update get the new bar items once
    function migrate(): void {
        if (schema.version >= 2) return;
        const add = (zone, id, first) => { const all = [...list(schema.bar.left), ...list(schema.bar.center), ...list(schema.bar.right)]; if (!all.includes(id)) schema.bar[zone] = first ? [id, ...list(schema.bar[zone])] : [...list(schema.bar[zone]), id]; };
        if (!_firstRun) { add("center", "lyrics", false); add("right", "timer", true); add("right", "weather", true); const l = list(schema.bar.left), i = l.indexOf("tux"); if (!l.includes("dash")) { l.splice(i + 1, 0, "dash"); schema.bar.left = l; } }
        schema.version = 2;
    }
    // Lists come back from JSON as plain lists or variants; this always gives a real array.
    function list(v: var): var { return v ? Array.from(v) : []; }
    function saveNow(): void { saver.stop(); root._savedAt = Date.now(); view.writeAdapter(); }

    Component { id: defaultsComponent; Schema {} }

    FileView {
        id: view
        path: root.file
        blockLoading: true
        watchChanges: true
        printErrors: false
        atomicWrites: true
        onAdapterUpdated: saver.restart()
        onFileChanged: if (!saver.running && Date.now() - root._savedAt > 1200) reload()
        onLoaded: root.ready = true
        onSaved: { watchChanges = false; watchChanges = true; }
        onLoadFailed: error => {
            root.ready = true;
            if (error === FileViewError.FileNotFound) { root._firstRun = true; Qt.callLater(root.saveNow); }
            else console.warn("settings file could not be read, using defaults:", FileViewError.toString(error));
        }
        Schema { id: schema }
    }
    Timer { id: saver; interval: 350; onTriggered: root.saveNow() }
    Component.onDestruction: if (saver.running) root.saveNow()
}

pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
// How long each app had the focus. Stays on this computer, last 30 days.
Singleton {
    id: root
    readonly property bool on: Config.o.extras.screenTime && Hypr.present
    readonly property var days: data.days ?? {}
    readonly property string todayKey: Qt.formatDate(Clock.now, "yyyy-MM-dd")
    readonly property var today: days[todayKey] ?? {}
    function sum(d: var): real { let s = 0; for (const k in d ?? {}) s += d[k]; return s; }
    function sorted(d: var): var { return Object.keys(d ?? {}).map(k => ({ id: k, s: d[k] })).sort((a, b) => b.s - a.s); }
    readonly property var week: { const out = []; for (let i = 6; i >= 0; i--) { const d = new Date(Clock.now); d.setDate(d.getDate() - i); out.push({ date: d, s: sum(days[Qt.formatDate(d, "yyyy-MM-dd")]) }); } return out; }
    function nice(s: real): string { const m = Math.round(s / 60), h = Math.floor(m / 60); return h ? h + " h " + m % 60 + " min" : m + " min"; }
    property bool away: false
    Timer {
        interval: 10000; repeat: true; running: root.on && !Lock.locked && !root.away
        onTriggered: {
            const a = Hypr.active, id = a?.wayland?.appId || a?.lastIpcObject?.class || "";
            if (!id) return;
            const all = Object.assign({}, root.days), t = Object.assign({}, root.today);
            t[id] = (t[id] || 0) + 10; all[root.todayKey] = t;
            for (const k of Object.keys(all).sort().slice(0, -30)) delete all[k];
            data.days = all;
        }
    }
    function wipe(): void { data.days = ({}); }
    FileView { id: view; path: Quickshell.statePath("screentime.json"); blockLoading: true; printErrors: false; onAdapterUpdated: if (!later.running) later.start(); JsonAdapter { id: data; property var days: ({}) } }
    Timer { id: later; interval: 60000; onTriggered: view.writeAdapter() }
    Component.onDestruction: if (later.running) view.writeAdapter()
}

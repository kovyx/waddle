pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
// To-dos, notes and calendar events. Kept in ~/.config/waddle/notes.json
Singleton {
    id: root
    readonly property var tasks: data.tasks ?? []
    readonly property var notes: data.notes ?? []
    readonly property var events: data.events ?? []
    readonly property int open: tasks.filter(t => !t.done).length
    property bool ready: false
    property int doneEver: data.doneEver
    signal finished()
    function id(): string { return Date.now().toString(36) + Math.floor(Math.random() * 1e4).toString(36); }
    // "Buy milk !" is important, "Call mum 17:30" or "tomorrow" sets a day and time
    function addTask(text: string): void {
        text = text.trim(); if (!text) return;
        const star = /(^|\s)!+(\s|$)/.test(text); text = text.replace(/(^|\s)!+(?=\s|$)/g, "$1").trim();
        const d = when(text);
        data.tasks = [{ id: id(), text: d.text || text, done: false, star, at: d.at }, ...tasks];
    }
    function when(text: string): var {
        let at = 0; const now = new Date(), day = new Date(now.getFullYear(), now.getMonth(), now.getDate());
        let t = text, hit = false;
        if (/\btomorrow\b/i.test(t)) { day.setDate(day.getDate() + 1); t = t.replace(/\btomorrow\b/i, ""); hit = true; }
        else if (/\btoday\b/i.test(t)) { t = t.replace(/\btoday\b/i, ""); hit = true; }
        const m = t.match(/\b(?:at )?([01]?\d|2[0-3]):([0-5]\d)\b/);
        if (m) { day.setHours(+m[1], +m[2]); t = t.replace(m[0], ""); if (!hit && day < now) day.setDate(day.getDate() + 1); hit = true; }
        else if (hit) { const early = +day > +now; day.setHours(early ? 9 : now.getHours() < 18 ? 18 : 22); if (day <= now) return { at: 0, text }; }   // a day without a time
        if (hit) at = +day;
        return { at, text: t.replace(/\s+/g, " ").trim() };
    }
    function toggle(tid: string): void { let won = false; data.tasks = tasks.map(t => { if (t.id !== tid) return t; won = !t.done; return Object.assign({}, t, { done: !t.done }); }); if (won) { data.doneEver++; finished(); } }
    function star(tid: string): void { data.tasks = tasks.map(t => t.id === tid ? Object.assign({}, t, { star: !t.star }) : t); }
    function dropTask(tid: string): void { data.tasks = tasks.filter(t => t.id !== tid); }
    function clearDone(): void { data.tasks = tasks.filter(t => !t.done); }
    function addNote(): string { const n = id(); data.notes = [{ id: n, text: "", tone: notes.length % 4, at: Date.now() }, ...notes]; return n; }
    function setNote(nid: string, text: string): void { data.notes = notes.map(n => n.id === nid ? Object.assign({}, n, { text }) : n); }
    function dropNote(nid: string): void { data.notes = notes.filter(n => n.id !== nid); }
    function dayKey(d: var): string { return Qt.formatDate(d, "yyyy-MM-dd"); }
    function eventsOn(d: var): var { const k = dayKey(d); return events.filter(e => e.day === k || (e.yearly && e.day.slice(5) === k.slice(5))); }
    function addEvent(d: var, text: string): void {
        const yearly = /birthday|anniversary|every year/i.test(text), m = text.match(/\b([01]?\d|2[0-3]):([0-5]\d)\b/);
        data.events = [...events, { id: id(), day: dayKey(d), text: text.replace(/every year/i, "").trim(), yearly, time: m ? m[0] : "" }];
    }
    function dropEvent(eid: string): void { data.events = events.filter(e => e.id !== eid); }
    readonly property var upcoming: { const t0 = new Date(Clock.now); t0.setHours(0, 0, 0, 0); return events.map(e => { const p = e.day.split("-").map(Number); let d = new Date(p[0], p[1] - 1, p[2]); if (e.yearly) { d.setFullYear(t0.getFullYear()); if (d < t0) d.setFullYear(t0.getFullYear() + 1); } return Object.assign({ days: Math.round((d - t0) / 864e5), date: d }, e); }).filter(e => e.days >= 0).sort((a, b) => a.days - b.days || a.time.localeCompare(b.time)); }

    // reminders
    property var _told: ({})
    function remind(): void {
        const now = Date.now();
        for (const t of tasks) if (!t.done && t.at && t.at <= now && now - t.at < 3600e3 && !_told[t.id]) { _told[t.id] = 1; tell("Time for this", t.text); }
        for (const e of upcoming) if (e.days === 0 && !_told[e.id]) { const at = e.time ? new Date().setHours(...e.time.split(":").map(Number), 0, 0) : new Date().setHours(9, 0, 0, 0); if (at <= now && now - at < 3600e3) { _told[e.id] = 1; tell("Today", e.text); } }
    }
    function tell(title: string, body: string): void { Quickshell.execDetached(["notify-send", "-a", "Waddle", "-i", "appointment-soon", "--", title, body]); Sounds.play("message"); }
    Timer { interval: 20000; repeat: true; running: root.ready && (root.tasks.length > 0 || root.events.length > 0); triggeredOnStart: true; onTriggered: root.remind() }

    FileView {
        id: view
        path: Config.dir + "/notes.json"; blockLoading: true; printErrors: false; watchChanges: true; atomicWrites: true
        onLoaded: root.ready = true
        onLoadFailed: root.ready = true
        onAdapterUpdated: later.restart()
        JsonAdapter { id: data; property var tasks: []; property var notes: []; property var events: []; property int doneEver: 0 }
    }
    Timer { id: later; interval: 500; onTriggered: view.writeAdapter() }
    Component.onDestruction: if (later.running) view.writeAdapter()
}

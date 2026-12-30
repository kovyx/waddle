pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
// Pomodoro, countdown, stopwatch, alarms and background noise. Works from the wall clock, so sleep doesn't stop it.
Singleton {
    id: root
    readonly property var o: Config.o.timers
    property double now: Date.now()

    // --- pomodoro
    property string phase: "off"        // off | work | rest
    property int round: 1
    property double endAt: 0
    property double heldLeft: 0         // milliseconds left while paused
    readonly property bool paused: heldLeft > 0
    readonly property real total: (phase === "work" ? o.work : round % Math.max(1, o.rounds) === 0 ? o.longRest : o.rest) * 60
    readonly property real left: phase === "off" ? o.work * 60 : Math.max(0, (paused ? heldLeft : endAt - now) / 1000)
    readonly property bool pomo: phase !== "off"
    function start(): void { phase = "work"; round = 1; begin(); }
    function begin(): void { heldLeft = 0; now = Date.now(); endAt = now + total * 1000; if (o.focusMode) Modes.setFocus(phase === "work"); }
    function pause(): void { if (!pomo) { start(); return; } if (paused) { endAt = Date.now() + heldLeft; heldLeft = 0; now = Date.now(); } else heldLeft = Math.max(1, endAt - Date.now()); }
    function stop(): void { if (pomo && o.focusMode) Modes.setFocus(false); phase = "off"; heldLeft = 0; round = 1; }
    function skip(): void { if (phase === "work") phase = "rest"; else { phase = "work"; round++; } begin(); }
    signal worked()

    // --- countdown
    property double countEnd: 0
    property real countTotal: 0
    property string countName: ""
    readonly property bool counting: countEnd > 0
    readonly property real countLeft: counting ? Math.max(0, (countEnd - now) / 1000) : 0
    function count(seconds: real, name: string): void { if (seconds <= 0) return; now = Date.now(); countTotal = seconds; countName = name ?? ""; countEnd = now + seconds * 1000; }
    function stopCount(): void { countEnd = 0; }
    // "5m", "1h 20m", "90", "10:00 tea"
    function parse(text: string): var {
        let s = 0, t = text.trim(); const c = t.match(/^(\d+):(\d\d)\b/);
        if (c) { s = +c[1] * 60 + +c[2]; t = t.slice(c[0].length); }
        else { t = t.replace(/(\d+(?:\.\d+)?)\s*(h(?:ours?|r)?|m(?:in(?:ute)?s?)?|s(?:ec(?:ond)?s?)?)\b/gi, (_, n, u) => { s += n * (/^h/i.test(u) ? 3600 : /^m/i.test(u) ? 60 : 1); return ""; }); if (!s) { const n = t.match(/^\d+/); if (n) { s = +n[0] * 60; t = t.slice(n[0].length); } } }
        return { s, name: t.trim() };
    }

    // --- stopwatch
    property double swStart: 0
    property double swHeld: 0
    property var laps: []
    readonly property bool swOn: swStart > 0
    property double swNow: 0
    readonly property real sw: ((swOn ? swNow - swStart : 0) + swHeld) / 1000
    function swToggle(): void { if (swOn) { swHeld += Date.now() - swStart; swStart = 0; } else { swStart = Date.now(); swNow = swStart; } }
    function swReset(): void { swStart = 0; swHeld = 0; laps = []; }
    function lap(): void { if (swOn) laps = [sw, ...laps]; }
    property bool swWatched: false
    Timer { interval: 31; repeat: true; running: root.swOn && root.swWatched; onTriggered: root.swNow = Date.now() }

    // --- alarms: [{ id, at: "07:30", on, days: [1..5], name }], no days means once
    readonly property var alarms: data.alarms ?? []
    function addAlarm(at: string, name: string): void { data.alarms = [...alarms, { id: Date.now().toString(36), at, name, on: true, days: [] }].sort((a, b) => a.at.localeCompare(b.at)); }
    function editAlarm(aid: string, p: var): void { data.alarms = alarms.map(a => a.id === aid ? Object.assign({}, a, p) : a); }
    function dropAlarm(aid: string): void { data.alarms = alarms.filter(a => a.id !== aid); }
    property string ringing: ""         // what the alarm window says
    property string _rang: ""
    function snooze(): void { const n = ringing; quiet(); count(540, n || "Snoozed"); }
    function quiet(): void { ringing = ""; }
    function checkAlarms(): void {
        const d = new Date(), at = Qt.formatTime(d, "HH:mm"), key = Qt.formatDate(d, "yyMMdd") + at;
        if (_rang === key) return;
        const a = alarms.find(x => x.on && x.at === at && (!x.days.length || x.days.includes(d.getDay())));
        if (!a) return;
        _rang = key; ringing = a.name || "Alarm"; if (!a.days.length) editAlarm(a.id, { on: false });
    }
    function clock(s: real): string { s = Math.ceil(Math.max(0, s)); const h = Math.floor(s / 3600), m = Math.floor(s / 60) % 60; return (h ? h + ":" + String(m).padStart(2, "0") : m) + ":" + String(s % 60).padStart(2, "0"); }
    readonly property bool any: pomo || counting
    readonly property string label: counting ? clock(countLeft) : pomo ? clock(left) : ""

    Timer {
        interval: 250; repeat: true; running: root.any && !(root.paused && !root.counting)
        onTriggered: {
            root.now = Date.now();
            if (root.counting && root.countLeft <= 0) { const n = root.countName; root.stopCount(); root.ringing = n || "Time is up"; }
            if (root.pomo && !root.paused && root.left <= 0) {
                const work = root.phase === "work";
                if (work) { data.pomos++; root.worked(); }
                Notes.tell(work ? "Break time" : "Back to it", work ? "That was round " + root.round + ". Go look at something far away." : "Round " + (root.round + 1) + " starts now.");
                root.skip(); if (!root.o.autoNext) root.pause();
            }
        }
    }
    Timer { interval: 5000; repeat: true; running: root.alarms.some(a => a.on); triggeredOnStart: true; onTriggered: root.checkAlarms() }
    // rings until you stop it, two minutes at most
    Process { running: root.ringing !== "" && root.o.sound; command: ["sh", "-c", "for i in $(seq 40); do pw-play /usr/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga || paplay /usr/share/sounds/freedesktop/stereo/alarm-clock-elapsed.oga || sleep 2; done"] }
    Timer { interval: 120000; running: root.ringing !== ""; onTriggered: root.quiet() }

    // --- noise to work to, made on the spot by ffmpeg
    property string noise: ""           // "" | brown | pink | white | rain | ocean
    property real noiseVolume: 0.35
    readonly property var noises: ({ brown: "anoisesrc=c=brown:a=0.9", pink: "anoisesrc=c=pink:a=0.5", white: "anoisesrc=c=white:a=0.18",
        rain: "anoisesrc=c=pink:a=0.6,highpass=f=900,lowpass=f=9000,tremolo=f=7:d=0.15", ocean: "anoisesrc=c=brown:a=1,lowpass=f=1200,tremolo=f=0.11:d=0.85" })
    Process {
        running: root.noise !== ""
        command: ["sh", "-c", 'trap "kill 0" TERM; ffmpeg -loglevel quiet -f lavfi -i "$1,aformat=channel_layouts=stereo:sample_rates=48000,volume=$2" -f s16le - | pw-cat -p --raw --format s16 --rate 48000 --channels 2 -', "sh", root.noises[root.noise] ?? root.noises.brown, "" + root.noiseVolume]
    }
    readonly property alias pomos: data.pomos
    FileView {
        id: view
        path: Config.dir + "/alarms.json"; blockLoading: true; printErrors: false; atomicWrites: true
        onAdapterUpdated: later.restart()
        JsonAdapter { id: data; property var alarms: []; property int pomos: 0 }
    }
    Timer { id: later; interval: 400; onTriggered: view.writeAdapter() }
}

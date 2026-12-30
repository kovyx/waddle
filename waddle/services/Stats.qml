pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// CPU, memory and temperature straight from /proc and /sys. Reads nothing while nobody is looking.
Singleton {
    id: root
    property int watchers: 0
    property real cpu: 0
    property real mem: 0
    property real memUsed: 0
    property real memTotal: 0
    property real swap: 0
    property int temp: 0
    property real uptime: 0
    property var _last: null
    // the last 60 readings, for graphs
    property var cpuPast: []
    property var memPast: []
    property var downPast: []
    property var upPast: []
    property real down: 0       // bytes a second
    property real up: 0
    property var _net: null
    function push(l: var, v: real): var { const n = l.length > 59 ? l.slice(l.length - 59) : l.slice(); n.push(v); return n; }
    function speed(b: real): string { return b >= 1048576 ? (b / 1048576).toFixed(1) + " MB/s" : b >= 1024 ? Math.round(b / 1024) + " KB/s" : Math.round(b) + " B/s"; }
    property int fastWatchers: 0        // open graphs want a reading every second
    FileView {
        id: dev; path: "/proc/net/dev"; printErrors: false
        onLoaded: {
            let rx = 0, tx = 0; const now = Date.now();
            for (const l of text().split("\n").slice(2)) { const m = l.trim().split(/[:\s]+/); if (m.length > 9 && !/^(lo|docker|br-|veth|virbr|tun|wg)/.test(m[0])) { rx += +m[1]; tx += +m[9]; } }
            if (root._net && now > root._net[2]) { const s = (now - root._net[2]) / 1000; root.down = Math.max(0, (rx - root._net[0]) / s); root.up = Math.max(0, (tx - root._net[1]) / s); root.downPast = root.push(root.downPast, root.down); root.upPast = root.push(root.upPast, root.up); }
            root._net = [rx, tx, now];
        }
    }
    readonly property string uptimeText: { const m = Math.floor(uptime / 60), h = Math.floor(m / 60), d = Math.floor(h / 24); return (d ? d + " d " : "") + (h % 24 ? h % 24 + " h " : "") + m % 60 + " min"; }
    function refresh(): void { dev.reload(); stat.reload(); mi.reload(); if (tempFile.path) tempFile.reload(); }
    function refreshUptime(): void { up.reload(); }
    Timer { interval: root.fastWatchers > 0 ? 1000 : Math.max(1, Config.o.bar.resourceInterval) * 1000; repeat: true; running: root.watchers > 0 || root.fastWatchers > 0; triggeredOnStart: true; onTriggered: root.refresh() }
    FileView {
        id: stat; path: "/proc/stat"; printErrors: false
        onLoaded: {
            const f = text().slice(0, 200).split("\n")[0].trim().split(/\s+/).slice(1).map(Number);
            const idle = f[3] + f[4], total = f.slice(0, 8).reduce((a, b) => a + b, 0);
            if (root._last && total <= root._last[1] + 20) return;
            if (root._last) root.cpu = 1 - (idle - root._last[0]) / (total - root._last[1]);
            root._last = [idle, total]; root.cpuPast = root.push(root.cpuPast, root.cpu);
        }
    }
    FileView {
        id: mi; path: "/proc/meminfo"; printErrors: false
        onLoaded: {
            const t = text(), g = k => Number((t.match(new RegExp(k + ":\\s+(\\d+)")) ?? [0, 0])[1]) / 1048576;
            root.memTotal = g("MemTotal"); root.memUsed = root.memTotal - g("MemAvailable");
            root.mem = root.memTotal ? root.memUsed / root.memTotal : 0;
            root.memPast = root.push(root.memPast, root.mem);
            root.swap = g("SwapTotal") ? 1 - g("SwapFree") / g("SwapTotal") : 0;
        }
    }
    FileView { id: up; path: "/proc/uptime"; printErrors: false; onLoaded: root.uptime = parseFloat(text()) }
    FileView { id: tempFile; path: ""; printErrors: false; onLoaded: root.temp = Math.round(Number(text()) / 1000) }
    Process {
        running: true
        command: ["sh", "-c", "for h in /sys/class/hwmon/hwmon*; do case $(cat $h/name) in k10temp|coretemp|zenpower|cpu_thermal) echo $h/temp1_input; exit;; esac; done; ls /sys/class/thermal/thermal_zone*/temp 2>/dev/null | head -n1"]
        stdout: StdioCollector { onStreamFinished: tempFile.path = text.trim() }
    }
}

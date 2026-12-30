import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
Item {
    id: s
    Component.onCompleted: { Stats.fastWatchers++; Stats.refreshUptime(); }
    Component.onDestruction: Stats.fastWatchers--
    property var procs: []
    property string sort: "cpu"
    property string ask: ""
    property var disks: []
    readonly property real w3: (width - th.px(24)) / 3
    readonly property int cores: Math.max(1, coreCount)
    property int coreCount: 1
    Process { id: ps; running: true; command: ["sh", "-c", "nproc; ps -eo pid=,user:20=,pcpu=,rss=,comm= --sort=-pcpu | head -300"]; stdout: StdioCollector { onStreamFinished: { const l = text.trim().split("\n"); s.coreCount = Number(l.shift()) || 1; s.procs = l.map(x => { const m = x.trim().split(/\s+/); return { pid: m[0], user: m[1], cpu: +m[2], mem: +m[3] / 1024, name: m.slice(4).join(" ") }; }); } } }
    Timer { interval: 2500; repeat: true; running: true; onTriggered: ps.running = true }
    Process { running: true; command: ["sh", "-c", "df -B1 --output=target,used,size -x tmpfs -x devtmpfs -x efivarfs 2>/dev/null | tail -n +2"]; stdout: StdioCollector { onStreamFinished: { const seen = {}; s.disks = text.trim().split("\n").map(x => x.trim().split(/\s+/)).filter(x => { const k = x[1] + x[2]; if (seen[k] || +x[2] < 1e8) return false; seen[k] = 1; return true; }).map(x => ({ at: x[0], used: +x[1], size: +x[2] })); } } }
    readonly property var shownProcs: { const q = find.text.trim().toLowerCase(); return procs.filter(p => !q || p.name.toLowerCase().includes(q) || p.pid === q).sort((a, b) => sort === "cpu" ? b.cpu - a.cpu : sort === "mem" ? b.mem - a.mem : a.name.localeCompare(b.name)).slice(0, 80); }
    component G: DCard { id: g; property string big; property string small; property var v; property var v2: []; property real peak: 1; property color tone: th.accent; width: s.w3; height: th.px(158); Row { spacing: th.px(8); Txt { text: g.big; display: true; size: 30; height: th.px(30) } Txt { text: g.small; size: 11.5; color: th.sub; height: th.px(34) } } Graph { y: th.px(36); width: parent.width; height: th.px(66); values: g.v; values2: g.v2; peak: g.peak; tone: g.tone } }
    Row {
        id: gs
        spacing: th.px(12)
        G { title: "Processor"; big: Math.round(Stats.cpu * 100) + "%"; small: Stats.temp ? Stats.temp + " °C" : ""; v: Stats.cpuPast }
        G { title: "Memory"; order: 1; tone: th.accent2; big: Stats.memUsed.toFixed(1) + " GB"; small: "of " + Stats.memTotal.toFixed(1) + (Stats.swap > 0 ? ", swap " + Math.round(Stats.swap * 100) + "%" : ""); v: Stats.memPast }
        G { title: "Network"; order: 2; big: "↓ " + Stats.speed(Stats.down); small: "↑ " + Stats.speed(Stats.up); v: Stats.downPast; v2: Stats.upPast; peak: Math.max(20000, ...Stats.downPast, ...Stats.upPast) * 1.1; tone: th.good }
    }
    Column {
        id: ds
        y: gs.height + th.px(12); width: parent.width; spacing: th.px(6)
        Repeater { model: s.disks.slice(0, 2); Item { required property var modelData; width: parent.width; height: th.px(24); Icon { height: parent.height; icon: "hard_drive"; size: 18; color: th.sub } Txt { x: th.px(28); height: parent.height; text: modelData.at; size: 12.5; font.weight: Font.DemiBold } Rectangle { x: th.px(150); width: parent.width - x - th.px(130); height: th.px(8); radius: 4; color: th.card; anchors.verticalCenter: parent.verticalCenter; Rectangle { width: parent.width * modelData.used / modelData.size; height: parent.height; radius: 4; color: modelData.used / modelData.size > 0.9 ? th.bad : th.accent } } Txt { anchors.right: parent.right; height: parent.height; text: Math.round(modelData.used / 1e9) + " of " + Math.round(modelData.size / 1e9) + " GB"; size: 12; color: th.sub } } }
    }
    Item {
        y: ds.y + ds.height + th.px(12); width: parent.width; height: parent.height - y
        Row { spacing: th.px(8); Field { id: find; width: th.px(240); height: th.px(34); icon: "search"; placeholder: "Find a program" } Segments { height: th.px(34); width: th.px(230); options: [{ v: "cpu", t: "CPU" }, { v: "mem", t: "Memory" }, { v: "name", t: "Name" }]; value: s.sort; onPicked: v => s.sort = v } Txt { height: th.px(34); text: s.procs.length + " running, up " + Stats.uptimeText; size: 12; color: th.sub } }
        ListView {
            id: pl
            y: th.px(42); width: parent.width; height: parent.height - y; clip: true; model: s.shownProcs.length; boundsBehavior: Flickable.StopAtBounds
            delegate: Rectangle {
                id: p
                required property int index
                readonly property var it: s.shownProcs[index] ?? ({ pid: "", name: "", cpu: 0, mem: 0, user: "" })
                readonly property bool asking: s.ask === it.pid
                width: pl.width; height: th.px(34); radius: th.corner("row", th.radiusS, height); color: asking ? Qt.alpha(th.bad, 0.16) : ph.hovered ? th.cardHover : "transparent"
                HoverHandler { id: ph }
                Rectangle { x: th.px(4); anchors.verticalCenter: parent.verticalCenter; height: th.px(26); radius: th.radiusS; width: (parent.width - th.px(8)) * Math.min(1, s.sort === "mem" ? p.it.mem / 1024 / Math.max(0.1, Stats.memTotal) : p.it.cpu / 100 / s.cores); color: Qt.alpha(s.sort === "mem" ? th.accent2 : th.accent, 0.2); Behavior on width { Fade {} } }
                AppIcon { x: th.px(10); size: 20; anchors.verticalCenter: parent.verticalCenter; icon: Apps.iconFor(p.it.name); name: p.it.name }
                Txt { x: th.px(40); height: parent.height; width: th.px(260); text: p.asking ? "Stop " + p.it.name + "?" : p.it.name; size: 13; font.weight: Font.Medium }
                Row { visible: p.asking; anchors { right: parent.right; rightMargin: th.px(6); verticalCenter: parent.verticalCenter } spacing: th.px(4); Btn { height: th.px(26); text: "Stop"; primary: true; onClicked: { Quickshell.execDetached(["kill", p.it.pid]); s.ask = ""; } } Btn { height: th.px(26); text: "Force"; danger: true; onClicked: { Quickshell.execDetached(["kill", "-9", p.it.pid]); s.ask = ""; } } Btn { height: th.px(26); text: "No"; onClicked: s.ask = "" } }
                Txt { visible: !p.asking; x: th.px(320); height: parent.height; text: p.it.pid; mono: true; size: 11.5; color: th.faint }
                Txt { visible: !p.asking; x: parent.width - th.px(210); width: th.px(60); height: parent.height; horizontalAlignment: Text.AlignRight; text: p.it.cpu.toFixed(1) + "%"; mono: true; size: 12 }
                Txt { visible: !p.asking; x: parent.width - th.px(140); width: th.px(90); height: parent.height; horizontalAlignment: Text.AlignRight; text: p.it.mem >= 1024 ? (p.it.mem / 1024).toFixed(1) + " GB" : Math.round(p.it.mem) + " MB"; mono: true; size: 12 }
                IconBtn { visible: !p.asking && ph.hovered && p.it.user === Quickshell.env("USER"); anchors { right: parent.right; rightMargin: th.px(6); verticalCenter: parent.verticalCenter } size: 26; iconSize: 16; flat: true; icon: "close"; iconColor: th.bad; label: "Stop"; onClicked: s.ask = p.it.pid }
            }
            WheelScroll { flick: pl }
            ScrollMark { flick: pl }
        }
    }
}

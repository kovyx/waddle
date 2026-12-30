pragma Singleton
import QtQuick
import Quickshell
import qs.config
// Focus, game and party mode, magnifier, screen filters, day and night, slideshow
Singleton {
    id: root
    property bool focus: false
    property bool game: false
    property bool touched: false
    property bool party: false
    property bool saver: false
    signal switchStep(int d)
    signal switchDone()
    property bool editDesk: false
    property bool hadDnd: false
    function setFocus(on: bool): void { if (on === focus) return; if (on) { hadDnd = Notifs.dnd; Notifs.setDnd(true); } else Notifs.setDnd(hadDnd); focus = on; }
    function setGame(on: bool): void { touched = true; game = on; }
    onPartyChanged: if (!party) Theme.party = -1
    property real _hue: 0
    Timer { interval: 650; repeat: true; running: root.party; triggeredOnStart: true; onTriggered: { root._hue = (root._hue + 23 + Viz.bass * 60) % 360; Theme.party = root._hue; } }
    readonly property bool dancing: party
    onDancingChanged: Viz.watchers += dancing ? 1 : -1

    // --- magnifier
    property real zoom: 1
    function zoomBy(d: real): void { zoom = Math.max(1, Math.min(6, d === 0 ? 1 : zoom + d)); Hypr.evalLua(`hl.config({ cursor = { zoom_factor = ${zoom.toFixed(2)} } })`); }

    // --- screen filters. A new one goes away by itself unless you keep it, in case it makes the screen unreadable.
    readonly property var filters: [{ v: "", t: "Off", icon: "block" }, { v: "crt", t: "Old TV", icon: "tv_gen" }, { v: "mono", t: "Black and white", icon: "filter_b_and_w" }, { v: "sepia", t: "Sepia", icon: "photo_filter" }, { v: "vivid", t: "Vivid", icon: "palette" }, { v: "amber", t: "Amber terminal", icon: "terminal" }, { v: "matrix", t: "Green terminal", icon: "code" }, { v: "invert", t: "Inverted", icon: "invert_colors" }, { v: "pixel", t: "Pixels", icon: "grid_4x4" }, { v: "dream", t: "Dreamy", icon: "blur_on" }, { v: "paper", t: "Paper", icon: "article" }]
    property string filter: ""
    property bool filterKept: true
    property int filterLeft: 0
    function setFilter(f: string): void { filter = f; Hypr.evalLua(`hl.config({ decoration = { screen_shader = ${f ? Hypr.quote(Quickshell.shellPath("assets/filters/" + f + ".frag")) : '""'} } })`); filterKept = f === ""; filterLeft = 12; }
    function keepFilter(): void { filterKept = true; }
    Timer { interval: 1000; repeat: true; running: !root.filterKept; onTriggered: if (--root.filterLeft <= 0) root.setFilter("") }

    // --- light by day, dark by night: only acts when the hour passes, so you can still switch by hand
    readonly property bool day: { const t = Qt.formatTime(Clock.now, "HH:mm"), a = Config.o.appearance.dayFrom, b = Config.o.appearance.nightFrom; return a < b ? t >= a && t < b : t >= a || t < b; }
    readonly property string plan: Config.ready && Config.o.appearance.schedule ? (day ? "light" : "dark") : ""
    onPlanChanged: if (plan) Config.set("appearance.mode", plan)
    // --- slideshow
    Timer { interval: Math.max(1, Config.o.wallpaper.slideshow) * 60000; repeat: true; running: Config.ready && Config.o.wallpaper.slideshow > 0 && !root.game; onTriggered: Wall.random() }
}

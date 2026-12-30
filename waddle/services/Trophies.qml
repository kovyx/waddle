pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
// Small rewards for using your computer. Because why not.
Singleton {
    id: root
    readonly property var all: [
        { id: "btw", name: "I use Arch btw", icon: "terminal", text: "Open the launcher 50 times", n: 50 },
        { id: "skater", name: "See you later, boy", icon: "skateboarding", text: "Play a song by Avril Lavigne", n: 1 },
        { id: "singer", name: "Main character", icon: "lyrics", text: "Follow along with 100 lines of lyrics", n: 100 },
        { id: "petter", name: "Certified penguin friend", icon: "pets", text: "Pet Tux 25 times", n: 25 },
        { id: "yeet", name: "Can penguins fly?", icon: "flight", text: "Throw Tux across the screen", n: 1 },
        { id: "hopper", name: "Can't decide", icon: "wallpaper", text: "Change the wallpaper 25 times", n: 25 },
        { id: "owl", name: "Still up?", icon: "bedtime", text: "Be here at 3 in the morning", n: 1 },
        { id: "early", name: "Early bird", icon: "wb_twilight", text: "Be here before 6 in the morning", n: 1 },
        { id: "done", name: "Got stuff done", icon: "task_alt", text: "Finish 10 tasks", n: 10 },
        { id: "focus", name: "Locked in", icon: "timer", text: "Finish 4 focus rounds", n: 4 },
        { id: "gamer", name: "Productive day", icon: "sports_esports", text: "Play 10 games in the arcade", n: 10 },
        { id: "snake", name: "Long boi", icon: "gesture", text: "Reach 30 in Snake", n: 30, best: true },
        { id: "tile", name: "Power of two", icon: "grid_view", text: "Make a 512 tile", n: 512, best: true },
        { id: "flap", name: "They do fly", icon: "air", text: "Reach 15 in Flappy Tux", n: 15, best: true },
        { id: "mines", name: "Bomb squad", icon: "bomb", text: "Clear a minefield", n: 1 },
        { id: "bricks", name: "Ice breaker", icon: "ac_unit", text: "Break every block", n: 1 },
        { id: "party", name: "Party animal", icon: "celebration", text: "Turn on party mode", n: 1 },
        { id: "decor", name: "Interior designer", icon: "widgets", text: "Have 6 desktop widgets", n: 6, best: true },
        { id: "uptime", name: "Never turn it off", icon: "schedule", text: "Keep the laptop on for a whole day", n: 1 },
        { id: "looks", name: "Fashion week", icon: "styler", text: "Try 5 looks", n: 5 }
    ]
    readonly property var got: data.count ?? {}
    function value(id: string): int { return got[id] ?? 0; }
    function has(a: var): bool { return value(a.id) >= a.n; }
    readonly property int won: all.filter(a => has(a)).length
    property var latest: null
    function add(id: string, n: var): void {
        const a = all.find(x => x.id === id);
        if (!a || !Config.o.extras.trophies || has(a)) return;
        const c = Object.assign({}, got); c[id] = Math.min(a.n, a.best ? Math.max(c[id] ?? 0, n ?? 1) : (c[id] ?? 0) + (n ?? 1));
        data.count = c;
        if (c[id] >= a.n) { latest = a; hide.restart(); Sounds.play("complete"); }
    }
    Timer { id: hide; interval: 5200; onTriggered: root.latest = null }

    readonly property string cur: Panels.current
    onCurChanged: if (cur === "launcher") add("btw", 1)
    readonly property string wall: Wall.main
    property string _wall: ""
    onWallChanged: { if (_wall) add("hopper", 1); _wall = wall; }
    readonly property string artist: Media.playing ? Media.artist : ""
    onArtistChanged: if (/avril lavigne/i.test(artist)) add("skater", 1)
    readonly property int sung: Lyrics.index
    onSungChanged: if (sung > 0 && Lyrics.line) add("singer", 1)
    readonly property int hour: Clock.now.getHours()
    onHourChanged: { if (hour === 3) add("owl", 1); if (hour === 5) add("early", 1); if (Config.ready) Stats.refreshUptime(); }
    readonly property bool longUp: Stats.uptime > 86400
    onLongUpChanged: if (longUp) add("uptime", 1)
    Connections { target: Notes; function onFinished() { root.add("done", 1); } }
    Connections { target: Timers; function onWorked() { root.add("focus", 1); } }
    Connections { target: Modes; function onPartyChanged() { if (Modes.party) root.add("party", 1); } }
    readonly property int widgetCount: Config.list(Config.o.widgets.items).length
    onWidgetCountChanged: if (Config.ready) add("decor", widgetCount)
    function wipe(): void { data.count = ({}); data.scores = ({}); }
    readonly property var scores: data.scores ?? {}
    function score(game: string, n: int): bool { if (n <= (scores[game] ?? 0)) return false; const s = Object.assign({}, scores); s[game] = n; data.scores = s; return true; }
    FileView { id: view; path: Quickshell.statePath("trophies.json"); blockLoading: true; printErrors: false; onAdapterUpdated: later.restart(); JsonAdapter { id: data; property var count: ({}); property var scores: ({}) } }
    Timer { id: later; interval: 700; onTriggered: view.writeAdapter() }
    Component.onDestruction: if (later.running) view.writeAdapter()
}

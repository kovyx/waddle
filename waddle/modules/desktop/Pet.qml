import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.widgets
// Tux lives here. He walks along the bottom of the screen and the tops of your windows, naps, dances to music, and you can throw him.
PanelWindow {
    id: win
    screen: Quickshell.screens[0] ?? null
    readonly property var o: Config.o.pet
    readonly property bool over: o.where === "over"
    color: "transparent"
    WlrLayershell.namespace: "waddle-pet"
    WlrLayershell.layer: over ? WlrLayer.Top : WlrLayer.Bottom
    exclusionMode: ExclusionMode.Normal
    anchors { left: true; right: true; top: true; bottom: true }
    visible: !Hypr.fullscreen && !Modes.game
    mask: Region { item: bird }
    readonly property real sz: th.px(o.size)
    property real vx: 0
    property real vy: 0
    property int dir: 1
    property string act: "fall"         // fall | walk | sit | nap | dance | held
    property real until: 0
    property bool air: true
    property real floor: height
    readonly property bool music: o.dance && Viz.active && Viz.level > 0.03
    onMusicChanged: if (!air && act !== "held") choose()
    property bool born: false
    onWidthChanged: if (!born && width > 300) { born = true; bird.x = width * (0.35 + Math.random() * 0.4); }
    Component.onCompleted: Viz.watchers++
    Component.onDestruction: Viz.watchers--

    // tops of the windows on this workspace, best first
    property var ledges: []
    Timer { interval: 1500; repeat: true; running: win.visible && win.over && Hypr.present; triggeredOnStart: true; onTriggered: {
        Hypr.refreshWindows();
        const m = Hypr.monitorFor(win.screen), ws = m?.activeWorkspace, sx = win.screen?.x ?? 0, sy = win.screen?.y ?? 0, top = (win.screen?.height ?? 0) - win.height;
        win.ledges = (ws?.toplevels.values ?? []).map(t => t.lastIpcObject).filter(w => w?.at && w.size).map(w => ({ x: w.at[0] - sx, y: w.at[1] - sy - (Config.o.bar.position === "top" ? top : 0), w: w.size[0] })).filter(l => l.y > win.sz * 0.9 && l.y < win.height - 40 && l.w > win.sz * 1.4);
    } }
    function ground(x: real, y: real): real { let g = height; const mid = x + bird.width / 2; for (const l of ledges) if (mid > l.x && mid < l.x + l.w && l.y >= y - 6 && l.y < g) g = l.y; return g; }

    function choose(): void {
        const h = Clock.now.getHours(), r = Math.random(), e = Math.max(0.2, o.energy);
        if (music) { act = "dance"; until = Date.now() + 6000; return; }
        if ((h >= 23 || h < 6) && r < 0.72 || r < 0.12 / e) { act = "nap"; until = Date.now() + 25000 + Math.random() * 40000; }
        else if (r < 0.5 / e) { act = "sit"; until = Date.now() + (4000 + Math.random() * 9000) / e; if (Math.random() < 0.35) say(line()); }
        else { act = "walk"; dir = bird.x < 40 ? 1 : bird.x > width - bird.width - 40 ? -1 : Math.random() < 0.5 ? 1 : -1; until = Date.now() + 3000 + Math.random() * 9000; }
    }
    function line(): string {
        const l = ["I use Arch btw", "Have you updated today?", "noot noot", "Nice wallpaper", "Is there fish?", "I could fly. I just don’t want to.", "sudo pet me", "You’re doing great", "Don’t rm -rf me", "It’s not a bug, it’s a penguin", "I live here now", "Drink some water"];
        const s = [];
        if (Power.low) s.push("Battery is at " + Math.round(Power.level * 100) + "%. Plug me in!");
        if (Notes.open) s.push(Notes.open === 1 ? "One thing left to do" : Notes.open + " things left to do");
        const ev = Notes.upcoming[0]; if (ev && ev.days < 3) s.push(ev.text + (ev.days === 0 ? " is today!" : ev.days === 1 ? " is tomorrow" : " is in 2 days"));
        if (Weather.ready) s.push(Weather.temp + " outside. " + Weather.text + ".");
        if (Media.playing) s.push("I like this one");
        if (Stats.temp > 80) s.push("It is " + Stats.temp + " degrees in here");
        return s.length && Math.random() < 0.55 ? s[Math.floor(Math.random() * s.length)] : l[Math.floor(Math.random() * l.length)];
    }
    function say(t: string): void { if (!o.talk) return; talk.text = t; talk.open = true; hush.restart(); }
    Timer { id: hush; interval: 3800; onTriggered: talk.open = false }

    property real step: 0
    property bool resting: act === "nap" || act === "sit"
    FrameAnimation {
        running: win.visible && Motion.on && !(win.resting && !win.air)
        onTriggered: {
            const dt = Math.min(0.05, frameTime);
            if (win.act === "held") return;
            const g = win.ground(bird.x, bird.y + bird.height) - bird.height;
            if (bird.y < g - 1 || win.vy < 0) {
                win.air = true; win.vy += 2300 * dt; bird.y += win.vy * dt; bird.x += win.vx * dt;
                bird.spin += win.vx * dt * 0.35;
                const g2 = win.ground(bird.x, bird.y + bird.height - win.vy * dt - 2) - bird.height;
                if (bird.x < 0 || bird.x > win.width - bird.width) { win.vx *= -0.65; bird.x = Math.max(0, Math.min(win.width - bird.width, bird.x)); }
                if (bird.y >= g2 && win.vy > 0) { bird.y = g2; if (win.vy > 420) { squash.restart(); win.vy *= -0.42; win.vx *= 0.7; } else { win.vy = 0; win.vx = 0; win.air = false; bird.spin = 0; win.choose(); } }
                return;
            }
            win.air = false; bird.y = g;
            if (win.act === "walk") {
                bird.x += win.dir * 46 * Math.max(0.4, win.o.energy) * th.scale * dt; win.step += dt * 9 * Math.max(0.6, win.o.energy);
                bird.lean = Math.sin(win.step) * 6; bird.lift = Math.abs(Math.cos(win.step)) * 3;
                if (bird.x < 4) win.dir = 1; else if (bird.x > win.width - bird.width - 4) win.dir = -1;
            } else if (win.act === "dance") { win.step += dt * 8; bird.lean = Math.sin(win.step) * (5 + Viz.bass * 14); bird.lift = Viz.bass * 26; }
            if (Date.now() > win.until) win.choose();
        }
    }
    Timer { interval: 500; repeat: true; running: win.resting && !win.air; onTriggered: { bird.lean = 0; bird.lift = 0; const g = win.ground(bird.x, bird.y + bird.height) - bird.height; if (Math.abs(bird.y - g) > 2) win.act = "walk"; else if (Date.now() > win.until) win.choose(); } }
    Item {
        id: bird
        width: Math.round(win.sz * 0.86); height: win.sz; y: 0
        property real spin: 0
        property real lean: 0
        property real lift: 0
        Rectangle { visible: !win.air; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: -th.px(3) } width: parent.width * (0.8 - bird.lift * 0.006); height: th.px(8); radius: height / 2; color: "#38000000" }
        Item {
            anchors.fill: parent; anchors.bottomMargin: bird.lift
            rotation: win.air ? bird.spin : bird.lean; transformOrigin: win.air ? Item.Center : Item.Bottom
            Behavior on rotation { enabled: !win.air && win.resting; Anim {} }
            transform: Scale { id: sc; origin.x: bird.width / 2; origin.y: bird.height; xScale: 1; yScale: 1 }
            Tux { id: tx; size: win.o.size; anchors.fill: parent; mood: win.act === "nap" ? "asleep" : "awake"; transform: Scale { origin.x: tx.width / 2; xScale: win.dir < 0 ? -1 : 1; Behavior on xScale { Fade { duration: Motion.fast } } } }
        }
        SequentialAnimation { id: squash; ParallelAnimation { NumberAnimation { target: sc; property: "yScale"; to: 0.8; duration: 60 } NumberAnimation { target: sc; property: "xScale"; to: 1.16; duration: 60 } } ParallelAnimation { NumberAnimation { target: sc; property: "yScale"; to: 1; duration: 320; easing.type: Easing.OutElastic } NumberAnimation { target: sc; property: "xScale"; to: 1; duration: 320; easing.type: Easing.OutElastic } } }
        MouseArea {
            anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton; hoverEnabled: true; cursorShape: pressed ? Qt.ClosedHandCursor : Qt.OpenHandCursor
            property var trail: []
            property point grab
            property bool moved: false
            property real rub: 0
            onPressed: m => { grab = Qt.point(m.x, m.y); moved = false; trail = []; }
            onPositionChanged: m => {
                if (!(m.buttons & Qt.LeftButton)) { rub += 1; if (rub > 70) { rub = 0; tx.hop(); Trophies.add("petter", 1); win.say(["That’s nice", "More please", "A bit to the left", "Best human"][Math.floor(Math.random() * 4)]); } return; }
                const p = mapToItem(null, m.x, m.y);
                if (!moved && Math.hypot(m.x - grab.x, m.y - grab.y) < 6) return;
                moved = true; win.act = "held"; bird.spin = 0;
                bird.x = p.x - grab.x; bird.y = p.y - grab.y; trail.push([Date.now(), p.x, p.y]); if (trail.length > 7) trail.shift();
                bird.lean = Math.max(-25, Math.min(25, trail.length > 1 ? (p.x - trail[0][1]) * 0.4 : 0));
            }
            onReleased: m => {
                if (!moved) { if (m.button === Qt.RightButton) Panels.settings("tux"); else { tx.hop(); win.say(win.line()); Trophies.add("petter", 1); } return; }
                const a = trail[0], b = trail[trail.length - 1], dt = a && b ? Math.max(16, Date.now() - a[0]) / 1000 : 1;
                win.vx = a ? Math.max(-2600, Math.min(2600, (b[1] - a[1]) / dt)) : 0; win.vy = a ? Math.max(-2400, Math.min(1500, (b[2] - a[2]) / dt)) : 0;
                if (win.vy >= 0 && win.vy < 1) win.vy = 1;
                if (Math.hypot(win.vx, win.vy) > 1300) { Trophies.add("yeet", 1); win.say("Wheee"); }
                win.act = "fall"; win.air = true;
            }
        }
    }
    Rectangle {
        id: talk
        property alias text: tt.text
        property bool open: false
        width: tt.width + th.px(24); height: tt.implicitHeight + th.px(16); radius: th.corner("tooltip", th.px(14), height); color: th.surface; border.width: 1; border.color: th.outline
        x: Math.max(6, Math.min(win.width - width - 6, bird.x + bird.width / 2 - width / 2)); y: Math.max(4, bird.y - height - th.px(10))
        opacity: open ? 1 : 0; scale: open || !Motion.moves ? 1 : 0.7; transformOrigin: Item.Bottom; visible: opacity > 0
        Behavior on opacity { Fade {} } Behavior on scale { Anim {} }
        Txt { id: tt; anchors.centerIn: parent; size: 12.5; font.weight: Font.DemiBold }
    }
}

import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
Game {
    id: g
    property real by: 200
    property real vy: 0
    property var pipes: []
    property real dist: 0
    readonly property real bs: th.px(46)
    readonly property real gap: th.px(150)
    readonly property real pw: th.px(64)
    onBegin: { by = height * 0.4; vy = -200; pipes = [{ x: width + 60, h: 0.4, ok: false }]; dist = 0; }
    function flap(): void { if (kick()) return; vy = -th.px(390); }
    Keys.onPressed: e => { if ((e.key === Qt.Key_Space || e.key === Qt.Key_Up || e.key === Qt.Key_W) && !e.isAutoRepeat) { flap(); e.accepted = true; } }
    FrameAnimation { running: g.playing; onTriggered: {
        const dt = Math.min(0.04, frameTime), sp = th.px(190 + g.score * 3); g.vy += th.px(1250) * dt; g.by += g.vy * dt; g.dist += sp * dt;
        let l = g.pipes.map(p => Object.assign({}, p, { x: p.x - sp * dt })).filter(p => p.x > -g.pw - 10);
        if (l[l.length - 1].x < g.width - th.px(250)) l.push({ x: g.width + 20, h: 0.12 + Math.random() * 0.5, ok: false });
        const bx = g.width * 0.25; for (const p of l) { const t = p.h * g.height; if (p.x < bx + g.bs * 0.72 && p.x + g.pw > bx + g.bs * 0.16 && (g.by + g.bs * 0.12 < t || g.by + g.bs * 0.9 > t + g.gap)) { g.over("Bonk"); } if (!p.ok && p.x + g.pw < bx) { p.ok = true; g.score++; } }
        g.pipes = l; if (g.by > g.height - g.bs || g.by < -g.bs) g.over("Splash");
    } }
    Fx { anchors.fill: parent; kind: "live-waves"; opacity: 0.55; running: g.visible }
    Repeater { model: g.pipes.length; Item { required property int index; readonly property var p: g.pipes[index] ?? ({ x: -500, h: 0 }); x: p.x; width: g.pw; height: g.height; component Ice: Rectangle { width: parent.width; radius: th.px(10); color: th.accent; border.width: th.px(2); border.color: Qt.lighter(th.accent, 1.25); Rectangle { x: th.px(8); y: th.px(8); width: th.px(7); height: parent.height - th.px(16); radius: 4; color: "#55ffffff" } } Ice { y: -20; height: parent.p.h * g.height + 20 } Ice { y: parent.p.h * g.height + g.gap; height: g.height - y + 20 } } }
    Tux { size: 46; x: g.width * 0.25; y: g.by; rotation: Math.max(-28, Math.min(75, g.vy / th.px(9))); visible: g.state_ !== "ready" }
    MouseArea { anchors.fill: parent; enabled: g.playing; onPressed: g.flap() }
}

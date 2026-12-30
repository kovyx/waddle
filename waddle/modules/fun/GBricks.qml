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
    property real px: 200
    property real bx: 0
    property real by: 0
    property real vx: 0
    property real vy: 0
    property var bricks: []
    property int lives: 3
    property int keys: 0
    readonly property int cols: 9
    readonly property real bw: width / cols
    readonly property real bh: th.px(26)
    readonly property real pw: th.px(108)
    readonly property real r: th.px(8)
    function serve(): void { bx = px + pw / 2; by = height - th.px(46); const a = (Math.random() - 0.5) * 0.9; const sp = th.px(330 + Math.min(180, score * 3)); vx = Math.sin(a) * sp; vy = -Math.cos(a) * sp; }
    onBegin: { bricks = new Array(cols * 6).fill(1).map((_, i) => i < cols ? 2 : 1); lives = 3; px = (width - pw) / 2; serve(); }
    Keys.onPressed: e => { if (e.isAutoRepeat) return; if (e.key === Qt.Key_Left || e.key === Qt.Key_A) keys = -1; else if (e.key === Qt.Key_Right || e.key === Qt.Key_D) keys = 1; else if (e.key === Qt.Key_Space) kick(); e.accepted = e.key !== Qt.Key_Escape; }
    Keys.onReleased: e => { if (!e.isAutoRepeat) keys = 0; }
    FrameAnimation { running: g.playing; onTriggered: {
        const dt = Math.min(0.03, frameTime); if (g.keys) g.px = Math.max(0, Math.min(g.width - g.pw, g.px + g.keys * th.px(560) * dt));
        for (let k = 0; k < 2; k++) {
            const ox = g.bx, oy = g.by; g.bx += g.vx * dt / 2; g.by += g.vy * dt / 2;
            if (g.bx < g.r || g.bx > g.width - g.r) { g.vx = Math.abs(g.vx) * (g.bx < g.r ? 1 : -1); } if (g.by < g.r) g.vy = Math.abs(g.vy);
            const top = th.px(56), c = Math.floor(g.bx / g.bw), rw = Math.floor((g.by - top) / g.bh), i = rw * g.cols + c;
            if (rw >= 0 && rw < 6 && c >= 0 && c < g.cols && g.bricks[i]) { const l = g.bricks.slice(); l[i]--; g.bricks = l; g.score++; if (Math.floor((oy - top) / g.bh) !== rw) g.vy *= -1; else g.vx *= -1; if (!l.some(x => x)) { Trophies.add("bricks", 1); g.over("All clear!"); return; } }
            const py = g.height - th.px(32); if (g.vy > 0 && g.by + g.r > py && oy + g.r <= py + 6 && g.bx > g.px - g.r && g.bx < g.px + g.pw + g.r) { const h = (g.bx - g.px - g.pw / 2) / (g.pw / 2), sp = Math.hypot(g.vx, g.vy) * 1.012; g.vx = Math.sin(h * 1.05) * sp; g.vy = -Math.cos(h * 1.05) * sp; }
            if (g.by > g.height + 20) { if (--g.lives <= 0) g.over("Melted"); else g.serve(); return; }
        } } }
    Repeater { model: g.bricks.length; Rectangle { required property int index; readonly property int v: g.bricks[index] ?? 0; x: (index % g.cols) * g.bw + 2; y: th.px(56) + Math.floor(index / g.cols) * g.bh + 2; width: g.bw - 4; height: g.bh - 4; radius: th.corner("marks", th.px(6), height); color: Qt.tint(th.accent, Qt.alpha(th.accent2, Math.floor(index / g.cols) / 6)); border.width: v > 1 ? 3 : 0; border.color: th.text; opacity: v ? 1 : 0; scale: v ? 1 : 1.5; Behavior on opacity { Fade {} } Behavior on scale { Fade {} } } }
    Rectangle { x: g.px; y: g.height - th.px(32); width: g.pw; height: th.px(12); radius: 6; color: th.text }
    Rectangle { visible: g.playing; x: g.bx - g.r; y: g.by - g.r; width: g.r * 2; height: width; radius: g.r; color: th.accent2 }
    Row { x: th.px(14); y: th.px(12); spacing: 4; Repeater { model: g.lives; Icon { icon: "favorite"; fill: true; size: 20; color: th.bad } } }
    MouseArea { anchors.fill: parent; enabled: g.playing; hoverEnabled: true; onPositionChanged: m => g.px = Math.max(0, Math.min(g.width - g.pw, m.x - g.pw / 2)) }
}

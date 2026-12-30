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
    readonly property real s: Math.floor(Math.min(width / 28, height / 20))
    readonly property int cols: Math.floor(width / s)
    readonly property int rows: Math.floor(height / s)
    property var body: []
    property var food: [5, 5]
    property var dir: [1, 0]
    property var turns: []
    function feed(): void { let f; do f = [Math.floor(Math.random() * cols), Math.floor(Math.random() * rows)]; while (body.some(b => b[0] === f[0] && b[1] === f[1])); food = f; }
    onBegin: { body = [[6, 8], [5, 8], [4, 8]]; dir = [1, 0]; turns = []; feed(); }
    Keys.onPressed: e => { const d = { [Qt.Key_Left]: [-1, 0], [Qt.Key_A]: [-1, 0], [Qt.Key_Right]: [1, 0], [Qt.Key_D]: [1, 0], [Qt.Key_Up]: [0, -1], [Qt.Key_W]: [0, -1], [Qt.Key_Down]: [0, 1], [Qt.Key_S]: [0, 1] }[e.key]; if (d) { e.accepted = true; if (kick()) return; const l = turns[turns.length - 1] ?? dir; if (l[0] !== -d[0] || l[1] !== -d[1]) if (turns.length < 3 && (l[0] !== d[0] || l[1] !== d[1])) turns = [...turns, d]; } else if (e.key === Qt.Key_Space) { kick(); e.accepted = true; } }
    Timer { interval: Math.max(55, 125 - g.score * 2); repeat: true; running: g.playing; onTriggered: { if (g.turns.length) { g.dir = g.turns[0]; g.turns = g.turns.slice(1); } const h = [g.body[0][0] + g.dir[0], g.body[0][1] + g.dir[1]]; const ate = h[0] === g.food[0] && h[1] === g.food[1]; const l = ate ? g.body : g.body.slice(0, -1); if (h[0] < 0 || h[1] < 0 || h[0] >= g.cols || h[1] >= g.rows || l.some(b => b[0] === h[0] && b[1] === h[1])) { g.over("Ouch"); return; } g.body = [h, ...l]; if (ate) { g.score++; g.feed(); } } }
    Item {
        anchors.centerIn: parent; width: g.cols * g.s; height: g.rows * g.s
        Icon { visible: g.state_ !== "ready"; x: g.food[0] * g.s - 2; y: g.food[1] * g.s - 2; width: g.s + 4; height: g.s + 4; icon: "set_meal"; size: g.s / th.scale; fill: true; color: th.accent2; SequentialAnimation on scale { loops: Animation.Infinite; NumberAnimation { to: 1.2; duration: 350 } NumberAnimation { to: 0.95; duration: 350 } } }
        Repeater { model: g.body.length; Rectangle { required property int index; readonly property var b: g.body[index] ?? [0, 0]; x: b[0] * g.s + 1; y: b[1] * g.s + 1; width: g.s - 2; height: width; radius: th.corner("marks", width * 0.32, width); color: index === 0 ? th.accent : Qt.tint(th.accent, Qt.alpha(th.accent2, Math.min(0.85, index / Math.max(12, g.body.length)))); Behavior on x { enabled: index > 0 || true; NumberAnimation { duration: 60 } } Behavior on y { NumberAnimation { duration: 60 } } } }
    }
}

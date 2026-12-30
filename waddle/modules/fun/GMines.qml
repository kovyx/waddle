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
    counts: false
    readonly property int cols: 14
    readonly property int rows: 10
    readonly property int bombs: 20
    readonly property real s: Math.floor(Math.min((width - 16) / cols, (height - 16) / rows))
    property var mine: []
    property var seen: []
    property var flag: []
    property double t0: 0
    function near(i: int): var { const c = i % cols, r = Math.floor(i / cols), o = []; for (let a = -1; a < 2; a++) for (let b = -1; b < 2; b++) if ((a || b) && r + a >= 0 && r + a < rows && c + b >= 0 && c + b < cols) o.push((r + a) * cols + c + b); return o; }
    function count(i: int): int { return near(i).filter(n => mine[n]).length; }
    onBegin: { mine = []; seen = new Array(cols * rows).fill(false); flag = new Array(cols * rows).fill(false); t0 = Date.now(); }
    function dig(i: int): void {
        if (!playing || flag[i]) return;
        if (!mine.length) { const safe = [i, ...near(i)], m = new Array(cols * rows).fill(false); let n = bombs; while (n) { const k = Math.floor(Math.random() * m.length); if (!m[k] && !safe.includes(k)) { m[k] = true; n--; } } mine = m; }
        const v = seen.slice(); if (v[i]) { if (near(i).filter(n => flag[n]).length !== count(i)) return; for (const n of near(i)) if (!flag[n] && !v[n]) { if (mine[n]) { v[n] = true; seen = v; over("Boom"); return; } flood(n, v); } } else if (mine[i]) { v[i] = true; seen = mine.map((m, k) => m || v[k]); over("Boom"); return; } else flood(i, v);
        seen = v; score = Math.max(0, 999 - Math.floor((Date.now() - t0) / 1000)) * (v.filter(x => x).length === cols * rows - bombs ? 1 : 0); if (score) { Trophies.add("mines", 1); over("Cleared!"); }
    }
    function flood(i: int, v: var): void { const q = [i]; while (q.length) { const k = q.pop(); if (v[k]) continue; v[k] = true; if (!count(k)) for (const n of near(k)) if (!v[n]) q.push(n); } }
    function plant(i: int): void { if (!playing || seen[i]) return; const f = flag.slice(); f[i] = !f[i]; flag = f; }
    Keys.onPressed: e => { if (e.key === Qt.Key_Space) { kick(); e.accepted = true; } }
    Grid {
        anchors.centerIn: parent; columns: g.cols
        Repeater { model: g.cols * g.rows; Item { id: c; required property int index; readonly property bool open: !!g.seen[index]; readonly property bool boom: open && !!g.mine[index]; readonly property int n: open && !boom ? g.count(index) : 0; width: g.s; height: g.s; Rectangle { anchors { fill: parent; margins: 1.5 } radius: th.corner("marks", th.px(7), width); color: c.boom ? th.bad : c.open ? th.card : cm.containsMouse ? th.accent : th.accentDim; Behavior on color { CFade {} } } Txt { anchors.centerIn: parent; visible: c.n > 0; text: c.n; size: 17; font.weight: Font.ExtraBold; color: [th.sub, th.accent, th.good, th.bad, th.accent2, th.warn, th.text, th.text, th.text][c.n] } Icon { anchors.centerIn: parent; visible: c.boom || !!g.flag[c.index]; icon: c.boom ? "bomb" : "flag"; fill: true; size: 20; color: c.boom ? th.badInk : th.accent2 } MouseArea { id: cm; anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton; onClicked: m => m.button === Qt.RightButton ? g.plant(c.index) : g.dig(c.index) } } }
    }
}

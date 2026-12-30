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
    property var cells: []              // { id, v, r, c, dead }
    property int seq: 0
    readonly property real side: Math.min(width, height) - th.px(24)
    readonly property real cell: side / 4
    property int best: 0
    onBegin: { cells = []; best = 0; spawn(); spawn(); }
    function spawn(): void { const free = []; for (let r = 0; r < 4; r++) for (let c = 0; c < 4; c++) if (!cells.some(x => !x.dead && x.r === r && x.c === c)) free.push([r, c]); if (!free.length) return; const p = free[Math.floor(Math.random() * free.length)]; const slot = cells.findIndex(x => x.dead); const t = { id: seq++, v: Math.random() < 0.9 ? 2 : 4, r: p[0], c: p[1], dead: false, fresh: true }; cells = [...cells.filter(x => !x.dead), t]; }
    function at(l: var, r: int, c: int): var { return l.find(x => !x.dead && x.r === r && x.c === c); }
    function slide(dr: int, dc: int): void {
        const l = cells.filter(x => !x.dead).map(x => Object.assign({}, x, { fresh: false, hot: false })); let moved = false, gain = 0; const ord = [0, 1, 2, 3]; const rs = dr > 0 ? ord.slice().reverse() : ord, cs = dc > 0 ? ord.slice().reverse() : ord;
        for (const r of rs) for (const c of cs) { const t = at(l, r, c); if (!t) continue; let nr = r, nc = c; for (;;) { const a = nr + dr, b = nc + dc; if (a < 0 || b < 0 || a > 3 || b > 3) break; const o = at(l, a, b); if (!o) { nr = a; nc = b; continue; } if (o.v === t.v && !o.hot) { o.v *= 2; o.hot = true; t.dead = true; gain += o.v; best = Math.max(best, o.v); nr = a; nc = b; } break; } if (nr !== r || nc !== c) { moved = true; t.r = nr; t.c = nc; } }
        if (!moved) return; cells = l; score += gain; spawn(); Trophies.add("tile", best);
        const live = cells.filter(x => !x.dead); if (live.length === 16 && !live.some(x => live.some(y => y !== x && y.v === x.v && Math.abs(y.r - x.r) + Math.abs(y.c - x.c) === 1))) over("No moves left");
    }
    function over(v: var): void { if (state_ !== "play") return; verdict = v; state_ = "over"; record = Trophies.score("tile", score); }
    Keys.onPressed: e => { const d = { [Qt.Key_Left]: [0, -1], [Qt.Key_A]: [0, -1], [Qt.Key_Right]: [0, 1], [Qt.Key_D]: [0, 1], [Qt.Key_Up]: [-1, 0], [Qt.Key_W]: [-1, 0], [Qt.Key_Down]: [1, 0], [Qt.Key_S]: [1, 0] }[e.key]; if (d) { e.accepted = true; if (!kick()) slide(d[0], d[1]); } }
    Item {
        anchors.centerIn: parent; width: g.side; height: g.side
        Repeater { model: 16; Rectangle { required property int index; x: (index % 4) * g.cell + 4; y: Math.floor(index / 4) * g.cell + 4; width: g.cell - 8; height: width; radius: th.corner("tile", th.radiusM, width); color: th.card } }
        Repeater { model: 16; Rectangle { id: t; required property int index; readonly property var it: g.cells.filter(x => !x.dead).sort((a, b) => a.id - b.id)[index] ?? null; readonly property int lv: it ? Math.log2(it.v) : 0; visible: !!it; x: (it?.c ?? 0) * g.cell + 4; y: (it?.r ?? 0) * g.cell + 4; width: g.cell - 8; height: width; radius: th.corner("tile", th.radiusM, width); color: Qt.tint(th.accentDim, Qt.alpha(lv > 6 ? th.accent2 : th.accent, Math.min(1, (lv > 6 ? lv - 5 : lv) / 6))); Txt { anchors.centerIn: parent; text: t.it?.v ?? ""; display: true; size: t.lv > 9 ? 34 : 46; color: t.lv > 3 ? th.accentInk : th.text } readonly property int v: it?.v ?? 0; onVChanged: if (v && Motion.moves) pop.restart(); NumberAnimation { id: pop; target: t; property: "scale"; from: 0.72; to: 1; duration: 200; easing.type: Easing.OutBack } } }
    }
}

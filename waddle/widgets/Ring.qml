import QtQuick
import QtQuick.Shapes
import qs.config
Item {
    id: r
    property real value: 0
    property real thickness: 3
    property color tone: th.accent
    property color rail: th.cardPress
    implicitWidth: th.px(24); implicitHeight: implicitWidth
    property real shown: Math.max(0, Math.min(1, value))
    Behavior on shown { enabled: Motion.on; Fade { duration: Motion.slow } }
    readonly property real line: th.px(thickness)
    readonly property real round: th.corner("gauge", width, width - line)
    // Points along a rounded square from the top middle, clockwise, up to `part` of the way round. Full radius gives a circle.
    function track(part: real): var {
        const s = width - line, r = round, o = line / 2, e = s - 2 * r, q = Math.PI * r / 2, out = [];
        if (s <= 0) return [Qt.point(0, 0), Qt.point(0, 0)];
        const legs = [e / 2, q, e, q, e, q, e, q, e / 2], end = part * (4 * e + 4 * q), at = [];
        for (let i = 0, d = 0; i < legs.length; d += legs[i++]) if (d < end) at.push(d);
        for (let i = 1, n = Math.ceil(72 * part); i <= n; i++) at.push(end * i / n);
        at.sort((a, b) => a - b);
        for (const d of at) {
            let i = 0, left = d;
            while (i < 8 && left > legs[i]) left -= legs[i++];
            const side = Math.floor((i + 1) / 2) % 4;      // 0 top, 1 right, 2 bottom, 3 left
            let x, y;                                     // for the top side, turned afterwards
            if (i % 2) { const a = left / Math.max(1e-6, r); const k = (side + 3) % 4; x = s - r + r * Math.sin(a); y = r - r * Math.cos(a); for (let j = 0; j < k; j++) [x, y] = [s - y, x]; }
            else { x = (i === 0 ? s / 2 : r) + left; y = 0; for (let j = 0; j < side; j++) [x, y] = [s - y, x]; }
            out.push(Qt.point(x + o, y + o));
        }
        return out;
    }
    Shape {
        anchors.fill: parent
        preferredRendererType: Shape.CurveRenderer
        component Line_: ShapePath { fillColor: "transparent"; joinStyle: r.round < 1 ? ShapePath.MiterJoin : ShapePath.RoundJoin }
        Line_ { strokeWidth: r.line; strokeColor: r.rail; PathPolyline { path: r.track(1) } }
        Line_ { strokeWidth: r.shown > 0.005 ? r.line : -1; strokeColor: r.tone; capStyle: r.round < 1 ? ShapePath.FlatCap : ShapePath.RoundCap; PathPolyline { path: r.track(Math.max(0.006, r.shown)) } }
    }
}

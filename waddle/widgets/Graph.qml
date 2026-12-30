import QtQuick
import QtQuick.Shapes
import qs.config
// A line over time with a soft fill under it. Values 0 to `peak`, newest on the right.
Item {
    id: g
    property var values: []
    property var values2: []
    property real peak: 1
    property int span: 60
    property color tone: th.accent
    property color tone2: th.accent2
    property bool grid: true
    clip: true
    Repeater { model: g.grid ? 3 : 0; Rectangle { required property int index; width: g.width; height: 1; y: Math.round(g.height * (index + 1) / 4); color: th.outline } }
    function pts(v: var): var {
        const n = v.length; if (n < 2) return [];
        const t = Math.max(1e-6, peak), out = v.map((y, i) => Qt.point(g.width * (span - n + i) / (span - 1), th.px(2) + (g.height - th.px(4)) * (1 - Math.min(1, y / t))));
        return [Qt.point(out[0].x, g.height + 3), ...out, Qt.point(g.width + 3, out[n - 1].y), Qt.point(g.width + 3, g.height + 3)];
    }
    component L: ShapePath { property color c; property var v; strokeWidth: th.px(2); strokeColor: c; joinStyle: ShapePath.RoundJoin; fillGradient: LinearGradient { y1: 0; y2: g.height; GradientStop { position: 0; color: Qt.alpha(g.tone, 0.45) } GradientStop { position: 1; color: Qt.alpha(g.tone, 0.02) } } PathPolyline { path: v } }
    Shape { anchors.fill: parent; visible: g.values2.length > 1; preferredRendererType: Shape.CurveRenderer; ShapePath { strokeWidth: th.px(2); strokeColor: g.tone2; fillColor: "transparent"; joinStyle: ShapePath.RoundJoin; PathPolyline { path: g.pts(g.values2) } } }
    Shape { anchors.fill: parent; visible: g.values.length > 1; preferredRendererType: Shape.CurveRenderer; L { c: g.tone; v: g.pts(g.values) } }
}

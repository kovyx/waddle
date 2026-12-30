import QtQuick
import QtQuick.Shapes
import qs.config
import qs.services
// The music as bars, mirrored bars, a wave or a ring
Item {
    id: b
    property string mode: "bars"        // bars | mirror | wave | ring
    property color tone: th.accent
    property color tone2: th.accent2
    property int count: 48
    property real gap: 0.32
    property real inner: 0.62           // hole of the ring
    property bool live: true
    property bool _on: false
    function sync(): void { const w = live; if (w !== _on) { _on = w; Viz.watchers += w ? 1 : -1; } }
    onLiveChanged: sync()
    Component.onCompleted: sync()
    Component.onDestruction: if (_on) Viz.watchers--
    function at(i: int): real { return Viz.bars[Math.floor(i * 48 / count)] ?? 0; }
    Loader {
        anchors.fill: parent
        sourceComponent: b.mode === "wave" ? wave : b.mode === "ring" ? ring : bars
    }
    Component {
        id: bars
        Item {
            Repeater {
                model: b.count
                Rectangle {
                    required property int index
                    readonly property real v: b.at(b.mode === "mirror" ? Math.abs(index - b.count / 2 + 0.5) * 1.95 : index)
                    width: b.width / b.count * (1 - b.gap); height: Math.max(width * 0.6, b.height * Math.min(1, v)); radius: th.corner("marks", width / 2, width)
                    x: index * b.width / b.count; y: b.mode === "mirror" ? (b.height - height) / 2 : b.height - height
                    color: Qt.tint(b.tone, Qt.alpha(b.tone2, index / b.count))
                    Behavior on height { SmoothedAnimation { velocity: b.height * 7 } }
                }
            }
        }
    }
    Component {
        id: ring
        Item {
            id: rg
            readonly property real r: Math.min(width, height) / 2
            Repeater {
                model: b.count
                Item {
                    required property int index
                    readonly property real v: b.at(Math.abs(index - b.count / 2 + 0.5) * 1.95)
                    x: rg.width / 2; y: rg.height / 2; rotation: index * 360 / b.count
                    Rectangle {
                        width: Math.max(2, rg.r * b.inner * 6.283 / b.count * (1 - b.gap)); height: width + rg.r * (1 - b.inner) * Math.min(1, parent.v); radius: width / 2
                        x: -width / 2; y: -rg.r * b.inner - height; color: Qt.tint(b.tone, Qt.alpha(b.tone2, Math.abs(parent.index / b.count * 2 - 1)))
                        Behavior on height { SmoothedAnimation { velocity: rg.r * 5 } }
                    }
                }
            }
        }
    }
    Component {
        id: wave
        Shape {
            preferredRendererType: Shape.CurveRenderer
            function line(shift: int): var {
                const k = [], n = 13, out = [];
                for (let i = 0; i <= n; i++) { let s = 0; for (let j = 0; j < 4; j++) s += Viz.bars[Math.min(47, i * 3 + j + shift)] ?? 0; k.push(i === 0 || i === n ? 0 : s / 4); }
                for (let i = 0; i < n; i++) for (let j = 0; j < 8; j++) { const f = (1 - Math.cos(j / 8 * Math.PI)) / 2; out.push(Qt.point((i + j / 8) / n * b.width, b.height * (1 - 0.96 * Math.min(1, 1.25 * (k[i] * (1 - f) + k[i + 1] * f))))); }
                return [Qt.point(0, b.height + 4), ...out, Qt.point(b.width, b.height + 4)];
            }
            ShapePath { strokeWidth: -1; fillColor: Qt.alpha(b.tone2, 0.45); PathPolyline { id: pl2 } }
            ShapePath { strokeWidth: th.px(2); strokeColor: b.tone; fillColor: Qt.alpha(b.tone, 0.35); PathPolyline { id: pl } }
            Component.onCompleted: { pl.path = Qt.binding(() => line(0)); pl2.path = Qt.binding(() => line(3)); }
        }
    }
}

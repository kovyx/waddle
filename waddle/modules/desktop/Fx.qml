import QtQuick
import qs.config
import qs.services
// One GPU effect from assets/fx: weather over the wallpaper, or a whole live wallpaper ("live-…")
ShaderEffect {
    id: fx
    property string kind: ""
    property bool running: visible
    property real speed: 1
    property real amount: 1
    property bool beat: true
    property real time: 40
    property real bass: 0
    property color c1: th.pal.accent
    property color c2: th.pal.accent2
    property color c3: th.dark ? th.pal.raised : th.pal.accentDim
    property var src: null
    property size res: Qt.size(Math.max(1, width), Math.max(1, height))
    readonly property real wantBass: beat && Viz.active ? Viz.bass : 0
    Behavior on c1 { ColorAnimation { duration: 900 } }
    Behavior on c2 { ColorAnimation { duration: 900 } }
    Behavior on c3 { ColorAnimation { duration: 900 } }
    blending: !kind.startsWith("live") && kind !== "glass"
    fragmentShader: kind ? Qt.resolvedUrl("../../assets/fx/" + kind + ".frag.qsb") : ""
    FrameAnimation {
        running: fx.running && fx.kind !== "" && Motion.moves
        onTriggered: { const dt = Math.min(0.1, frameTime); fx.time = (fx.time + dt * fx.speed) % 3600; fx.bass += (fx.wantBass - fx.bass) * Math.min(1, dt * 14); }
    }
}

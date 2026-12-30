import QtQuick
import Quickshell.Widgets
import qs.config
import qs.services
// The slab of a customised surface, see assets/fx/slab.frag
Item {
    id: sl
    property real radius: th.radius
    property var look: th.look
    property color edgeColor: th.outline
    readonly property string fill: look.fill ?? "flat"
    readonly property real glow: Math.min(26, th.px(look.glow ?? 0))
    readonly property string line: look.line ?? "soft"
    readonly property int pattern: ["none", "grain", "dots", "grid", "stripes", "waves", "aurora", "stars", "scan"].indexOf(look.pattern ?? "none")
    readonly property bool moves: Motion.moves && visible && ((look.spin ?? 0) > 0 && (look.border ?? th.edge) > 0 || pattern > 0 && (look.patternMove ?? true))
    readonly property bool beats: visible && (look.glowBeat ?? false) && glow > 0
    onBeatsChanged: Viz.watchers += beats ? 1 : -1
    Component.onDestruction: if (beats) Viz.watchers--
    Loader {
        active: sl.fill === "picture" && !!sl.look.picture; anchors.fill: parent
        sourceComponent: ClippingRectangle { radius: sl.radius; color: "transparent"; Image { anchors.fill: parent; source: "file://" + Config.expand(sl.look.picture); sourceSize: Qt.size(900, 900); fillMode: Image.PreserveAspectCrop; asynchronous: true } }
    }
    ShaderEffect {
        id: fx
        anchors { fill: parent; margins: -pad }
        readonly property real pad: Math.ceil(sl.glow) + 1
        readonly property vector2d size: Qt.vector2d(Math.max(1, sl.width), Math.max(1, sl.height))
        readonly property real radius: Math.min(sl.radius, sl.width / 2, sl.height / 2)
        property real time: 7
        readonly property real edge: sl.look.border !== undefined ? th.px(sl.look.border) : th.edge
        readonly property real glow: sl.glow
        readonly property real angle: (sl.look.angle ?? 135) * Math.PI / 180
        readonly property real fill: sl.fill === "gradient" ? 1 : sl.fill === "round" ? 2 : 0
        readonly property real shine: sl.look.sheen ?? 1
        readonly property real pattern: Math.max(0, sl.pattern)
        readonly property real amount: sl.look.patternAmount ?? 0.4
        readonly property real runs: sl.look.spin ?? 0
        readonly property real rainbow: sl.line === "rainbow" ? 1 : 0
        property real beat: 0.25
        readonly property real alpha: sl.fill === "picture" ? sl.look.dim ?? 0.35 : th.glassAlpha
        readonly property color c1: Qt.alpha(th.bg, alpha)
        readonly property color c2: Qt.alpha(sl.look.color2 ?? th.accent, sl.look.color2 ? alpha : Math.min(alpha, 0.7))
        readonly property color own: sl.look.lineColor ?? th.accent
        readonly property color l1: sl.line === "soft" ? sl.edgeColor : sl.line === "own" ? own : th.accent
        readonly property color l2: sl.line === "two" ? th.accent2 : l1
        readonly property color halo: Qt.alpha(sl.look.glowColor ?? th.accent, 0.8)
        readonly property color pc: th.accent
        readonly property color pd: th.accent2
        readonly property color sc: Qt.alpha(th.dark ? th.accent : "#ffffff", th.dark ? 0.09 : 0.35)
        blending: true
        fragmentShader: Qt.resolvedUrl("../assets/fx/slab.frag.qsb")
        FrameAnimation { running: sl.moves; onTriggered: fx.time = (fx.time + Math.min(0.1, frameTime)) % 3600 }
        FrameAnimation { running: sl.beats && Motion.moves; onTriggered: fx.beat += ((Viz.active ? Viz.bass * 1.1 : 0.1) - fx.beat) * Math.min(1, frameTime * 12) }
    }
}

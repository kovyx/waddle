import QtQuick
import qs.config
// One movable part of a panel. It drops in like Pop does, and draws its own slab once it was given a style of its own.
Item {
    id: b
    required property string part           // "controls/music"
    readonly property QtObject th: Skins.of(part)
    readonly property bool slab: Skins.slab(part)
    readonly property real inset: slab ? th.px(10) : 0
    property bool here: true                // false: nothing to show right now
    property int order: 0
    property bool still: false
    default property alias inner: hold.data
    property alias hold: hold
    // Progress, not pixels: a new style may change the pixels at any time
    property real seen: 1
    property real up: 1
    Component.onCompleted: { if (!still && Motion.on) seen = 0; if (!still && Motion.moves) up = 0; come.running = !still && Motion.on; }
    implicitHeight: hold.childrenRect.height + inset * 2
    Loader { active: b.slab; anchors.fill: parent; sourceComponent: Glass { radius: b.th.corner("card", b.th.radiusM, height) } }
    Item {
        id: hold
        x: b.inset; y: b.inset; width: b.width - b.inset * 2; height: childrenRect.height
        opacity: b.seen
        transform: Translate { y: (1 - b.up) * b.th.px(14) }
    }
    SequentialAnimation {
        id: come
        PauseAnimation { duration: 40 * Motion.k + b.order * Motion.step }
        ParallelAnimation { Fade { target: b; property: "seen"; to: 1; duration: Motion.normal } Anim { target: b; property: "up"; to: 1; duration: Motion.slow } }
    }
}

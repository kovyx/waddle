import QtQuick
import qs.config
// Drops its content in, a beat after the one before it. Put `order` on siblings to stagger a panel.
Item {
    id: p
    property int order: 0
    property real rise: 14
    property real seen: 1
    property real up: 1
    Component.onCompleted: { if (Motion.on) seen = 0; if (Motion.moves) up = 0; come.running = Motion.on; }
    default property alias inner: box.data
    implicitWidth: box.childrenRect.width
    implicitHeight: box.childrenRect.height
    Item {
        id: box
        width: p.width; height: p.height
        opacity: p.seen
        transform: Translate { y: (1 - p.up) * th.px(p.rise) }
    }
    SequentialAnimation {
        id: come
        PauseAnimation { duration: 40 * Motion.k + p.order * Motion.step }
        ParallelAnimation {
            Fade { target: p; property: "seen"; to: 1; duration: Motion.normal }
            Anim { target: p; property: "up"; to: 1; duration: Motion.slow }
        }
    }
}

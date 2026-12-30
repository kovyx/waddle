import QtQuick
import qs.config
import "../config/colors.js" as C
// Slider. `value` follows the source; while dragging it shows the finger, not the source, so it never jumps back.
Item {
    id: s
    property real value: 0
    property real from: 0
    property real to: 1
    property real step: 0
    property string icon: ""
    property bool thick: false
    property bool dim: false
    property bool wheel: true           // off inside scrolling pages, so scrolling past never changes a setting
    readonly property string kind: thick ? "bigSlider" : "slider"
    readonly property var look: th.kind(kind)
    property color tone: th.accent
    readonly property color paint: look.on ?? tone
    readonly property bool dragging: ma.pressed
    property real live: value
    readonly property real shownValue: dragging ? live : value
    readonly property real frac: Math.max(0, Math.min(1, (shownValue - from) / Math.max(1e-6, to - from)))
    signal moved(real v)
    signal released(real v)
    signal iconClicked()
    implicitWidth: th.px(200)
    implicitHeight: th.px(thick ? 44 * (look.size ?? 1) : 24)

    function at(x: real): real {
        const pad = thick ? 0 : knob.width / 2;
        let v = from + Math.max(0, Math.min(1, (x - pad) / Math.max(1, width - pad * 2))) * (to - from);
        if (step > 0) v = Math.round(v / step) * step;
        return Math.max(from, Math.min(to, v));
    }
    function nudge(d: int): void {
        const by = step > 0 ? step : (to - from) / 20, v = Math.max(from, Math.min(to, value + d * by));
        moved(v); released(v);
    }
    Rectangle {
        id: track
        anchors.verticalCenter: parent.verticalCenter
        width: parent.width; height: s.thick ? parent.height : th.px(6 * (s.look.size ?? 1))
        radius: s.thick ? th.corner("sliderThick", th.radiusM, height) : th.corner("slider", height / 2, height)
        color: s.look.off ?? th.card
        border.width: th.px(s.look.edge ?? 0); border.color: s.look.line ?? th.accent
        clip: false
        Rectangle {
            height: parent.height
            width: s.thick ? Math.max(parent.height * 0.5, parent.width * s.frac) : knob.x + knob.width / 2
            radius: parent.radius
            color: s.dim ? th.faint : s.paint
            Behavior on width { enabled: s.thick && !s.dragging && Motion.on; Fade { duration: Motion.normal } }
            Behavior on color { CFade {} }
        }
    }
    Rectangle {
        id: knob
        visible: !s.thick
        width: th.px(18); height: width; radius: th.corner("sliderKnob", width / 2, width)
        anchors.verticalCenter: parent.verticalCenter
        x: s.frac * (parent.width - width)
        color: s.dim ? th.faint : s.paint
        border.width: th.px(3); border.color: th.surface
        scale: ma.pressed ? 1.25 : ma.containsMouse ? 1.12 : 1
        Behavior on scale { enabled: Motion.moves; Anim {} }
        Behavior on x { enabled: !s.dragging && Motion.on; Fade { duration: Motion.normal } }
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        preventStealing: true
        cursorShape: Qt.PointingHandCursor
        onPressed: m => { s.live = s.at(m.x); s.moved(s.live); }
        onPositionChanged: m => { if (pressed) { s.live = s.at(m.x); s.moved(s.live); } }
        onReleased: s.released(s.live)
        onWheel: w => { if (!s.wheel) w.accepted = false; else s.nudge(w.angleDelta.y > 0 ? 1 : -1); }
    }
    Icon {
        visible: s.thick && s.icon !== ""
        icon: s.icon; size: 20; fill: true
        x: th.px(12); anchors.verticalCenter: parent.verticalCenter
        color: s.frac * s.width > x + width ? (s.dim ? th.bg : s.look.on ? C.ink(Qt.color(s.look.on)) : th.accentInk) : s.look.off ? C.ink(Qt.color(s.look.off)) : th.text
        MouseArea { anchors { fill: parent; margins: -th.px(8) } cursorShape: Qt.PointingHandCursor; onClicked: s.iconClicked() }
    }
}

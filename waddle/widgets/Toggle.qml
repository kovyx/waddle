import QtQuick
import qs.config
import "../config/colors.js" as C
Item {
    id: t
    readonly property string kind: "toggle"
    readonly property var look: th.kind("toggle")
    property bool checked: false
    property bool available: true
    signal toggled(bool on)
    implicitWidth: th.px(46); implicitHeight: th.px(26)
    opacity: available ? 1 : 0.4
    Accessible.role: Accessible.CheckBox
    Accessible.checked: checked
    Rectangle {
        anchors.fill: parent; radius: th.corner("toggle", height / 2, height)
        color: t.checked ? t.look.on ?? th.accent : t.look.off ?? th.cardPress
        border.width: t.look.edge !== undefined ? th.px(t.look.edge) : t.checked ? 0 : 1; border.color: t.look.line ?? (t.look.edge ? th.accent : th.outline)
        Behavior on color { CFade {} }
    }
    Rectangle {
        id: knob
        readonly property real pad: th.px(4)
        y: pad; height: parent.height - pad * 2
        width: ma.pressed ? height * 1.35 : height
        x: t.checked ? parent.width - width - pad : pad
        radius: th.corner("toggleKnob", height / 2, height)
        color: t.checked ? (t.look.on ? C.ink(Qt.color(t.look.on)) : th.accentInk) : t.look.off ? C.ink(Qt.color(t.look.off)) : th.sub
        Behavior on x { enabled: Motion.moves; Anim {} }
        Behavior on width { enabled: Motion.moves; Anim {} }
        Behavior on color { CFade {} }
    }
    MouseArea { id: ma; anchors.fill: parent; enabled: t.available; cursorShape: Qt.PointingHandCursor; onClicked: t.toggled(!t.checked) }
}

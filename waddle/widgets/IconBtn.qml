import QtQuick
import qs.config
Tap {
    id: b
    kind: "iconButton"
    property string icon: ""
    property real iconSize: 20
    property real size: 36
    property color iconColor: ink
    property bool fill: active
    property string label: ""       // for screen readers
    implicitWidth: th.px(size); implicitHeight: th.px(size)
    radius: th.corner("iconButton", th.radiusM, height)
    Accessible.role: Accessible.Button
    Accessible.name: label || icon
    Icon {
        anchors.centerIn: parent
        icon: b.icon; size: b.iconSize; fill: b.fill; color: b.iconColor
        Behavior on color { CFade {} }
        scale: b.hovered && Motion.moves ? 1.12 : 1
        Behavior on scale { enabled: Motion.moves; Anim {} }
    }
}

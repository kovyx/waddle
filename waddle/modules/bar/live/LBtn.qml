import QtQuick
import qs.config
import qs.widgets
// Round button that works on the black island
Rectangle {
    id: b
    property var isl
    property string icon: ""
    property real size: 34
    property bool strong: false
    signal clicked()
    width: th.px(size); height: width; radius: th.corner("iconButton", width / 2, width)
    color: strong ? (isl?.tone ?? th.accent) : Qt.alpha(isl?.ink ?? th.text, ma.pressed ? 0.26 : ma.containsMouse ? 0.16 : 0)
    Behavior on color { CFade {} }
    scale: ma.pressed && Motion.moves ? 0.88 : 1; Behavior on scale { enabled: Motion.moves; Anim {} }
    Icon { anchors.centerIn: parent; icon: b.icon; size: b.size * 0.62; fill: true; color: b.strong ? "#101014" : b.isl?.ink ?? th.text }
    MouseArea { id: ma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: b.clicked() }
}

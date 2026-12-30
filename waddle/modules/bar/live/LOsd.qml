import QtQuick
import qs.config
import qs.services
import qs.widgets
// Volume, brightness, Caps Lock and so on
Item {
    id: s
    property var isl
    readonly property bool bar: Osd.value >= 0
    implicitWidth: bar ? th.px(320) : ic.width + lb.implicitWidth + th.px(56); implicitHeight: th.px(52)
    Icon { id: ic; x: th.px(18); anchors.verticalCenter: parent.verticalCenter; width: th.px(26); icon: Osd.icon; size: 23; fill: true; color: s.isl?.ink ?? "white"; transformOrigin: Item.Center }
    Rectangle {
        visible: s.bar; x: th.px(56); width: parent.width - th.px(126); height: th.px(9); anchors.verticalCenter: parent.verticalCenter; radius: th.corner("osdBar", height / 2, height); color: Qt.alpha(s.isl?.ink ?? "white", 0.18)
        Rectangle { height: parent.height; radius: parent.radius; width: Math.max(Osd.value > 0 ? height : 0, parent.width * Math.min(1, Osd.value)); color: Osd.value > 1 ? th.warn : s.isl?.tone ?? "white"; Behavior on width { enabled: Motion.on; Fade {} } }
    }
    Txt { id: lb; anchors { right: parent.right; rightMargin: th.px(18); verticalCenter: parent.verticalCenter; verticalCenterOffset: 1 } text: Osd.label; display: true; size: 21; color: s.isl?.ink ?? "white"; elide: Text.ElideNone }
    SequentialAnimation { id: bump; NumberAnimation { target: ic; property: "scale"; to: 1.28; duration: 70 } Anim { target: ic; property: "scale"; to: 1 } }
    Connections { target: Osd; function onStampChanged() { if (Motion.moves) bump.restart(); } }
}

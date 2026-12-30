import QtQuick
import qs.config
import qs.services
import qs.widgets
// The charger went in
Item {
    id: s
    property var isl
    implicitWidth: th.px(290); implicitHeight: th.px(58)
    Rectangle {
        anchors { fill: parent; margins: th.px(7) } radius: th.corner("osdBar", height / 2, height); color: Qt.alpha("#4ade80", 0.18)
        Rectangle { id: f; height: parent.height; radius: parent.radius; color: "#4ade80"; width: height; NumberAnimation on width { to: Math.max(f.height, (s.implicitWidth - th.px(14)) * Power.level); duration: Math.max(1, Motion.slow * 2.4); easing.type: Easing.OutCubic } }
        Icon { x: th.px(14); anchors.verticalCenter: parent.verticalCenter; icon: "bolt"; fill: true; size: 24; color: "#062611" }
        Txt { x: th.px(44); anchors.verticalCenter: parent.verticalCenter; text: "Charging"; size: 14; font.weight: Font.Bold; color: Power.level > 0.45 ? "#062611" : s.isl?.ink ?? "white" }
        Txt { anchors { right: parent.right; rightMargin: th.px(16); verticalCenter: parent.verticalCenter; verticalCenterOffset: 1 } text: Math.round(Power.level * 100) + "%"; display: true; size: 24; color: Power.level > 0.92 ? "#062611" : s.isl?.ink ?? "white" }
    }
}

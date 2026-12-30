import QtQuick
import qs.config
import qs.widgets
// List row: icon, title, subtitle, things on the right
Tap {
    id: r
    property string icon: ""
    property string title: ""
    property string sub: ""
    property bool on: false
    property alias side: sideRow.data
    width: parent?.width ?? 0; height: th.px(52)
    fillColor: "transparent"
    Rectangle { anchors.fill: parent; radius: r.radius; color: th.accent; opacity: r.on ? 0.18 : 0; Behavior on opacity { Fade {} } }
    Icon { id: ic; icon: r.icon; size: 21; fill: r.on; color: r.on ? th.accent : th.text; x: th.px(12); anchors.verticalCenter: parent.verticalCenter }
    Column {
        anchors { left: ic.right; leftMargin: th.px(12); right: sideRow.left; rightMargin: th.px(8); verticalCenter: parent.verticalCenter }
        Txt { width: parent.width; text: r.title; size: 13.5; font.weight: r.on ? Font.DemiBold : Font.Medium }
        Txt { width: parent.width; visible: text !== ""; text: r.sub; size: 11.5; color: th.sub }
    }
    Row { id: sideRow; anchors { right: parent.right; rightMargin: th.px(10); verticalCenter: parent.verticalCenter } spacing: th.px(6) }
}

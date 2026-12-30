import QtQuick
import qs.config
Column {
    property string title: ""
    property string body: ""
    property string mood: "asleep"
    spacing: th.px(8)
    Tux { anchors.horizontalCenter: parent.horizontalCenter; size: 84; mood: parent.mood; visible: Theme.a.penguin }
    Txt { anchors.horizontalCenter: parent.horizontalCenter; text: parent.title; size: 14; font.weight: Font.DemiBold }
    Txt { anchors.horizontalCenter: parent.horizontalCenter; text: parent.body; size: 12; color: th.sub; visible: text !== ""; width: Math.min(implicitWidth, parent.width); wrapMode: Text.Wrap; horizontalAlignment: Text.AlignHCenter }
}

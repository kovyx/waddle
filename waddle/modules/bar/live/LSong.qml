import QtQuick
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
// A new song starts
Item {
    id: s
    property var isl
    implicitWidth: th.px(74) + Math.min(th.px(300), Math.max(a.implicitWidth, b.implicitWidth)) + th.px(24); implicitHeight: th.px(66)
    ClippingRectangle {
        x: th.px(12); anchors.verticalCenter: parent.verticalCenter; width: th.px(46); height: width; radius: th.corner("albumArt", th.px(12), width); color: "#33ffffff"
        Image { anchors.fill: parent; source: Media.art; sourceSize: Qt.size(128, 128); fillMode: Image.PreserveAspectCrop; asynchronous: true }
        NumberAnimation on rotation { from: -90; to: 0; duration: Math.max(1, Motion.enter * 1.6); easing.type: Easing.OutBack; running: Motion.moves }
    }
    Column {
        x: th.px(72); anchors.verticalCenter: parent.verticalCenter
        Txt { id: a; width: Math.min(implicitWidth, th.px(300)); text: Media.title; size: 15; font.weight: Font.Bold; color: s.isl?.ink ?? "white" }
        Txt { id: b; width: Math.min(implicitWidth, th.px(300)); text: Media.artist; size: 12; color: s.isl?.soft ?? "white" }
    }
}

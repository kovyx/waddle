import QtQuick
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.bar
BarItem {
    id: it
    shownInBar: Media.active
    panel: "media"; tip: Media.artist ? Media.title + " – " + Media.artist : Media.title
    onMiddleClicked: Media.toggle()
    onRightClicked: Media.toggle()
    onScrolled: d => d > 0 ? Media.prev() : Media.next()
    readonly property color ink: lit ? th.accentInk : th.text
    ClippingRectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: th.px(24); height: width; radius: th.corner("barArt", th.px(7), height); color: th.accentDim
        Image { id: art; anchors.fill: parent; source: Media.art; sourceSize: Qt.size(48, 48); fillMode: Image.PreserveAspectCrop; asynchronous: true }
        Rectangle { anchors.fill: parent; color: "#000000"; opacity: art.status === Image.Ready ? 0.35 : 0 }
        Icon { anchors.centerIn: parent; icon: Media.playing ? "pause" : "play_arrow"; fill: true; size: 16; color: "#ffffff" }
        TapHandler { onTapped: Media.toggle() }
    }
    Txt { text: Media.title; size: 12.5; font.weight: Font.Medium; color: it.ink; width: Math.min(implicitWidth, th.px(Config.o.bar.mediaWidth)); height: parent.height; opacity: Media.playing ? 1 : 0.6; Behavior on opacity { Fade {} } }
}

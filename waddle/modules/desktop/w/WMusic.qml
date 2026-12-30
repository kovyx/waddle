import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
DW {
    id: w
    pad: 14; glass: style !== 1
    readonly property bool idle: !Media.active
    component Pic: ClippingRectangle { id: pc; property real r: th.corner("albumArt", th.radiusM, width); radius: r; color: th.accentDim; Icon { anchors.centerIn: parent; icon: "music_note"; size: parent.width / th.scale * 0.4; color: th.sub } Image { anchors.fill: parent; source: Media.art; sourceSize: Qt.size(400, 400); fillMode: Image.PreserveAspectCrop; asynchronous: true; retainWhileLoading: true } }
    component Keys: Row { spacing: th.px(4); IconBtn { flat: true; size: 34; icon: "skip_previous"; fill: true; onClicked: Media.prev() } IconBtn { size: 38; icon: Media.playing ? "pause" : "play_arrow"; fill: true; onClicked: Media.toggle() } IconBtn { flat: true; size: 34; icon: "skip_next"; fill: true; onClicked: Media.next() } }
    Loader { sourceComponent: [card, disc, poster][w.style] ?? card }
    Component {
        id: card
        Item {
            width: th.px(330); height: th.px(92)
            Bands { width: parent.width; height: parent.height; opacity: 0.22; count: 32 }
            Pic { id: a; width: th.px(92); height: width }
            Column {
                x: a.width + th.px(14); width: parent.width - x; anchors.verticalCenter: parent.verticalCenter
                Txt { width: parent.width; text: w.idle ? "Nothing playing" : Media.title; size: 15; font.weight: Font.Bold }
                Txt { width: parent.width; text: w.idle ? "Put something on" : Media.artist; size: 12.5; color: th.sub }
                Item { width: 1; height: th.px(5) }
                Keys { x: -th.px(5) }
            }
        }
    }
    Component {
        id: disc
        Item {
            width: th.px(300); height: width
            Bands { anchors.fill: parent; mode: "ring"; count: 72; inner: 0.76; tone: th.dark ? th.accent : "#ffffff" }
            Item {
                anchors.centerIn: parent; width: th.px(212); height: width
                RotationAnimation on rotation { from: 0; to: 360; duration: 9000; loops: Animation.Infinite; running: Motion.moves; paused: !Media.playing }
                Rectangle { anchors.fill: parent; radius: width / 2; color: "#0c0c10"; Repeater { model: 9; Rectangle { required property int index; anchors.centerIn: parent; width: parent.width - th.px(10 + index * 9); height: width; radius: width / 2; color: "transparent"; border.width: 1; border.color: "#16ffffff" } } }
                Pic { anchors.centerIn: parent; width: parent.width * 0.56; height: width; r: width / 2 }
                Rectangle { anchors.centerIn: parent; width: th.px(13); height: width; radius: width / 2; color: "#0c0c10"; border.width: 2; border.color: "#40ffffff" }
            }
            TapHandler { enabled: !w.preview; onTapped: Media.toggle() }
        }
    }
    Component {
        id: poster
        Column {
            width: th.px(230); spacing: th.px(8)
            Pic { width: parent.width; height: width }
            Txt { width: parent.width; text: w.idle ? "Nothing playing" : Media.title; display: true; size: 28; height: th.px(30) }
            Item { width: parent.width; height: th.px(38); Txt { width: parent.width - ks.width; height: parent.height; text: w.idle ? "" : Media.artist; size: 13; color: th.sub } Keys { id: ks; anchors.right: parent.right } }
        }
    }
}

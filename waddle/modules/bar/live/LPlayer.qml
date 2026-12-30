import QtQuick
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
// Opened while music plays: the whole player
Item {
    id: s
    property var isl
    readonly property var p: Media.player
    readonly property color ink: isl?.ink ?? "white"
    readonly property color soft: isl?.soft ?? "white"
    implicitWidth: th.px(490); implicitHeight: th.px(196)
    Timer { interval: 500; repeat: true; running: s.visible && Media.playing; onTriggered: s.p?.positionChanged() }
    ClippingRectangle {
        anchors { fill: parent; margins: th.px(6) } radius: th.corner("albumArt", th.px(20), height); color: "transparent"
        Image { anchors.fill: parent; source: Media.art; sourceSize: Qt.size(48, 48); fillMode: Image.PreserveAspectCrop; asynchronous: true; smooth: true; opacity: 0.42 }
        Rectangle { anchors.fill: parent; gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: Qt.alpha(s.isl?.ground ?? "black", 0.25) } GradientStop { position: 1; color: Qt.alpha(s.isl?.ground ?? "black", 0.85) } } }
        Bands { visible: Config.o.island.bars; anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: th.px(64); opacity: 0.4; tone: s.isl?.tone ?? "white"; tone2: s.isl?.tone2 ?? "white"; live: s.visible && Config.o.island.bars }
    }
    ClippingRectangle {
        id: art
        x: th.px(20); y: th.px(20); width: th.px(112); height: width; radius: th.corner("albumArt", th.px(18), width); color: "#22ffffff"
        Icon { anchors.centerIn: parent; icon: "album"; size: 50; color: s.soft }
        Image { anchors.fill: parent; source: Media.art; sourceSize: Qt.size(256, 256); fillMode: Image.PreserveAspectCrop; asynchronous: true }
        scale: Media.playing || !Motion.moves ? 1 + Viz.bass * 0.045 : 0.92; Behavior on scale { SmoothedAnimation { velocity: 0.9 } }
    }
    Column {
        x: th.px(148); y: th.px(20); width: parent.width - x - th.px(22); spacing: th.px(1)
        Item { width: parent.width; height: th.px(24); Txt { height: parent.height; width: parent.width - tm.width - th.px(10); text: Media.title; size: 17; font.weight: Font.Bold; color: s.ink } Txt { id: tm; anchors.right: parent.right; height: parent.height; text: Clock.time; display: true; size: 20; color: s.soft } }
        Txt { width: parent.width; text: Media.artist; size: 13; color: s.soft }
        Txt { width: parent.width; height: th.px(24); text: Lyrics.synced && Lyrics.index >= 0 ? Lyrics.line || "♪" : " "; size: 13; font.italic: true; font.weight: Font.DemiBold; color: s.isl?.tone ?? "white" }
    }
    Row {
        x: th.px(144); y: th.px(92); spacing: th.px(4)
        LBtn { isl: s.isl; icon: "shuffle"; size: 32; visible: s.p?.shuffleSupported ?? false; opacity: s.p?.shuffle ? 1 : 0.6; anchors.verticalCenter: parent.verticalCenter; onClicked: s.p.shuffle = !s.p.shuffle }
        LBtn { isl: s.isl; icon: "skip_previous"; size: 40; anchors.verticalCenter: parent.verticalCenter; onClicked: Media.prev() }
        LBtn { isl: s.isl; icon: Media.playing ? "pause" : "play_arrow"; size: 46; strong: true; onClicked: Media.toggle() }
        LBtn { isl: s.isl; icon: "skip_next"; size: 40; anchors.verticalCenter: parent.verticalCenter; onClicked: Media.next() }
        LBtn { isl: s.isl; icon: "lyrics"; size: 34; anchors.verticalCenter: parent.verticalCenter; onClicked: Panels.open("lyrics", -1, s.isl.screen) }
        LBtn { isl: s.isl; icon: "swap_horiz"; size: 34; visible: Media.players.length > 1; anchors.verticalCenter: parent.verticalCenter; onClicked: Media.cycle() }
    }
    Item {
        id: seek
        visible: !!s.p?.lengthSupported && s.p.length > 0
        x: th.px(20); y: th.px(150); width: parent.width - x * 2; height: th.px(32)
        property real drag: -1
        readonly property real f: drag >= 0 ? drag : Math.max(0, Math.min(1, (s.p?.position ?? 0) / Math.max(1, s.p?.length ?? 1)))
        Rectangle { id: rail; width: parent.width; height: sm.containsMouse || sm.pressed ? th.px(8) : th.px(5); y: th.px(6) - height / 2; radius: height / 2; color: Qt.alpha(s.ink, 0.2); Behavior on height { Fade {} } Rectangle { height: parent.height; radius: parent.radius; width: Math.max(height, parent.width * seek.f); color: s.isl?.tone ?? "white" } }
        Txt { y: th.px(14); text: Media.time(seek.f * (s.p?.length ?? 0)); mono: true; size: 10.5; color: s.soft }
        Txt { y: th.px(14); anchors.right: parent.right; text: Media.time(s.p?.length); mono: true; size: 10.5; color: s.soft }
        MouseArea { id: sm; width: parent.width; height: th.px(14); hoverEnabled: true; preventStealing: true; cursorShape: Qt.PointingHandCursor; function at(x: real): real { return Math.max(0, Math.min(1, x / width)); } onPressed: m => seek.drag = at(m.x); onPositionChanged: m => { if (pressed) seek.drag = at(m.x); } onReleased: { if (s.p?.canSeek) s.p.position = seek.drag * s.p.length; seek.drag = -1; } onCanceled: seek.drag = -1 }
    }
}

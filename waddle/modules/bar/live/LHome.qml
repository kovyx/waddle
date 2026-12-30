import QtQuick
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
// At rest: the time, and next to it a song, a timer or the date
Item {
    id: h
    property var isl
    readonly property color ink: isl?.ink ?? "white"
    readonly property bool music: Media.active && Media.playing
    readonly property bool timer: Timers.counting || Timers.pomo
    readonly property string words: !music ? "" : Config.o.island.lyrics && Lyrics.synced && Lyrics.index >= 0 ? Lyrics.line || "♪" : Media.title
    implicitWidth: row.implicitWidth + th.px(28); implicitHeight: th.px(Config.o.bar.height)
    Row {
        id: row
        anchors.centerIn: parent; height: parent.height; spacing: th.px(9)
        ClippingRectangle {
            visible: h.music; anchors.verticalCenter: parent.verticalCenter; width: Math.round(h.implicitHeight * 0.64); height: width; radius: th.corner("barArt", th.px(6), height); color: "#33ffffff"
            Image { anchors.fill: parent; source: h.music ? Media.art : ""; sourceSize: Qt.size(64, 64); fillMode: Image.PreserveAspectCrop; asynchronous: true }
        }
        Item {      // the song or the line being sung
            visible: h.music; height: parent.height; clip: true
            width: Math.min(tx.implicitWidth, th.px(300)); Behavior on width { enabled: Motion.moves; Fade { duration: Motion.normal } }
            Txt { id: tx; height: parent.height; width: Math.min(implicitWidth, th.px(300)); text: h.words; size: 12.5; font.weight: Font.DemiBold; color: h.ink
                onTextChanged: if (Motion.moves) up.restart()
                transform: Translate { id: tr }
                ParallelAnimation { id: up; Anim { target: tr; property: "y"; from: th.px(14); to: 0; duration: Motion.slow } Fade { target: tx; property: "opacity"; from: 0; to: 1; duration: Motion.normal } }
            }
        }
        Row {
            visible: h.timer; height: parent.height; spacing: th.px(5)
            Icon { height: parent.height; icon: Timers.counting ? "hourglass_top" : Timers.phase === "rest" ? "coffee" : "self_improvement"; size: 16; fill: true; color: h.isl?.tone2 ?? "white" }
            Roll { anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 1; text: Media.time(Timers.counting ? Timers.countLeft : Timers.left); size: Math.min(20, Config.o.bar.height * 0.5); color: h.isl?.tone2 ?? "white" }
        }
        Rectangle { visible: h.music || h.timer; anchors.verticalCenter: parent.verticalCenter; width: 3; height: 3; radius: 2; color: h.isl?.soft ?? "white" }
        Roll { text: Clock.time; size: Math.min(26, Config.o.bar.height * 0.56); color: h.ink; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 1 }
        Txt { visible: text !== ""; text: Clock.suffix; display: true; size: 13; color: h.ink; height: parent.height }
        Txt { visible: Config.o.clock.showDate && !h.music; text: Clock.date; size: 12; font.weight: Font.Medium; color: h.isl?.soft ?? "white"; height: parent.height }
        Row {       // five bars that jump
            visible: h.music && Config.o.island.bars; anchors.verticalCenter: parent.verticalCenter; height: Math.round(h.implicitHeight * 0.5); spacing: 2
            Repeater { model: 5; Rectangle { required property int index; anchors.verticalCenter: parent.verticalCenter; width: 3; radius: 1.5; color: Qt.tint(h.isl?.tone ?? "white", Qt.alpha(h.isl?.tone2 ?? "white", index / 5)); height: Math.max(3, parent.height * Math.min(1, (Viz.bars[[9, 3, 0, 5, 14][index]] ?? 0) * 1.25)); Behavior on height { SmoothedAnimation { velocity: 160 } } } }
        }
    }
}

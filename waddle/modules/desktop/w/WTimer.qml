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
    Column {
        spacing: th.px(10)
        Item {
            width: th.px(170); height: width
            Ring { anchors.fill: parent; thickness: 10; value: Timers.pomo ? Timers.left / Timers.total : 1; tone: Timers.phase === "rest" ? th.good : th.accent }
            Column { anchors.centerIn: parent; Txt { anchors.horizontalCenter: parent.horizontalCenter; text: Timers.clock(Timers.left); display: true; size: 46; height: th.px(46) } Txt { anchors.horizontalCenter: parent.horizontalCenter; text: Timers.phase === "rest" ? "Break" : Timers.pomo ? "Round " + Timers.round : "Focus"; size: 12; color: th.sub } }
        }
        Row { anchors.horizontalCenter: parent.horizontalCenter; spacing: th.px(6); IconBtn { size: 38; active: true; icon: Timers.pomo && !Timers.paused ? "pause" : "play_arrow"; fill: true; enabledTap: !w.preview; onClicked: Timers.pause() } IconBtn { size: 38; icon: "skip_next"; fill: true; enabledTap: Timers.pomo; onClicked: Timers.skip() } IconBtn { size: 38; icon: "stop"; fill: true; enabledTap: Timers.pomo; onClicked: Timers.stop() } }
    }
}

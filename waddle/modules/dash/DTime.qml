import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
Scroll {
    id: t
    spacing: th.px(12)
    readonly property real w2: (width - th.px(12)) / 2
    Component.onCompleted: Timers.swWatched = true
    Component.onDestruction: Timers.swWatched = false
    Row {
        spacing: th.px(12)
        DCard {
            width: t.w2; height: th.px(268); title: "Pomodoro"
            Item { id: big; width: th.px(190); height: width; Ring { anchors.fill: parent; thickness: 12; value: Timers.pomo ? Timers.left / Timers.total : 1; tone: Timers.phase === "rest" ? th.good : th.accent } Column { anchors.centerIn: parent; Roll { anchors.horizontalCenter: parent.horizontalCenter; text: Timers.clock(Timers.left); size: 50 } Txt { anchors.horizontalCenter: parent.horizontalCenter; text: Timers.phase === "rest" ? "Break" : Timers.pomo ? "Round " + Timers.round + " of " + Timers.o.rounds : "Ready"; size: 12; color: th.sub } } }
            Column { x: big.width + th.px(18); width: parent.width - x; spacing: th.px(10); anchors.verticalCenter: big.verticalCenter
                Row { spacing: th.px(6); IconBtn { size: 46; iconSize: 26; active: true; fill: true; icon: Timers.pomo && !Timers.paused ? "pause" : "play_arrow"; onClicked: Timers.pause() } IconBtn { size: 46; fill: true; icon: "skip_next"; enabledTap: Timers.pomo; onClicked: Timers.skip() } IconBtn { size: 46; fill: true; icon: "stop"; enabledTap: Timers.pomo; onClicked: Timers.stop() } }
                Repeater { model: [["Work", "timers.work"], ["Break", "timers.rest"], ["Long break", "timers.longRest"]]; Item { required property var modelData; width: parent.width; height: th.px(28); Txt { height: parent.height; text: modelData[0]; size: 12.5 } Row { anchors.right: parent.right; IconBtn { size: 26; iconSize: 16; flat: true; icon: "remove"; onClicked: Config.set(modelData[1], Math.max(1, Config.get(modelData[1]) - 1)) } Txt { width: th.px(30); height: th.px(26); horizontalAlignment: Text.AlignHCenter; text: Config.get(modelData[1]); size: 13; font.weight: Font.Bold } IconBtn { size: 26; iconSize: 16; flat: true; icon: "add"; onClicked: Config.set(modelData[1], Math.min(180, Config.get(modelData[1]) + 1)) } } } }
                Txt { text: Timers.pomos + " rounds finished so far"; size: 11.5; color: th.sub } }
        }
        DCard {
            width: t.w2; height: th.px(268); order: 1; title: "Timer"
            Column { width: parent.width; spacing: th.px(10)
                Txt { text: Timers.counting ? Timers.clock(Timers.countLeft) : "0:00"; display: true; size: 74; height: th.px(70); color: Timers.counting ? th.accent : th.faint }
                Rectangle { width: parent.width; height: th.px(6); radius: 3; color: th.card; Rectangle { height: parent.height; radius: 3; color: th.accent; width: Timers.counting ? parent.width * Timers.countLeft / Timers.countTotal : 0 } }
                Flow { width: parent.width; spacing: th.px(6); Repeater { model: [1, 3, 5, 10, 15, 30]; Btn { required property int modelData; height: th.px(32); text: modelData + " min"; onClicked: Timers.count(modelData * 60) } } }
                Row { width: parent.width; spacing: th.px(6); Field { width: parent.width - st.width - parent.spacing; icon: "timer"; placeholder: "8m pizza, 1h 20m, 0:45"; onAccepted: x => { const p = Timers.parse(x); if (p.s) { Timers.count(p.s, p.name); text = ""; } } } Btn { id: st; text: "Stop"; danger: true; visible: Timers.counting; onClicked: Timers.stopCount() } } }
        }
    }
    Row {
        spacing: th.px(12)
        DCard {
            width: t.w2; order: 2; title: "Alarms"; height: Math.max(al.implicitHeight, wo.implicitHeight, th.px(130)) + th.px(54)
            Column { id: al; width: parent.width; spacing: th.px(6)
                Field { width: parent.width; icon: "alarm_add"; placeholder: "7:30 wake up"; onAccepted: x => { const m = x.match(/^\s*([01]?\d|2[0-3])[:.]?([0-5]\d)\b\s*(.*)$/); if (m) { Timers.addAlarm(m[1].padStart(2, "0") + ":" + m[2], m[3]); text = ""; } } }
                Repeater { model: Timers.alarms; Item { id: a; required property var modelData; width: parent.width; height: th.px(54); Txt { text: a.modelData.at; display: true; size: 34; height: parent.height; opacity: a.modelData.on ? 1 : 0.45 } Column { x: th.px(84); anchors.verticalCenter: parent.verticalCenter; spacing: th.px(3); Txt { text: a.modelData.name || (a.modelData.days.length ? "Repeats" : "Once"); size: 12.5; font.weight: Font.DemiBold } Row { spacing: th.px(3); Repeater { model: [1, 2, 3, 4, 5, 6, 0]; Tap { id: dd; required property int modelData; active: a.modelData.days.includes(modelData); width: th.px(21); height: width; radius: th.corner("day", width / 2, width); onClicked: Timers.editAlarm(a.modelData.id, { days: active ? a.modelData.days.filter(z => z !== modelData) : [...a.modelData.days, modelData] }); Txt { anchors.centerIn: parent; text: "SMTWTFS"[dd.modelData]; size: 10; color: dd.active ? th.accentInk : th.sub } } } } } Row { anchors { right: parent.right; verticalCenter: parent.verticalCenter } spacing: th.px(4); Toggle { checked: a.modelData.on; onToggled: on => Timers.editAlarm(a.modelData.id, { on }) } IconBtn { size: 28; iconSize: 16; flat: true; icon: "close"; onClicked: Timers.dropAlarm(a.modelData.id) } } } } }
        }
        DCard { width: t.w2; order: 3; title: "World clock"; height: Math.max(al.implicitHeight, wo.implicitHeight, th.px(130)) + th.px(54); side: IconBtn { size: 28; iconSize: 17; icon: "edit"; onClicked: Panels.settings("extras") } World { id: wo; width: parent.width } }
    }
    Row {
        spacing: th.px(12)
        DCard { width: t.w2; height: th.px(196); order: 4; title: "Stopwatch"
            Row { Txt { text: Timers.clock(Math.floor(Timers.sw)); display: true; size: 60; height: th.px(60) } Txt { text: "." + String(Math.floor(Timers.sw * 100) % 100).padStart(2, "0"); display: true; size: 34; height: th.px(72); color: th.sub } }
            Row { y: th.px(74); spacing: th.px(6); Btn { icon: Timers.swOn ? "pause" : "play_arrow"; text: Timers.swOn ? "Pause" : "Start"; primary: true; onClicked: Timers.swToggle() } Btn { icon: "flag"; text: "Lap"; enabledTap: Timers.swOn; onClicked: Timers.lap() } Btn { icon: "replay"; text: "Reset"; onClicked: Timers.swReset() } }
            ListView { anchors.right: parent.right; width: th.px(110); height: parent.height; clip: true; model: Timers.laps; delegate: Txt { required property real modelData; required property int index; width: ListView.view.width; horizontalAlignment: Text.AlignRight; height: th.px(22); mono: true; size: 12; text: "#" + (Timers.laps.length - index) + "  " + Timers.clock(Math.floor(modelData)) + "." + String(Math.floor(modelData * 10) % 10) } }
        }
        DCard { width: t.w2; height: th.px(196); order: 5; title: "Noise to work to"
            Flow { width: parent.width; spacing: th.px(6); Repeater { model: [["rain", "rainy", "Rain"], ["ocean", "waves", "Ocean"], ["brown", "graphic_eq", "Brown"], ["pink", "graphic_eq", "Pink"], ["white", "blur_on", "White"]]; Btn { required property var modelData; icon: modelData[1]; text: modelData[2]; primary: Timers.noise === modelData[0]; onClicked: Timers.noise = Timers.noise === modelData[0] ? "" : modelData[0] } } }
            Slide { y: th.px(100); width: parent.width; icon: "volume_up"; value: Timers.noiseVolume; onReleased: v => Timers.noiseVolume = v }
        }
    }
}

import QtQuick
import qs.config
import qs.services
import qs.widgets
// Opened while it is quiet: your day in one glance
Item {
    id: s
    property var isl
    readonly property color ink: isl?.ink ?? "white"
    readonly property color soft: isl?.soft ?? "white"
    readonly property bool timer: Timers.counting || Timers.pomo
    implicitWidth: th.px(470); implicitHeight: th.px(176)
    Column {
        x: th.px(24); y: th.px(12); spacing: -th.px(6)
        Roll { text: Clock.time; size: 78; color: s.ink }
        Txt { text: Qt.formatDate(Clock.now, "dddd"); size: 15; font.weight: Font.Bold; color: s.isl?.tone ?? "white" }
        Txt { topPadding: th.px(8); text: Qt.formatDate(Clock.now, "d MMMM yyyy"); size: 12.5; color: s.soft }
    }
    component Line: Row {
        property string i: ""
        property string t: ""
        property string d: ""
        spacing: th.px(10); height: th.px(30)
        Icon { icon: parent.i; size: 19; fill: true; color: s.isl?.tone ?? "white"; height: parent.height; width: th.px(22) }
        Txt { text: parent.t; size: 13; font.weight: Font.DemiBold; color: s.ink; height: parent.height; width: Math.min(implicitWidth, th.px(150)) }
        Txt { text: parent.d; size: 12; color: s.soft; height: parent.height; width: Math.min(implicitWidth, th.px(90)) }
    }
    Column {
        x: th.px(222); y: th.px(12)
        Line { visible: Weather.ready; i: Weather.icon; t: Weather.temp + " " + Weather.text; d: Weather.place ?? "" }
        Line { i: "event"; readonly property var e: Notes.upcoming[0] ?? null; t: e ? e.text : "Nothing planned"; d: e ? e.days === 0 ? "today" : e.days === 1 ? "tomorrow" : "in " + e.days + " days" : "" }
        Line { i: "task_alt"; readonly property var k: Notes.tasks.find(x => !x.done) ?? null; t: k ? k.text : "All done"; d: Notes.open > 1 ? "+" + (Notes.open - 1) + " more" : "" }
        Line { visible: !Weather.ready || !s.timer; i: Power.hasBattery ? Power.icon : "schedule"; t: Power.hasBattery ? Math.round(Power.level * 100) + "%" : "Up"; d: Power.hasBattery ? Power.time || Power.state : "" }
        Line { visible: s.timer; i: "hourglass_top"; t: Media.time(Timers.counting ? Timers.countLeft : Timers.left); d: Timers.counting ? Timers.countName : Timers.phase === "rest" ? "break" : "focus" }
    }
    Row {
        anchors { right: parent.right; rightMargin: th.px(16); bottom: parent.bottom; bottomMargin: th.px(10) } spacing: th.px(2)
        LBtn { isl: s.isl; visible: Media.active; icon: "play_arrow"; size: 32; onClicked: Media.toggle() }
        LBtn { isl: s.isl; icon: "dashboard"; size: 32; onClicked: Panels.open("dash", -1, s.isl.screen) }
        LBtn { isl: s.isl; icon: "calendar_month"; size: 32; onClicked: Panels.open("calendar", -1, s.isl.screen) }
        LBtn { isl: s.isl; icon: Timers.pomo ? Timers.paused ? "play_arrow" : "pause" : "self_improvement"; size: 32; onClicked: Timers.pause() }
        LBtn { isl: s.isl; icon: "wallpaper"; size: 32; onClicked: Panels.open("wallpaper", -1, s.isl.screen) }
        LBtn { isl: s.isl; icon: "lock"; size: 32; onClicked: Lock.lock() }
    }
}

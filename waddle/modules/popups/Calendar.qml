import QtQuick
import qs.config
import qs.services
import qs.widgets
Panel {
    id: win
    name: "calendar"
    align: "center"; grabKeys: true
    boxWidth: th.px(352); boxHeight: all.implicitHeight + th.px(30); maxHeight: th.px(660)
    readonly property date today: Clock.now
    property int back: 0        // months away from now
    property real see: 1
    property real off: 0
    signal ask()
    property date picked: Clock.now
    readonly property var planned: Notes.eventsOn(picked)
    readonly property date first: new Date(today.getFullYear(), today.getMonth() + back, 1)
    readonly property int fd: Config.o.clock.firstDay
    readonly property int lead: (first.getDay() - fd + 7) % 7
    readonly property bool weeks: Config.o.clock.weekNumbers
    readonly property real cell: (all.width - th.px(4)) / (weeks ? 8 : 7)
    function week(d: date): int { const t = new Date(d.getFullYear(), d.getMonth(), d.getDate()); t.setDate(t.getDate() + 4 - (t.getDay() || 7)); return Math.ceil(((t - new Date(t.getFullYear(), 0, 1)) / 864e5 + 1) / 7); }
    function go(d: int): void { if (Motion.moves) { slide.dir = d; slide.restart(); } else back += d; }
    SequentialAnimation {
        id: slide; property int dir: 1
        ParallelAnimation { Fade { target: win; property: "see"; to: 0 } Fade { target: win; property: "off"; to: -slide.dir * 40 } }
        ScriptAction { script: { win.back += slide.dir; win.off = slide.dir * 40; } }
        ParallelAnimation { Fade { target: win; property: "see"; to: 1 } Anim { target: win; property: "off"; to: 0 } }
    }
    WheelHandler { onWheel: e => { if (!slide.running) win.go(e.angleDelta.y > 0 ? -1 : 1); } }
    Component { id: clock; Block { part: "calendar/clock"; order: 0
        Item {
            x: th.px(4); width: parent.width - x * 2; height: th.px(80)
            Roll { text: Clock.time; size: 66; y: -th.px(4) }
            Column { anchors { right: parent.right; verticalCenter: parent.verticalCenter } Txt { anchors.right: parent.right; text: Qt.formatDate(win.today, "dddd"); size: 14; font.weight: Font.Bold; color: th.accent } Txt { anchors.right: parent.right; text: Qt.formatDate(win.today, "d MMMM"); size: 13; color: th.sub } }
        }
    } }
    Component { id: month; Block { part: "calendar/month"; order: 1
        Item {
            id: nav
            x: th.px(2); width: parent.width - x * 2; height: th.px(34)
            Txt { text: Qt.formatDate(win.first, win.first.getFullYear() === win.today.getFullYear() ? "MMMM" : "MMMM yyyy"); size: 15; font.weight: Font.Bold; height: parent.height; TapHandler { onTapped: win.back = 0 } }
            Row { anchors.right: parent.right; spacing: th.px(4); IconBtn { size: 32; visible: win.back !== 0; icon: "today"; iconSize: 18; onClicked: win.back = 0 } IconBtn { size: 32; icon: "chevron_left"; onClicked: win.go(-1) } IconBtn { size: 32; icon: "chevron_right"; onClicked: win.go(1) } }
        }
        Column {
            id: grid
            y: th.px(38); height: th.px(24) + rows * th.px(38)
            readonly property int rows: Math.ceil((win.lead + new Date(win.first.getFullYear(), win.first.getMonth() + 1, 0).getDate()) / 7)
            opacity: win.see; transform: Translate { x: win.off }
            Row {
                Item { visible: win.weeks; width: win.cell; height: th.px(24) }
                Repeater { model: 7; Txt { required property int index; width: win.cell; height: th.px(24); horizontalAlignment: Text.AlignHCenter; text: Qt.locale().dayName((index + win.fd) % 7, Locale.ShortFormat).slice(0, 2); size: 11.5; font.weight: Font.DemiBold; color: th.faint } }
            }
            Repeater {
                model: grid.rows
                Row {
                    id: wk
                    required property int index
                    readonly property date start: new Date(win.first.getFullYear(), win.first.getMonth(), 1 - win.lead + index * 7)
                    Txt { visible: win.weeks; width: win.cell; height: th.px(38); horizontalAlignment: Text.AlignHCenter; text: win.week(new Date(wk.start.getFullYear(), wk.start.getMonth(), wk.start.getDate() + 3)); size: 11; mono: true; color: th.faint }
                    Repeater {
                        model: 7
                        Item {
                            id: day
                            required property int index
                            readonly property date d: new Date(wk.start.getFullYear(), wk.start.getMonth(), wk.start.getDate() + index)
                            readonly property bool isToday: d.toDateString() === win.today.toDateString()
                            readonly property bool inMonth: d.getMonth() === win.first.getMonth()
                            width: win.cell; height: th.px(38)
                            Rectangle { anchors.centerIn: parent; width: th.px(34); height: width; radius: th.corner("day", th.radiusS, width); color: day.isToday ? th.accent : dh.hovered ? th.cardHover : "transparent"; Behavior on color { CFade {} } }
                            Txt { anchors.centerIn: parent; text: day.d.getDate(); size: 13; font.weight: day.isToday ? Font.Bold : Font.Medium; color: day.isToday ? th.accentInk : !day.inMonth ? th.faint : [0, 6].includes(day.d.getDay()) ? th.accent2 : th.text; opacity: day.inMonth || day.isToday ? 1 : 0.6 }
                            Rectangle { visible: !day.isToday && day.d.toDateString() === win.picked.toDateString(); anchors.centerIn: parent; width: th.px(34); height: width; radius: th.corner("day", th.radiusS, width); color: "transparent"; border.width: 2; border.color: th.accent }
                            Row { anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: th.px(5) } spacing: 2; Repeater { model: Math.min(3, Notes.eventsOn(day.d).length); Rectangle { width: th.px(4); height: width; radius: width / 2; color: day.isToday ? th.accentInk : th.accent2 } } }
                            HoverHandler { id: dh; cursorShape: Qt.PointingHandCursor }
                            TapHandler { onTapped: { win.picked = day.d; win.ask(); } }
                        }
                    }
                }
            }
        }
    } }
    Component { id: plans; Block { part: "calendar/plans"; order: 2
        Column {
            id: pl
            width: parent.width; spacing: th.px(5)
            Txt { text: win.picked.toDateString() === win.today.toDateString() ? "Today" : Qt.formatDate(win.picked, "dddd d MMMM"); size: 13; font.weight: Font.Bold; color: th.accent; height: th.px(22) }
            Repeater { model: win.planned; Rectangle { id: ev; required property var modelData; width: pl.width; height: th.px(34); radius: th.corner("row", th.radiusS, height); color: th.card; Rectangle { x: th.px(8); width: th.px(3); height: parent.height * 0.5; radius: 2; color: th.accent2; anchors.verticalCenter: parent.verticalCenter } Txt { x: th.px(20); width: parent.width - x - th.px(36); height: parent.height; text: ev.modelData.text; size: 13 } Icon { visible: ev.modelData.yearly; anchors { right: parent.right; rightMargin: th.px(36) } height: parent.height; icon: "cake"; size: 16; color: th.sub } IconBtn { anchors { right: parent.right; verticalCenter: parent.verticalCenter } size: 32; iconSize: 16; flat: true; icon: "close"; onClicked: Notes.dropEvent(ev.modelData.id) } } }
            Field { id: nf; Connections { target: win; function onAsk() { nf.input.forceActiveFocus(); } } width: parent.width; height: th.px(36); icon: "add"; placeholder: "Dentist 14:30, Sam’s birthday"; onAccepted: x => { if (x.trim()) { Notes.addEvent(win.picked, x); text = ""; } } }
        }
    } }
    Blocks { id: all; x: th.px(15); y: th.px(15); width: parent.width - x * 2; spacing: th.px(8); path: "parts.calendar"; base: "calendar"; kit: ({ clock, month, plans }) }
}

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
    readonly property date n: Clock.now
    readonly property int lead: (new Date(n.getFullYear(), n.getMonth(), 1).getDay() - Config.o.clock.firstDay + 7) % 7
    readonly property int days: new Date(n.getFullYear(), n.getMonth() + 1, 0).getDate()
    Loader { sourceComponent: w.style === 1 ? today : month }
    Component { id: today; Column { Txt { text: Qt.formatDate(w.n, "dddd"); size: 14; font.weight: Font.Bold; color: th.accent } Txt { text: w.n.getDate(); display: true; size: 104; height: th.px(104) } Txt { text: Qt.formatDate(w.n, "MMMM yyyy"); size: 13; color: th.sub } } }
    Component {
        id: month
        Column {
            spacing: th.px(6)
            Txt { text: Qt.formatDate(w.n, "MMMM"); display: true; size: 26; height: th.px(30) }
            Grid {
                columns: 7
                Repeater { model: 7; Txt { required property int index; width: th.px(32); height: th.px(22); horizontalAlignment: Text.AlignHCenter; text: Qt.locale().dayName((index + Config.o.clock.firstDay) % 7, Locale.NarrowFormat); size: 11; color: th.faint } }
                Repeater { model: w.lead + w.days; Item { id: dy; required property int index; readonly property int d: index - w.lead + 1; readonly property bool now: d === w.n.getDate(); width: th.px(32); height: th.px(28); Rectangle { anchors.centerIn: parent; visible: dy.now; width: th.px(28); height: width; radius: th.corner("day", width / 2, width); color: th.accent } Txt { anchors.centerIn: parent; text: dy.d > 0 ? dy.d : ""; size: 12; font.weight: dy.now ? Font.Bold : Font.Normal; color: dy.now ? th.accentInk : th.text } Rectangle { visible: dy.d > 0 && Notes.eventsOn(new Date(w.n.getFullYear(), w.n.getMonth(), dy.d)).length > 0; width: th.px(4); height: width; radius: width / 2; color: th.accent2; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom } } } }
            }
        }
    }
    TapHandler { enabled: !w.preview; onTapped: Panels.open("calendar") }
}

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
    readonly property var next: Notes.upcoming[0] ?? null
    function when(e: var): string { return e.days === 0 ? "Today" : e.days === 1 ? "Tomorrow" : Qt.formatDate(e.date, "ddd d MMM"); }
    Loader { sourceComponent: w.style === 1 ? list : count }
    Component { id: count; Column { Txt { text: w.next ? w.next.days === 0 ? "Today" : w.next.days : "–"; display: true; size: w.next?.days === 0 ? 52 : 84; height: th.px(82); color: th.accent } Txt { text: w.next ? w.next.days === 0 ? "" : w.next.days === 1 ? "day until" : "days until" : "Nothing planned"; size: 12.5; color: th.sub } Txt { text: w.next?.text ?? "Add a date in the calendar"; size: 16; font.weight: Font.Bold; width: Math.min(implicitWidth, th.px(260)) } } }
    Component { id: list; Column { width: th.px(250); spacing: th.px(8); Txt { text: "Coming up"; display: true; size: 26; height: th.px(30) } Repeater { model: Notes.upcoming.slice(0, 6); Row { required property var modelData; spacing: th.px(10); Rectangle { width: th.px(3); height: th.px(32); radius: 2; color: modelData.days < 2 ? th.accent : th.accent2 } Column { Txt { text: modelData.text; width: th.px(230); size: 13; font.weight: Font.DemiBold } Txt { text: w.when(modelData) + (modelData.time ? ", " + modelData.time : ""); size: 11.5; color: th.sub } } } } Txt { visible: !Notes.upcoming.length; text: "Nothing planned"; size: 13; color: th.sub } } }
    TapHandler { enabled: !w.preview; onTapped: Panels.open("calendar") }
}

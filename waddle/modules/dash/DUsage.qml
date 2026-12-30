import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
Scroll {
    id: u
    spacing: th.px(12)
    property int day: 6
    readonly property var picked: Usage.week[day]
    readonly property var map: Usage.days[Qt.formatDate(picked.date, "yyyy-MM-dd")] ?? ({})
    readonly property var apps: Usage.sorted(map)
    readonly property real peak: Math.max(3600, ...Usage.week.map(d => d.s))
    Txt { text: Usage.nice(picked.s); display: true; size: 52; height: th.px(52) }
    Txt { text: day === 6 ? "in front of the screen today" : "on " + Qt.formatDate(picked.date, "dddd d MMMM"); size: 13; color: th.sub }
    DCard {
        width: parent.width; height: th.px(220); title: "Last 7 days, " + Usage.nice(Usage.week.reduce((a, d) => a + d.s, 0) / 7) + " a day"
        Row { width: parent.width; height: parent.height; Repeater { model: 7; Item { id: b; required property int index; readonly property var d: Usage.week[index]; width: parent.width / 7; height: parent.height; Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: th.px(46); height: Math.max(4, (b.height - th.px(24)) * b.d.s / u.peak); y: b.height - th.px(24) - height; radius: th.corner("marks", th.px(9), width); color: b.index === u.day ? th.accent : bh.hovered ? th.cardPress : th.cardHover; Behavior on color { CFade {} } } Txt { anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter } text: Qt.formatDate(b.d.date, "ddd"); size: 12; color: b.index === u.day ? th.accent : th.sub } HoverHandler { id: bh; cursorShape: Qt.PointingHandCursor } TapHandler { onTapped: u.day = b.index } } } }
    }
    DCard {
        width: parent.width; order: 1; title: "Apps"
        side: Btn { height: th.px(28); text: "Forget everything"; visible: u.apps.length > 0; onClicked: Usage.wipe() }
        Column { width: parent.width; spacing: th.px(8)
            Repeater { model: u.apps.slice(0, 12); Item { id: r; required property var modelData; width: parent.width; height: th.px(38); AppIcon { id: ai; size: 30; anchors.verticalCenter: parent.verticalCenter; icon: Apps.iconFor(r.modelData.id); name: r.modelData.id } Txt { x: th.px(44); height: th.px(22); text: Apps.find(r.modelData.id)?.name ?? r.modelData.id; size: 13; font.weight: Font.DemiBold } Txt { anchors.right: parent.right; height: th.px(22); text: Usage.nice(r.modelData.s); size: 12.5; color: th.sub } Rectangle { x: th.px(44); y: th.px(26); width: parent.width - x; height: th.px(6); radius: 3; color: th.card; Rectangle { width: parent.width * r.modelData.s / Math.max(1, u.apps[0].s); height: parent.height; radius: 3; color: th.accent } } } }
            Txt { visible: !u.apps.length; text: Usage.on ? "Nothing yet. It counts the window you are using." : "Turned off in Settings > Extras"; size: 13; color: th.sub } }
    }
}

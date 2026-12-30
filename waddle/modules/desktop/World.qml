import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.services
import qs.widgets
// Clocks of other cities. The offsets come from `date`, so summer time is right.
Item {
    id: wd
    property bool dials: false
    property var off: ({})
    readonly property var zones: Config.list(Config.o.extras.cities)
    implicitHeight: dials ? g.implicitHeight : c.implicitHeight
    height: implicitHeight
    Process { id: ask; command: ["sh", "-c", 'for z in "$@"; do echo "$z $(TZ=$z date +%z)"; done', "sh", ...wd.zones]; stdout: StdioCollector { onStreamFinished: { const o = {}; for (const l of text.trim().split("\n")) { const [z, v] = l.split(" "); if (v) o[z] = (v[0] === "-" ? -1 : 1) * (+v.slice(1, 3) * 60 + +v.slice(3)); } wd.off = o; } } }
    readonly property string key: zones.join() + Clock.now.getHours()
    onKeyChanged: ask.running = true
    Component.onCompleted: ask.running = true
    function at(z: string): date { return new Date(Clock.now.getTime() + ((off[z] ?? 0) + Clock.now.getTimezoneOffset()) * 60000); }
    function city(z: string): string { return z.split("/").pop().replace(/_/g, " "); }
    function diff(z: string): string { const h = ((off[z] ?? 0) + Clock.now.getTimezoneOffset()) / 60; return h === 0 ? "Same time" : Math.abs(h) + " h " + (h > 0 ? "ahead" : "behind"); }
    Column { id: c; visible: !wd.dials; width: parent.width; spacing: th.px(8); Repeater { model: wd.dials ? [] : wd.zones; Item { id: r; required property string modelData; width: c.width; height: th.px(38); readonly property date t: wd.at(modelData); Column { Txt { text: wd.city(r.modelData); size: 14; font.weight: Font.DemiBold } Txt { text: wd.diff(r.modelData); size: 11.5; color: th.sub } } Txt { anchors.right: parent.right; height: parent.height; text: Qt.formatTime(r.t, Config.o.clock.use24h ? "HH:mm" : "h:mm AP"); display: true; size: 30 } } } }
    Flow { id: g; visible: wd.dials; width: parent.width; spacing: th.px(12); Repeater { model: wd.dials ? wd.zones : []; Column { id: q; required property string modelData; readonly property date t: wd.at(modelData); readonly property bool day: t.getHours() > 6 && t.getHours() < 19; spacing: th.px(6); Rectangle { width: th.px(96); height: width; radius: width / 2; color: q.day ? th.text : th.raised; component H: Rectangle { property real l; property real a; width: th.px(3.4); height: th.px(l); radius: width / 2; color: q.day ? th.bg : th.text; x: parent.width / 2 - width / 2; y: parent.height / 2 - height; transformOrigin: Item.Bottom; rotation: a } H { l: 24; a: q.t.getHours() % 12 * 30 + q.t.getMinutes() / 2 } H { l: 36; a: q.t.getMinutes() * 6 } Rectangle { anchors.centerIn: parent; width: th.px(8); height: width; radius: width / 2; color: th.accent } } Txt { width: th.px(96); horizontalAlignment: Text.AlignHCenter; text: wd.city(q.modelData); size: 12; font.weight: Font.DemiBold } } } }
}

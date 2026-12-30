import QtQuick
import qs.config
import "../config/colors.js" as C
// One choice out of a few. options: [{ v, t, icon? }]
Rectangle {
    id: seg
    readonly property string kind: "segments"
    readonly property var look: th.kind("segments")
    property var options: []
    property var value
    readonly property int index: options.findIndex(o => o.v === value)
    signal picked(var v)
    implicitWidth: row.implicitWidth + th.px(6)
    implicitHeight: th.px(34)
    radius: th.corner("segments", th.radiusM, height)
    color: look.off ?? th.card
    border.width: th.px(look.edge ?? 0); border.color: look.line ?? th.accent
    Rectangle {
        readonly property Item it: seg.index >= 0 && rep.count > seg.index ? rep.itemAt(seg.index) : null
        visible: it !== null
        x: it ? it.x + row.x : 0; y: th.px(3)
        width: it ? it.width : 0; height: parent.height - th.px(6)
        radius: Math.max(0, seg.radius - th.px(3))
        color: seg.look.on ?? th.accent
        Behavior on x { enabled: Motion.moves; Anim {} }
        Behavior on width { enabled: Motion.moves; Anim {} }
    }
    Row {
        id: row
        x: th.px(3); height: parent.height
        Repeater {
            id: rep
            model: seg.options
            Item {
                id: opt
                required property var modelData
                required property int index
                width: r.implicitWidth + th.px(20); height: row.height
                Row {
                    id: r
                    anchors.centerIn: parent; spacing: th.px(5)
                    Icon { visible: !!opt.modelData.icon; icon: opt.modelData.icon ?? ""; size: 17; color: lbl.color; anchors.verticalCenter: parent.verticalCenter }
                    Txt { id: lbl; visible: text !== ""; text: opt.modelData.t ?? ""; size: 12.5; font.weight: Font.Medium; color: seg.index === opt.index ? (seg.look.on ? C.ink(Qt.color(seg.look.on)) : th.accentInk) : seg.look.off ? C.ink(Qt.color(seg.look.off)) : th.text; Behavior on color { CFade {} } anchors.verticalCenter: parent.verticalCenter }
                }
                MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: seg.picked(opt.modelData.v) }
            }
        }
    }
}

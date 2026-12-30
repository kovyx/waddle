import QtQuick
import qs.config
import qs.widgets
// A few choices as chips that wrap. `none` is the chip that takes the choice back.
CRow {
    id: r
    property var options: []
    property var none: null
    property int columns: 4
    tall: true
    height: visible ? th.px(32) + fl.height : 0
    Flow {
        id: fl
        width: r.width; spacing: th.px(5)
        Repeater {
            model: r.options
            Tap {
                id: c
                required property var modelData
                kind: ""
                width: (fl.width - (r.columns - 1) * fl.spacing) / r.columns - 0.1; height: th.px(modelData.i ? 48 : 30); radius: th.radiusS
                active: r.none === modelData.v ? !r.mine : r.value === modelData.v
                onClicked: { if (r.none === modelData.v) r.undo(); else r.put(modelData.v); }
                Icon { visible: !!c.modelData.i; icon: c.modelData.i ?? ""; size: 19; fill: c.active; color: c.ink; anchors.horizontalCenter: parent.horizontalCenter; y: th.px(6) }
                Txt { width: parent.width - 4; x: 2; horizontalAlignment: Text.AlignHCenter; y: c.modelData.i ? th.px(27) : (parent.height - height) / 2; text: c.modelData.t; size: 11; font.weight: Font.DemiBold; color: c.ink }
            }
        }
    }
}

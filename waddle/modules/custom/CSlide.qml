import QtQuick
import qs.config
import qs.widgets
CRow {
    id: r
    property real from: 0
    property real to: 1
    property real step: 0.01
    property real shows: 1
    property string unit: ""
    Row {
        spacing: th.px(6)
        Slide { id: s; wheel: false; width: r.width - r.head - th.px(76); height: th.px(26); from: r.from; to: r.to; step: r.step; value: Number(r.value ?? r.from); onMoved: v => r.put(Number(v.toFixed(3))) }
        Txt { width: th.px(44); height: th.px(26); horizontalAlignment: Text.AlignRight; mono: true; size: 11.5; color: th.sub; text: Math.round(s.shownValue * r.shows * 10) / 10 + r.unit }
    }
}

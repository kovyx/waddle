import QtQuick
import qs.config
import qs.widgets
Opt {
    id: o
    property real from: 0
    property real to: 1
    property real step: 1
    property string unit: ""
    property real shows: 1              // 100 shows 0.62 as 62
    property string zero: ""            // text for 0, like "never"
    Row {
        spacing: th.px(10)
        Txt { width: th.px(66); height: th.px(26); horizontalAlignment: Text.AlignRight; size: 12.5; mono: true; color: th.sub; text: o.zero && s.shownValue === 0 ? o.zero : (Math.round(s.shownValue * o.shows * 100) / 100) + o.unit }
        Slide { id: s; wheel: false; width: th.px(190); height: th.px(26); from: o.from; to: o.to; step: o.step; value: o.value ?? 0; onMoved: v => o.put(Number(v.toFixed(4))) }
    }
}

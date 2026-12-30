import QtQuick
import qs.config
import qs.widgets
// Radius of one kind of element: auto, square, round, or anything between
Opt {
    id: o
    property string key: ""
    property bool big: false
    readonly property int most: big ? 60 : 40
    readonly property int v: value ?? -1
    path: "corners." + key
    words: "corner radius round square"
    Row {
        spacing: th.px(8)
        Rectangle { width: th.px(28); height: width; anchors.verticalCenter: parent.verticalCenter; color: th.accentDim; border.width: 2; border.color: th.accent; radius: Math.min(width / 2, th.px(sl.shownValue) * (o.big ? 0.5 : 1)); opacity: o.v < 0 ? 0.45 : 1 }
        IconBtn { size: 32; iconSize: 17; icon: "square"; label: "Square"; active: o.v === 0; onClicked: o.put(0) }
        IconBtn { size: 32; iconSize: 17; icon: "circle"; label: "Round"; active: o.v >= o.most; onClicked: o.put(o.big ? o.most : 999) }
        Txt { width: th.px(48); height: th.px(32); horizontalAlignment: Text.AlignRight; mono: true; size: 12; color: th.sub; text: sl.dragging ? sl.shownValue + " px" : o.v < 0 ? "auto" : !o.big && o.v >= o.most ? "round" : o.v + " px" }
        Slide { id: sl; wheel: false; dim: o.v < 0; width: th.px(150); height: th.px(32); from: 0; to: o.most; step: 1; value: o.v < 0 ? Theme.a.radius : Math.min(o.v, o.most); onMoved: x => o.put(!o.big && x >= o.most ? 999 : Math.round(x)) }
    }
}

import QtQuick
import qs.config
import qs.widgets
// Titled box of editor lines
Column {
    id: p
    property string title: ""
    default property alias inner: box.data
    width: parent?.width ?? 0
    Txt { text: p.title; size: 12; font.weight: Font.Bold; color: th.sub; height: th.px(26); leftPadding: th.px(4); visible: text !== "" }
    Rectangle { width: parent.width; height: box.implicitHeight + th.px(14); radius: th.radiusS; color: th.card; Column { id: box; x: th.px(10); y: th.px(7); width: parent.width - x * 2; spacing: th.px(2) } }
}

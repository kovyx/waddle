import QtQuick
import qs.config
import qs.widgets
// Titled block of settings. While searching it only shows if something inside matches.
Column {
    id: g
    property string title: ""
    default property alias inner: box.data
    readonly property bool any: !Find.text || Array.from(box.children).some(c => c.matches === true)
    width: parent?.width ?? 0; spacing: th.px(6)
    height: any ? implicitHeight : 0; clip: !any
    opacity: any ? 1 : 0
    Txt { text: g.title; size: 12.5; font.weight: Font.Bold; color: th.accent; leftPadding: th.px(6); height: th.px(26) }
    Rectangle { width: parent.width; height: box.implicitHeight + th.px(8); radius: th.corner("card", th.radiusM, 0); color: th.card; Column { id: box; x: th.px(4); y: th.px(4); width: parent.width - th.px(8) } }
    Item { width: 1; height: th.px(10) }
}

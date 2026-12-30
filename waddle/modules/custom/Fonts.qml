import QtQuick
import qs.config
import qs.widgets
CRow {
    id: r
    property bool open: false
    tall: true
    Column {
        width: r.width; spacing: th.px(5)
        Tap { kind: ""; width: parent.width; height: th.px(32); radius: th.radiusS; onClicked: r.open = !r.open; Txt { x: th.px(10); width: parent.width - th.px(40); height: parent.height; text: r.value ?? ""; font.family: r.value ?? "" } Icon { icon: "expand_more"; size: 18; rotation: r.open ? 180 : 0; anchors { right: parent.right; rightMargin: th.px(8); verticalCenter: parent.verticalCenter } } }
        Loader {
            width: parent.width; active: r.open; visible: active; height: active ? th.px(196) : 0
            sourceComponent: Item {
                Field { id: q; width: parent.width; height: th.px(32); icon: "search"; placeholder: "Find a font" }
                ListView {
                    id: lv; y: th.px(38); width: parent.width; height: th.px(156); clip: true; boundsBehavior: Flickable.StopAtBounds
                    model: Qt.fontFamilies().filter(f => !q.text || f.toLowerCase().includes(q.text.toLowerCase()))
                    delegate: Tap { required property string modelData; kind: ""; width: lv.width; height: th.px(28); flat: true; radius: th.radiusS; active: modelData === r.value; onClicked: r.put(modelData); Txt { x: th.px(10); width: parent.width - x; height: parent.height; text: parent.parent.modelData; font.family: text; color: parent.parent.ink } }
                    ScrollMark { flick: lv }
                }
            }
        }
    }
}

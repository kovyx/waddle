import QtQuick
import qs.config
import qs.widgets
Opt {
    id: o
    property bool open: false
    Tap { width: th.px(230); height: th.px(36); onClicked: o.open = !o.open
        Txt { x: th.px(12); width: parent.width - th.px(40); height: parent.height; text: o.value ?? ""; font.family: o.value ?? "" }
        Icon { icon: "expand_more"; size: 18; anchors { right: parent.right; rightMargin: th.px(8); verticalCenter: parent.verticalCenter } rotation: o.open ? 180 : 0; Behavior on rotation { enabled: Motion.moves; Anim {} } } }
    below: Loader {
        active: o.open; width: parent.width; height: active ? th.px(230) : 0
        sourceComponent: Item {
            Field { id: q; width: parent.width; icon: "search"; placeholder: "Find a font"; Component.onCompleted: input.forceActiveFocus() }
            ListView {
                id: lv
                y: th.px(42); width: parent.width; height: th.px(182); clip: true; boundsBehavior: Flickable.StopAtBounds
                model: Qt.fontFamilies().filter(f => !q.text || f.toLowerCase().includes(q.text.toLowerCase()))
                delegate: Tap { required property string modelData; width: lv.width; height: th.px(30); flat: true; radius: th.corner("row", th.radiusS, height); onClicked: { o.put(modelData); o.open = false; } Txt { x: th.px(10); height: parent.height; width: parent.width - x; text: parent.parent.modelData; font.family: text; color: text === o.value ? th.accent : th.text } }
                ScrollMark { flick: lv }
            }
        }
    }
}

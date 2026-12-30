import QtQuick
import qs.config
import qs.services
import qs.widgets
// One line of the editor. `key` changes the picked surface's style, `path` a normal setting.
Item {
    id: r
    property string title: ""
    property string key: ""
    property string path: ""
    property var fallback: undefined
    property var value: path ? Config.get(path) : key ? Custom.seen(key, fallback) : undefined
    property bool mine: path ? !Config.same(value, Config.def(path)) : key ? Custom.own(key) !== undefined : false
    function put(v: var): void { if (path) Config.set(path, v); else Custom.put(key, v); }
    function undo(): void { if (path) Config.reset(path); else Custom.put(key, undefined); }
    default property alias control: slot.data
    property real head: th.px(104)
    property bool tall: false               // control goes under the title
    width: parent?.width ?? 0
    height: visible ? (tall ? th.px(26) + slot.childrenRect.height + th.px(6) : Math.max(th.px(34), slot.childrenRect.height + th.px(6))) : 0
    Txt { width: r.tall ? parent.width - th.px(30) : r.head; height: r.tall ? th.px(26) : parent.height; text: r.title; size: 12.5; font.weight: r.mine ? Font.Bold : Font.Medium; color: r.mine ? th.accent : th.text }
    Item { id: slot; x: r.tall ? 0 : r.head; y: r.tall ? th.px(26) : (parent.height - childrenRect.height) / 2; width: parent.width - x - (r.tall ? 0 : th.px(26)) }
    IconBtn { size: 24; iconSize: 15; flat: true; icon: "undo"; label: "Back to normal"; iconColor: th.sub; x: parent.width - width; y: r.tall ? th.px(1) : (parent.height - height) / 2; visible: r.mine; onClicked: r.undo() }
}

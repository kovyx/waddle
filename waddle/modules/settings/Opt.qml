import QtQuick
import qs.config
import qs.widgets
// One setting: text on the left, control on the right, a reset arrow once it differs from the default
Item {
    id: opt
    property string title: ""
    property string desc: ""
    property string path: ""
    property string words: ""
    property bool on: true              // greyed out when it has no effect right now
    default property alias control: slot.data
    property alias below: under.data
    readonly property var value: path ? Config.get(path) : undefined
    readonly property bool changed: path !== "" && !Config.same(value, Config.def(path))
    readonly property bool matches: !Find.text || (title + " " + desc + " " + words + " " + path).toLowerCase().includes(Find.text.toLowerCase())
    function put(v: var): void { Config.set(path, v); }
    width: parent?.width ?? 0
    height: matches ? Math.max(th.px(54), texts.implicitHeight + th.px(18)) + (under.children.length ? under.childrenRect.height + th.px(6) : 0) : 0
    visible: height > 0
    clip: true
    readonly property real rowH: Math.max(th.px(54), texts.implicitHeight + th.px(18))
    Column {
        id: texts
        x: th.px(12); y: (opt.rowH - height) / 2; width: Math.max(th.px(120), parent.width - slot.width - th.px(72)); opacity: opt.on ? 1 : 0.45
        Txt { width: parent.width; text: opt.title; size: 13.5; font.weight: Font.Medium; wrapMode: Text.Wrap; maximumLineCount: 2 }
        Txt { width: parent.width; visible: text !== ""; text: opt.desc; size: 11.5; color: th.sub; wrapMode: Text.Wrap; maximumLineCount: 3 }
    }
    IconBtn {
        size: 28; iconSize: 16; flat: true; icon: "undo"; label: "Back to default"; iconColor: th.sub
        anchors.right: slot.left; anchors.rightMargin: th.px(8); y: (opt.rowH - height) / 2
        opacity: opt.changed ? 1 : 0; enabledTap: opt.changed; visible: opacity > 0; Behavior on opacity { Fade {} }
        onClicked: Config.reset(opt.path)
    }
    Item { id: slot; width: childrenRect.width; height: childrenRect.height; anchors { right: parent.right; rightMargin: th.px(12) } y: (opt.rowH - height) / 2; opacity: opt.on ? 1 : 0.45; enabled: opt.on }
    Item { id: under; x: th.px(12); y: opt.rowH; width: parent.width - th.px(24); height: childrenRect.height }
}

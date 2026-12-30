import QtQuick
import qs.config
import qs.widgets
Rectangle {
    id: c
    property string part: "dash/" + (title || "card").toLowerCase()
    readonly property string skinId: part
    readonly property QtObject th: Skins.of(part)
    readonly property bool slab: Skins.slab(part)
    property string title: ""
    property alias side: corner.data
    default property alias inner: body.data
    property alias body: body
    property int order: 0
    readonly property real head: title ? th.px(38) : th.px(14)
    implicitHeight: head + body.childrenRect.height + th.px(14)
    radius: th.corner("card", th.radiusM, 0); color: slab ? "transparent" : th.card
    Loader { active: c.slab; anchors.fill: parent; sourceComponent: Glass { radius: c.radius } }
    Txt { visible: c.title !== ""; x: th.px(16); y: th.px(8); height: th.px(26); text: c.title; size: 13; font.weight: Font.Bold; color: th.sub }
    Row { id: corner; anchors { right: parent.right; rightMargin: th.px(10) } y: th.px(6); height: th.px(28); spacing: th.px(4) }
    Item { id: body; x: th.px(16); y: c.head; width: parent.width - th.px(32); height: parent.height - y - th.px(14) }
    property real up: Motion.moves ? 0 : 1; opacity: Motion.on ? 0 : 1; transform: Translate { y: (1 - c.up) * th.px(18) }
    SequentialAnimation { running: Motion.on; PauseAnimation { duration: c.order * Motion.step * 1.6 } ParallelAnimation { Fade { target: c; property: "opacity"; to: 1; duration: Motion.normal } Anim { target: c; property: "up"; to: 1; duration: Motion.slow } } }
}

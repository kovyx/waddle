import QtQuick
import qs.config
Rectangle {
    id: mark
    required property Flickable flick
    parent: flick
    readonly property real ratio: flick.height / Math.max(1, flick.contentHeight)
    visible: ratio < 0.999
    z: 10
    x: flick.width - width - 1
    width: th.px(4); radius: th.corner("scrollbar", 2, width)
    height: Math.max(th.px(24), flick.height * ratio)
    y: (flick.height - height) * Math.max(0, Math.min(1, (flick.contentY - flick.originY) / Math.max(1, flick.contentHeight - flick.height)))
    color: th.text
    opacity: flick.moving || hov.hovered || hold.running ? 0.45 : 0.12
    Behavior on opacity { Fade {} }
    HoverHandler { id: hov; margin: 8 }
    Timer { id: hold; interval: 700 }
    Connections { target: mark.flick; function onContentYChanged() { hold.restart(); } }
}

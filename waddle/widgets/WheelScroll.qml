import QtQuick
import qs.config
WheelHandler {
    id: wh
    required property Flickable flick
    property real goal: 0
    target: null
    acceptedDevices: PointerDevice.Mouse
    onWheel: e => {
        const max = Math.max(0, flick.contentHeight - flick.height) + flick.originY;
        if (!anim.running) goal = flick.contentY;
        goal = Math.max(flick.originY, Math.min(max, goal - e.angleDelta.y * 0.9));
        if (Motion.on) { anim.to = goal; anim.restart(); } else flick.contentY = goal;
    }
    property NumberAnimation anim: NumberAnimation { target: wh.flick; property: "contentY"; duration: Math.max(1, Motion.normal); easing.type: Easing.OutCubic }
}

import QtQuick
import qs.config
import "../config/colors.js" as C
// Pressable area: hover tint, squish on press, keyboard focus ring. Base of every button and row.
Rectangle {
    id: tap
    property string kind: "row"         // what customise mode calls it
    readonly property var look: th.kind(kind)
    property bool active: false
    property bool enabledTap: true
    property bool squish: true
    property bool flat: false
    property color fillColor: flat ? "transparent" : th.card
    property color activeColor: th.accent
    property int buttons: Qt.LeftButton
    property alias hovered: ma.containsMouse
    property alias pressed: ma.pressed
    property alias cursorShape: ma.cursorShape
    default property alias inner: body.data
    signal clicked(var mouse)
    signal pressAndHold()
    signal wheel(var w)
    property bool takesWheel: false

    radius: th.corner("row", th.radiusM, height)
    opacity: enabledTap ? 1 : 0.45
    property color onColor: look.on ?? activeColor
    readonly property bool dyed: !!look.off && !flat
    property color ink: active ? (look.on ? C.ink(Qt.color(look.on)) : th.accentInk) : dyed ? C.ink(Qt.color(look.off)) : th.text
    color: active ? (ma.containsMouse ? Qt.lighter(onColor, 1.08) : onColor)
         : dyed ? Qt.tint(look.off, Qt.alpha(ink, ma.pressed ? 0.2 : ma.containsMouse ? 0.1 : 0))
         : ma.pressed ? th.cardPress : ma.containsMouse ? th.cardHover : fillColor
    Behavior on color { CFade {} }
    scale: squish && ma.pressed && Motion.moves ? 0.94 : 1
    Behavior on scale { enabled: Motion.moves; Anim { duration: Motion.normal } }
    activeFocusOnTab: false
    border.width: activeFocus ? 2 : flat ? 0 : th.px(look.edge ?? 0)
    border.color: activeFocus ? th.accent : look.line ?? th.accent
    Keys.onReturnPressed: if (enabledTap) clicked(null)
    Keys.onSpacePressed: if (enabledTap) clicked(null)

    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        enabled: tap.enabledTap
        acceptedButtons: tap.buttons
        cursorShape: Qt.PointingHandCursor
        onClicked: m => tap.clicked(m)
        onPressAndHold: tap.pressAndHold()
        onWheel: w => { if (tap.takesWheel) tap.wheel(w); else w.accepted = false; }
    }
    Item { id: body; anchors.fill: parent }
}

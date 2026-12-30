import QtQuick
import qs.config
import qs.services
import qs.widgets
// Base of every bar item: hover pill, clicks, wheel, tooltip
Item {
    id: bi
    property string itemId: ""
    readonly property string part: itemId ? "bar/" + itemId : "bar"
    readonly property QtObject th: Skins.of(part)
    readonly property bool slab: itemId !== "" && Skins.slab(part)
    property var bar
    property bool shownInBar: true
    property string tip: ""
    property string panel: ""           // opens this panel on click
    property bool lit: panel !== "" && Panels.current === panel && Panels.screen === bar?.screen
    property bool clickable: true
    property real sidePad: 9
    property alias hovered: ma.containsMouse
    default property alias inner: row.data
    property alias spacing: row.spacing
    signal clicked(var m)
    signal rightClicked()
    signal middleClicked()
    signal scrolled(int d)
    implicitWidth: row.implicitWidth + th.px(sidePad) * 2
    function centerX(): real { return bi.mapToItem(null, bi.width / 2, 0).x; }

    Loader { active: bi.slab; anchors { fill: parent; topMargin: th.px(4); bottomMargin: th.px(4); leftMargin: th.px(1); rightMargin: th.px(1) } sourceComponent: Glass { radius: th.corner("barItem", Math.max(0, th.radius - th.px(4)), height) } }
    Rectangle {
        anchors { fill: parent; topMargin: th.px(5); bottomMargin: th.px(5) }
        radius: th.corner("barItem", Math.max(0, th.radius - th.px(4)), height)
        color: bi.lit ? th.accent : ma.pressed && bi.clickable ? th.cardPress : ma.containsMouse && bi.clickable ? th.cardHover : "transparent"
        Behavior on color { CFade {} }
        scale: ma.pressed && Motion.moves && bi.clickable ? 0.92 : 1
        Behavior on scale { enabled: Motion.moves; Anim {} }
    }
    MouseArea {
        id: ma
        anchors.fill: parent
        hoverEnabled: true
        acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
        cursorShape: bi.clickable ? Qt.PointingHandCursor : Qt.ArrowCursor
        property real acc: 0
        onEntered: bi.bar?.tip.show(bi, bi.tip)
        onExited: bi.bar?.tip.hide()
        onClicked: m => {
            bi.bar?.tip.hide();
            if (m.button === Qt.RightButton) bi.rightClicked();
            else if (m.button === Qt.MiddleButton) bi.middleClicked();
            else { if (bi.panel) Panels.toggle(bi.panel, bi.centerX(), bi.bar.screen); bi.clicked(m); }
        }
        onWheel: w => { acc += w.angleDelta.y; if (Math.abs(acc) >= 60) { bi.scrolled(acc > 0 ? 1 : -1); acc = 0; } }
    }
    Row { id: row; anchors.centerIn: parent; height: parent.height; spacing: th.px(5) }
}

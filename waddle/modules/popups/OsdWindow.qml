import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.widgets
LazyLoader {
    id: root
    readonly property QtObject th: Skins.of("osd")
    property bool linger: false
    readonly property bool wanted: Osd.visible && !(Config.o.island.enabled && Config.o.island.osd)
    onWantedChanged: if (!wanted) { linger = true; off.restart(); }
    property Timer off: Timer { interval: Motion.exit + 150; onTriggered: root.linger = false }
    active: wanted || linger
    PanelWindow {
        id: win
        readonly property string pos: Config.o.osd.position
        readonly property bool tall: pos === "left" || pos === "right"
        readonly property bool bar: Osd.value >= 0
        property ShellScreen place
        Component.onCompleted: { place = Hypr.focusedScreen; Qt.callLater(() => shown = Qt.binding(() => Osd.visible)); }
        property bool shown: false
        screen: place
        color: "transparent"
        WlrLayershell.namespace: "waddle-osd"
        WlrLayershell.layer: WlrLayer.Overlay
        exclusiveZone: 0
        mask: Region {}
        anchors { bottom: pos === "bottom"; top: pos === "top"; left: pos === "left"; right: pos === "right" }
        margins { bottom: th.px(Config.o.dock.enabled && Config.o.bar.position !== "bottom" ? Config.o.dock.iconSize + 40 : 46); top: th.px(10); left: th.px(10); right: th.px(10) }
        implicitWidth: tall ? th.px(110) : th.px(340); implicitHeight: tall ? th.px(300) : th.px(90)
        Item {
            id: box
            readonly property bool vert: win.tall && win.bar
            width: vert ? th.px(58) : win.tall ? th.px(90) : win.bar ? th.px(300) : pill.implicitWidth + th.px(44)
            height: vert ? th.px(240) : th.px(58)
            Behavior on width { enabled: Motion.moves; Anim {} }
            anchors.centerIn: parent
            opacity: win.shown ? 1 : 0; Behavior on opacity { Fade {} }
            scale: win.shown || !Motion.moves ? 1 : 0.8; Behavior on scale { enabled: Motion.moves; Anim { duration: Motion.enter } }
            Glass { anchors.fill: parent; radius: th.corner("osd", 999, Math.min(width, height)) }
            Row {
                id: pill
                visible: !win.bar; anchors.centerIn: parent; spacing: th.px(10)
                Icon { icon: Osd.icon; size: 24; fill: true; color: th.accent; anchors.verticalCenter: parent.verticalCenter }
                Txt { visible: !win.tall; text: Osd.label; display: true; size: 22; elide: Text.ElideNone; anchors.verticalCenter: parent.verticalCenter }
            }
            Item {
                visible: win.bar; anchors.fill: parent
                Icon { id: ic; icon: Osd.icon; size: 24; fill: true; color: th.accent; width: th.px(28); x: box.vert ? (parent.width - width) / 2 : th.px(18); y: box.vert ? parent.height - height - th.px(16) : (parent.height - height) / 2; SequentialAnimation { id: bump; NumberAnimation { target: ic; property: "scale"; to: 1.25; duration: 80 } Anim { target: ic; property: "scale"; to: 1 } } }
                Rectangle {
                    id: rail
                    x: box.vert ? (parent.width - width) / 2 : th.px(58); y: box.vert ? th.px(18) : (parent.height - height) / 2
                    width: box.vert ? th.px(10) : parent.width - th.px(130); height: box.vert ? parent.height - th.px(74) : th.px(10)
                    radius: th.corner("osdBar", th.px(5), Math.min(width, height)); color: th.cardPress
                    readonly property real f: Math.min(1, Osd.value)
                    Rectangle {
                        radius: parent.radius; color: Osd.value > 1 ? th.warn : th.accent
                        width: box.vert ? parent.width : Math.max(rail.f > 0 ? height : 0, parent.width * rail.f); height: box.vert ? Math.max(rail.f > 0 ? width : 0, parent.height * rail.f) : parent.height
                        anchors.bottom: parent.bottom
                        Behavior on width { enabled: Motion.on; Fade {} }
                        Behavior on height { enabled: Motion.on; Fade {} }
                    }
                }
                Txt { visible: !box.vert; anchors { right: parent.right; rightMargin: th.px(20); verticalCenter: parent.verticalCenter; verticalCenterOffset: 1 } text: Osd.label; display: true; size: 22 }
            }
            Connections { target: Osd; function onStampChanged() { if (Motion.moves) bump.restart(); } }
        }
    }
}

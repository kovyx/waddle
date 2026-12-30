import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
// A ringing alarm, a new trophy, and "keep this filter?"
Scope {
    LazyLoader {
        active: Timers.ringing !== ""
        PanelWindow {
            WlrLayershell.namespace: "waddle-ring"; WlrLayershell.layer: WlrLayer.Overlay; WlrLayershell.keyboardFocus: WlrKeyboardFocus.Exclusive; exclusionMode: ExclusionMode.Ignore
            anchors { left: true; right: true; top: true; bottom: true } color: Qt.alpha(th.bg, 0.6)
            Column { anchors.centerIn: parent; spacing: th.px(14); Icon { id: bell; anchors.horizontalCenter: parent.horizontalCenter; icon: "notifications_active"; size: 110; fill: true; color: th.accent; transformOrigin: Item.Top; SequentialAnimation on rotation { loops: Animation.Infinite; running: Motion.moves; NumberAnimation { to: 16; duration: 90 } NumberAnimation { to: -16; duration: 160 } NumberAnimation { to: 11; duration: 140 } NumberAnimation { to: 0; duration: 110 } PauseAnimation { duration: 480 } } } Txt { anchors.horizontalCenter: parent.horizontalCenter; text: Clock.time; display: true; size: 110 } Txt { anchors.horizontalCenter: parent.horizontalCenter; text: Timers.ringing; size: 22; font.weight: Font.Bold } Row { anchors.horizontalCenter: parent.horizontalCenter; spacing: th.px(10); Btn { height: th.px(48); text: "Stop"; icon: "alarm_off"; primary: true; onClicked: Timers.quiet() } Btn { height: th.px(48); text: "9 more minutes"; icon: "snooze"; onClicked: Timers.snooze() } } }
            Item { focus: true; Keys.onPressed: e => e.key === Qt.Key_Space ? Timers.snooze() : Timers.quiet() }
        }
    }
    LazyLoader {
        active: !!Trophies.latest || !Modes.filterKept
        PanelWindow {
            id: tw
            WlrLayershell.namespace: "waddle-trophy"; WlrLayershell.layer: WlrLayer.Overlay; exclusionMode: ExclusionMode.Ignore; color: "transparent"
            anchors.bottom: true; margins.bottom: th.px(60); implicitWidth: th.px(460); implicitHeight: th.px(110)
            readonly property bool ask: !Modes.filterKept
            property var a: Trophies.latest
            Rectangle {
                anchors.centerIn: parent; width: th.px(420); height: th.px(82); radius: th.corner("popup", th.radius, height); color: th.surface; border.width: 1; border.color: th.outline
                Rectangle { visible: !tw.ask; x: th.px(14); width: th.px(54); height: width; radius: width / 2; color: th.warn; anchors.verticalCenter: parent.verticalCenter; Icon { id: ti; anchors.centerIn: parent; icon: tw.a?.icon ?? "trophy"; size: 32; fill: true; color: "#2a2005" } RotationAnimation on rotation { from: -200; to: 0; duration: 900; easing.type: Easing.OutBack; running: Motion.moves } }
                Column { visible: !tw.ask; x: th.px(84); width: parent.width - x - th.px(12); anchors.verticalCenter: parent.verticalCenter; Txt { text: "Trophy"; size: 11.5; font.weight: Font.Bold; color: th.warn } Txt { width: parent.width; text: tw.a?.name ?? ""; display: true; size: 26; height: th.px(28) } Txt { width: parent.width; text: tw.a?.text ?? ""; size: 12; color: th.sub } }
                Row { visible: tw.ask; anchors.centerIn: parent; spacing: th.px(10); Txt { height: th.px(40); text: "Can you still read this?"; size: 14; font.weight: Font.Bold } Btn { height: th.px(40); text: "Keep it"; primary: true; onClicked: Modes.keepFilter() } Btn { height: th.px(40); text: "Undo (" + Modes.filterLeft + ")"; onClicked: Modes.setFilter("") } }
                transform: Translate { id: up; y: th.px(120); NumberAnimation on y { to: 0; duration: Math.max(1, Motion.enter * 1.4); easing.type: Easing.OutBack } }
            }
        }
    }
}

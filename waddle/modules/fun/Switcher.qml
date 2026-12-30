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
// Alt+Tab with live pictures, most recent window first
Overlay {
    id: win
    name: "switcher"
    dim: 0.3
    property var order: []
    property int at: 0
    function step(d: int): void { if (order.length) at = (at + d + order.length) % order.length; }
    function commit(): void { const w = order[at]; Panels.close(); if (w) Hypr.focusWindow(w); }
    Component.onCompleted: { order = Hypr.toplevels.slice().filter(t => t.wayland).sort((a, b) => (a.lastIpcObject?.focusHistoryID ?? 99) - (b.lastIpcObject?.focusHistoryID ?? 99)); at = order.length > 1 ? 1 : 0; Hypr.refreshWindows(); }
    Connections { target: Modes; function onSwitchStep(d) { win.step(d); } function onSwitchDone() { win.commit(); } }
    readonly property int cols: Math.min(order.length || 1, Math.max(1, Math.floor((width - 80) / th.px(236))))
    Rectangle {
        anchors.centerIn: parent; width: win.cols * th.px(236) + th.px(24); height: g.height + th.px(66); radius: th.corner("panel", th.radius, 0); color: th.glass; border.width: 1; border.color: th.outline; visible: win.order.length > 0
        scale: Motion.moves ? 0.9 + 0.1 * win.t : 1; opacity: win.t
        Rectangle { id: hi; readonly property int c: win.at % win.cols; readonly property int r: Math.floor(win.at / win.cols); x: th.px(12) + c * th.px(236); y: th.px(12) + r * th.px(176); width: th.px(236); height: th.px(176); radius: th.corner("tile", th.radiusM, 0); color: th.accentDim; border.width: 2; border.color: th.accent; Behavior on x { enabled: Motion.moves; Anim { duration: Motion.normal } } Behavior on y { enabled: Motion.moves; Anim { duration: Motion.normal } } }
        Grid {
            id: g
            x: th.px(12); y: th.px(12); columns: win.cols
            Repeater { model: win.order; Item { id: w; required property var modelData; required property int index; readonly property var e: Apps.find(modelData.wayland?.appId ?? ""); width: th.px(236); height: th.px(176)
                ClippingRectangle { x: th.px(10); y: th.px(10); width: parent.width - th.px(20); height: th.px(124); radius: th.corner("windowPreview", th.radiusS, height); color: th.raised; ScreencopyView { anchors.centerIn: parent; captureSource: w.modelData.wayland; live: win.shown; constraintSize: Qt.size(parent.width, parent.height) } }
                Row { x: th.px(12); y: th.px(140); spacing: th.px(8); AppIcon { size: 24; icon: w.e?.icon ?? w.modelData.wayland?.appId ?? ""; name: w.modelData.wayland?.appId ?? "" } Txt { width: th.px(176); height: th.px(24); text: w.modelData.title ?? ""; size: 12.5; font.weight: Font.DemiBold } }
                MouseArea { anchors.fill: parent; hoverEnabled: true; onPositionChanged: win.at = w.index; onClicked: win.commit() } } }
        }
        Txt { anchors { bottom: parent.bottom; bottomMargin: th.px(10); horizontalCenter: parent.horizontalCenter } text: "Workspace " + (win.order[win.at]?.workspace?.name ?? "?") + "  ·  Q closes it"; size: 12; color: th.sub; height: th.px(26) }
    }
    Empty { visible: !win.order.length; anchors.centerIn: parent; width: th.px(300); title: "No windows"; body: "Open something first" }
    root.Keys.onPressed: e => { if (e.key === Qt.Key_Tab || e.key === Qt.Key_Right) win.step(e.modifiers & Qt.ShiftModifier ? -1 : 1); else if (e.key === Qt.Key_Backtab || e.key === Qt.Key_Left) win.step(-1); else if (e.key === Qt.Key_Down) win.step(win.cols); else if (e.key === Qt.Key_Up) win.step(-win.cols); else if (e.key === Qt.Key_Return || e.key === Qt.Key_Space) win.commit(); else if (e.key === Qt.Key_Q && win.order[win.at]) { Hypr.closeWindow(win.order[win.at]); const l = win.order.slice(); l.splice(win.at, 1); win.order = l; win.at = Math.min(win.at, Math.max(0, l.length - 1)); } }
    root.Keys.onReleased: e => { if (e.key === Qt.Key_Alt && !e.isAutoRepeat) win.commit(); }
}

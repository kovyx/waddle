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
// Eight things around the pointer. Fling towards one or press 1 to 8.
Overlay {
    id: win
    name: "radial"
    dim: 0.25
    readonly property var acts: Config.list(Config.o.extras.radial).map(i => Actions.get(i)).filter(a => a).slice(0, 10)
    property real cx: width / 2
    property real cy: height / 2
    property bool placed: false
    property int sel: -1
    readonly property real big: th.px(190)
    Process { running: Hypr.present; command: ["hyprctl", "cursorpos", "-j"]; stdout: StdioCollector { onStreamFinished: { try { const p = JSON.parse(text), m = win.big + 20; win.cx = Math.max(m, Math.min(win.width - m, p.x - (win.screen?.x ?? 0))); win.cy = Math.max(m, Math.min(win.height - m, p.y - (win.screen?.y ?? 0))); } catch (e) {} win.placed = true; } } }
    function go(i: int): void { const a = acts[i]; Panels.close(); if (a) a.run(); }
    MouseArea { anchors.fill: parent; hoverEnabled: true; onPositionChanged: m => { const dx = m.x - win.cx, dy = m.y - win.cy; win.sel = Math.hypot(dx, dy) < th.px(46) || !win.acts.length ? -1 : Math.round(((Math.atan2(dx, -dy) / 6.2832 + 1) % 1) * win.acts.length) % win.acts.length; } onClicked: win.sel < 0 ? Panels.close() : win.go(win.sel) }
    Item {
        x: win.cx; y: win.cy; scale: Motion.moves ? 0.5 + 0.5 * win.t : 1; opacity: win.t; rotation: Motion.moves ? (win.t - 1) * 50 : 0
        Rectangle { width: win.big * 2; height: width; x: -win.big; y: x; radius: width / 2; color: Qt.alpha(th.bg, 0.6); border.width: 1; border.color: th.outline }
        Shape { visible: win.sel >= 0; preferredRendererType: Shape.CurveRenderer; ShapePath { strokeWidth: th.px(92); strokeColor: Qt.alpha(th.accent, 0.95); fillColor: "transparent"; capStyle: ShapePath.FlatCap; PathAngleArc { centerX: 0; centerY: 0; radiusX: win.big - th.px(52); radiusY: radiusX; sweepAngle: 360 / Math.max(1, win.acts.length) - 3; startAngle: -90 - sweepAngle / 2 + arc.a } } QtObject { id: arc; property real a: 0; readonly property int s: win.sel; onSChanged: if (s >= 0) { const g = s * 360 / win.acts.length; a = a + ((g - a % 360 + 540) % 360) - 180; } Behavior on a { enabled: Motion.moves; Anim { duration: Motion.fast } } } }
        Repeater { model: win.acts; Item { id: it; required property var modelData; required property int index; readonly property real an: index * 6.2832 / win.acts.length; readonly property bool on: win.sel === index; x: Math.sin(an) * (win.big - th.px(52)); y: -Math.cos(an) * (win.big - th.px(52)); scale: on && Motion.moves ? 1.18 : 1; Behavior on scale { Anim {} } Icon { anchors.centerIn: parent; anchors.verticalCenterOffset: -th.px(8); icon: it.modelData.icon; size: 30; fill: it.on; color: it.on ? th.accentInk : th.text } Txt { anchors.centerIn: parent; anchors.verticalCenterOffset: th.px(17); text: it.modelData.short ?? it.modelData.name; size: 11; font.weight: Font.DemiBold; width: Math.min(implicitWidth, th.px(82)); color: it.on ? th.accentInk : th.sub } } }
        Tux { visible: Theme.a.penguin; size: 62; x: -width / 2; y: -height / 2; rotation: win.sel < 0 ? 0 : win.sel * 360 / win.acts.length > 180 ? -10 : 10; Behavior on rotation { Anim {} } }
    }
    root.Keys.onPressed: e => { const n = e.key - Qt.Key_1; if (n >= 0 && n < win.acts.length) win.go(n); else if (e.key === Qt.Key_Right || e.key === Qt.Key_Tab) win.sel = (win.sel + 1) % win.acts.length; else if (e.key === Qt.Key_Left) win.sel = (win.sel + win.acts.length - 1 + (win.sel < 0 ? 1 : 0)) % win.acts.length; else if (e.key === Qt.Key_Return && win.sel >= 0) win.go(win.sel); }
}

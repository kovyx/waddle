import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
// Rounded screen corners and the glow that follows the bass. Clicks go right through.
PanelWindow {
    id: win
    required property var modelData
    screen: modelData
    color: "transparent"
    WlrLayershell.namespace: "waddle-edges"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    anchors { left: true; right: true; top: true; bottom: true }
    mask: Region {}
    readonly property var o: Config.o.effects
    readonly property real r: th.px(o.roundSize)
    property bool _on: false
    function sync(): void { const w = o.glow; if (w !== _on) { _on = w; Viz.watchers += w ? 1 : -1; } }
    readonly property bool wantsGlow: o.glow
    onWantsGlowChanged: sync()
    Component.onCompleted: sync()
    Component.onDestruction: if (_on) Viz.watchers--
    property real beat: o.glow && Viz.active ? Math.min(1, Viz.bass * 1.3) : 0
    Behavior on beat { NumberAnimation { duration: 90 } }
    component Side: Rectangle { property bool flat; opacity: win.beat; gradient: Gradient { orientation: flat ? Gradient.Horizontal : Gradient.Vertical; GradientStop { position: 0; color: Qt.alpha(th.accent, 0.62) } GradientStop { position: 0.4; color: Qt.alpha(th.accent2, 0.16) } GradientStop { position: 1; color: "transparent" } } }
    readonly property real deep: th.px(26) + beat * th.px(34)
    Item {
        anchors.fill: parent; visible: win.beat > 0.01
        Side { width: parent.width; height: win.deep }
        Side { width: parent.width; height: win.deep; rotation: 180; anchors.bottom: parent.bottom }
        Side { flat: true; width: win.deep; height: parent.height }
        Side { flat: true; width: win.deep; height: parent.height; rotation: 180; anchors.right: parent.right }
    }
    Repeater {
        model: win.o.roundScreen ? 4 : 0
        Shape {
            required property int index
            width: win.r; height: win.r; rotation: index * 90; preferredRendererType: Shape.CurveRenderer
            x: index === 1 || index === 2 ? win.width - win.r : 0; y: index > 1 ? win.height - win.r : 0
            ShapePath { strokeWidth: -1; fillColor: "#000000"; startX: 0; startY: 0; PathLine { x: win.r; y: 0 } PathArc { x: 0; y: win.r; radiusX: win.r; radiusY: win.r; direction: PathArc.Counterclockwise } PathLine { x: 0; y: 0 } }
        }
    }
}

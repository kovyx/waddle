import QtQuick
import Quickshell.Widgets
import qs.config
import qs.widgets
// Frosted glass over the wallpaper. The blur is one small picture made once, so any number of these cost next to nothing.
Item {
    id: f
    property Item blurred          // the blurred copy of the wallpaper
    property Item stage            // what it covers
    property real radius: th.corner("panel", th.radius * 1.3, height)
    property real tint: th.dark ? 0.46 : 0.55
    property bool edge: true
    default property alias inner: body.data
    readonly property point at: { f.x; f.y; f.width; f.height; f.parent?.x; f.parent?.y; f.parent?.parent?.x; f.parent?.parent?.y; f.nudge; return f.stage ? f.mapToItem(f.stage, 0, 0) : Qt.point(0, 0); }
    property real nudge: 0         // bind to whatever moves an outer parent
    ClippingRectangle {
        anchors.fill: parent; radius: f.radius; color: th.surface
        ShaderEffectSource {
            readonly property real k: f.blurred && f.stage ? f.blurred.width / Math.max(1, f.stage.width) : 1
            anchors.fill: parent; sourceItem: f.blurred; smooth: true
            sourceRect: Qt.rect(f.at.x * k, f.at.y * k, f.width * k, f.height * k)
        }
        Rectangle { anchors.fill: parent; color: th.bg; opacity: f.tint }
        Rectangle { anchors.fill: parent; gradient: Gradient { GradientStop { position: 0; color: Qt.alpha("#ffffff", th.dark ? 0.10 : 0.35) } GradientStop { position: 0.45; color: "transparent" } } }
    }
    Rectangle { anchors.fill: parent; visible: f.edge; radius: f.radius; color: "transparent"; border.width: 1; border.color: Qt.alpha(th.dark ? "#ffffff" : th.text, 0.16) }
    Item { id: body; anchors.fill: parent }
}

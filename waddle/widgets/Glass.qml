import QtQuick
import qs.config
// Frosted slab: see-through fill, a light edge on top. Hyprland blurs what is behind it.
// Its surface can ask for more in customise mode (gradient, picture, glow…); then Slab draws it.
Rectangle {
    id: g
    property bool sheen: true
    property color edgeColor: th.outline
    property var look: th.look
    readonly property bool fancy: { for (const k in look) return true; return false; }
    radius: th.radius
    color: fancy ? "transparent" : th.glass
    border.width: fancy ? 0 : th.edge
    border.color: g.edgeColor
    Loader {
        active: g.fancy; anchors.fill: parent
        sourceComponent: Slab { radius: g.radius; look: g.look; edgeColor: g.edgeColor }
    }
    Rectangle {
        visible: g.sheen && !g.fancy
        anchors { fill: parent; margins: 1 }
        radius: Math.max(0, g.radius - 1)
        gradient: Gradient {
            GradientStop { position: 0; color: Qt.alpha(th.dark ? th.accent : "#ffffff", th.dark ? 0.09 : 0.35) }
            GradientStop { position: Math.min(0.5, 70 / Math.max(1, g.height)); color: "transparent" }
        }
    }
}

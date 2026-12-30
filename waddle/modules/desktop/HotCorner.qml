import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
// Push the pointer into a corner to do something
PanelWindow {
    id: win
    required property var modelData     // { k: "hotTL", l, t }
    screen: Quickshell.screens[0] ?? null
    readonly property string act: Config.o.effects[modelData.k]
    visible: act !== "" && !Hypr.fullscreen
    color: "transparent"
    WlrLayershell.namespace: "waddle-corner"
    WlrLayershell.layer: WlrLayer.Overlay
    exclusionMode: ExclusionMode.Ignore
    anchors { left: modelData.l; right: !modelData.l; top: modelData.t; bottom: !modelData.t }
    implicitWidth: 4; implicitHeight: 4
    HoverHandler { id: h; onHoveredChanged: hovered ? wait.restart() : wait.stop() }
    Timer { id: wait; interval: 140; onTriggered: if (Panels.current) Panels.close(); else Actions.get(win.act)?.run() }
}

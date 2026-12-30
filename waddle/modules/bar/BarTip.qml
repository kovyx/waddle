import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.widgets
// Tooltip for bar items; the window only exists while it is on screen
Scope {
    id: root
    readonly property QtObject th: Skins.of("tooltip")
    property var bar
    property string text: ""
    property real cx: 0
    property bool on: false
    function show(item: Item, t: string): void { if (!Config.o.bar.tooltips || !t || Panels.current) return; text = t; cx = item.mapToItem(null, item.width / 2, 0).x; wait.restart(); }
    function hide(): void { wait.stop(); on = false; }
    Timer { id: wait; interval: 450; onTriggered: root.on = true }
    LazyLoader {
        active: root.on && Panels.current === "" && !Custom.on
        PanelWindow {
            screen: root.bar.screen
            color: "transparent"
            WlrLayershell.namespace: "waddle-tip"
            WlrLayershell.layer: WlrLayer.Overlay
            exclusiveZone: 0
            anchors { left: true; top: !root.bar.atBottom; bottom: root.bar.atBottom }
            margins { left: Math.max(4, Math.min(root.bar.width - width - 4, root.cx - width / 2)); top: 4; bottom: 4 }
            implicitWidth: lbl.implicitWidth + th.px(22); implicitHeight: lbl.implicitHeight + th.px(14)
            mask: Region {}
            TipSlab {
                anchors.fill: parent
                opacity: 0; Component.onCompleted: opacity = 1
                Behavior on opacity { Fade {} }
                Txt { id: lbl; anchors.centerIn: parent; text: root.text; size: 12; textFormat: Text.PlainText; elide: Text.ElideNone }
            }
        }
    }
}

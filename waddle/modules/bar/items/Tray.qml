import QtQuick
import Quickshell
import Quickshell.Widgets
import Quickshell.Services.SystemTray
import qs.config
import qs.services
import qs.widgets
import qs.modules.bar
BarItem {
    id: it
    clickable: false; sidePad: 4; spacing: th.px(2)
    shownInBar: rep.count > 0
    Repeater {
        id: rep
        model: SystemTray.items
        Item {
            id: ti
            required property var modelData
            width: th.px(26); height: parent.height
            scale: 0; Component.onCompleted: scale = 1
            Behavior on scale { enabled: Motion.moves; Anim { duration: Motion.slow } }
            function menu(): void { TrayMenuState.toggle(modelData, ti, it.bar); }
            Rectangle { anchors.centerIn: parent; width: th.px(26); height: width; radius: th.corner("trayIcon", th.px(8), height); color: ma.containsMouse ? th.cardHover : "transparent"; Behavior on color { CFade {} } }
            IconImage {
                anchors.centerIn: parent; implicitSize: th.px(18)
                // some apps send "name?path=/dir": the icon lies in that folder, not in the theme
                source: { const s = ti.modelData.icon; const m = s.match(/^image:\/\/icon\/(.+)\?path=(.+)$/); return m ? `file://${m[2]}/${m[1].split("/").pop()}` : s; }
                scale: ma.containsMouse && Motion.moves ? 1.15 : 1; Behavior on scale { enabled: Motion.moves; Anim {} }
            }
            Rectangle { visible: ti.modelData.status === Status.NeedsAttention; width: th.px(7); height: width; radius: th.corner("marks", width / 2, width); color: th.bad; x: parent.width - width - 2; y: th.px(8) }
            MouseArea {
                id: ma
                anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor
                acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton
                onEntered: it.bar?.tip.show(ti, ti.modelData.tooltipTitle || ti.modelData.title || ti.modelData.id)
                onExited: it.bar?.tip.hide()
                onClicked: m => {
                    it.bar?.tip.hide();
                    if (m.button === Qt.MiddleButton) ti.modelData.secondaryActivate();
                    else if (m.button === Qt.RightButton || ti.modelData.onlyMenu) { if (ti.modelData.hasMenu) ti.menu(); }
                    else ti.modelData.activate();
                }
                onWheel: w => ti.modelData.scroll(w.angleDelta.y / 120, false)
            }
        }
    }
}

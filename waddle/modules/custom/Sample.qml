import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.bar
import qs.modules.lock
import qs.modules.notifications
// Things that only show up for a moment, held still so they can be styled
PanelWindow {
    id: win
    readonly property string s: Custom.surface
    readonly property QtObject th: Skins.of(s)
    screen: Panels.screen
    color: "transparent"
    WlrLayershell.namespace: "waddle-sample"
    WlrLayershell.layer: WlrLayer.Top
    WlrLayershell.keyboardFocus: WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors { left: true; right: true; top: true; bottom: true }
    readonly property real x0: Custom.right ? 0 : Custom.room
    readonly property real w0: width - Custom.room
    mask: Region { item: box }
    Item {
        id: box
        readonly property string skinId: win.s
        width: ld.width; height: ld.height
        x: Math.round(win.x0 + (win.w0 - width) / 2); y: Math.round((win.height - height) / 2)
        scale: Motion.moves ? 0.9 : 1; Component.onCompleted: scale = 1; Behavior on scale { Anim { duration: Motion.slow } }
        Loader { id: ld; sourceComponent: ({ popup: popup, osd: osd, menu: menu, tooltip: tip, lock: lock })[win.s] ?? null }
        Picker { search: box }
    }
    Component {
        id: popup
        Column {
            spacing: th.px(10); width: th.px(Config.o.notifications.width)
            Card { width: parent.width; glass: true; popup: true; entry: ({ app: "Tux", appIcon: "", summary: "This is a notification", body: "Give it the colours, edge and glow you like.", image: "", urgency: 1, time: Date.now(), n: null, actions: [], critical: false, canReply: false }) }
            Card { width: parent.width; glass: true; popup: true; entry: ({ app: "Kernel", appIcon: "", summary: "And this one is urgent", body: "Urgent ones keep a red edge.", image: "", urgency: 2, time: Date.now(), n: null, actions: [], critical: true, canReply: false }) }
        }
    }
    Component {
        id: osd
        Item {
            width: th.px(300); height: th.px(58)
            Glass { anchors.fill: parent; radius: th.corner("osd", 999, Math.min(width, height)) }
            Icon { x: th.px(18); height: parent.height; icon: "volume_up"; size: 24; fill: true; color: th.accent }
            Rectangle { x: th.px(58); y: (parent.height - height) / 2; width: parent.width - th.px(130); height: th.px(10); radius: th.corner("osdBar", th.px(5), height); color: th.cardPress; Rectangle { width: parent.width * 0.6; height: parent.height; radius: parent.radius; color: th.accent } }
            Txt { anchors { right: parent.right; rightMargin: th.px(20); verticalCenter: parent.verticalCenter; verticalCenterOffset: 1 } text: "60%"; display: true; size: 22 }
        }
    }
    Component {
        id: menu
        Glass {
            width: th.px(250); height: mc.implicitHeight + th.px(12); radius: th.corner("menu", th.radiusM, 0)
            Column {
                id: mc; x: th.px(6); y: th.px(6); width: parent.width - x * 2; spacing: 1
                Repeater { model: [["wallpaper", "Change wallpaper"], ["brush", "Customise everything"], ["terminal", "Terminal"], ["arrow_forward", "And so on"]]; Tap { id: mt; required property var modelData; flat: true; width: mc.width; height: th.px(34); radius: th.corner("row", th.radiusS, height); Icon { x: th.px(10); height: parent.height; icon: mt.modelData[0]; size: 18; color: th.sub } Txt { x: th.px(38); height: parent.height; text: mt.modelData[1] } } }
            }
        }
    }
    Component { id: tip; TipSlab { width: tl.implicitWidth + th.px(22); height: tl.implicitHeight + th.px(14); Txt { id: tl; anchors.centerIn: parent; text: "Battery 82%, 3 h left"; size: 12; elide: Text.ElideNone } } }
    Component {
        id: lock
        Item {
            readonly property real k: Math.min(0.8, (win.w0 - 60) / win.width)
            width: win.width * k; height: win.height * k
            ClippingRectangle { width: win.width; height: win.height; scale: parent.k; transformOrigin: Item.TopLeft; radius: 24; color: "black"; LockFace { anchors.fill: parent; enabled: false; screen: win.screen } }
        }
    }
}

import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.widgets
// Popup stack on the focused screen. The window goes away when the last popup does.
LazyLoader {
    id: root
    readonly property QtObject th: Skins.of("popup")
    readonly property bool wanted: Notifs.stack.length > 0
    property bool linger: false
    onWantedChanged: { if (!wanted) { linger = true; off.restart(); } }
    active: wanted || linger
    property Timer off: Timer { interval: Motion.slow + 120; onTriggered: root.linger = false }
    PanelWindow {
        id: win
        readonly property var o: Config.o.notifications
        readonly property var pos: o.position.split("-")
        readonly property bool low: pos[0] === "bottom"
        readonly property int side: pos[1] === "left" ? -1 : pos[1] === "right" ? 1 : 0
        readonly property int pad: th.px(20)
        property ShellScreen place: Hypr.focusedScreen
        Component.onCompleted: { const s = Hypr.focusedScreen; place = s; }
        screen: place
        color: "transparent"
        WlrLayershell.namespace: "waddle-notifications"
        WlrLayershell.layer: WlrLayer.Overlay
        WlrLayershell.keyboardFocus: Notifs.stack.some(e => e.canReply) ? WlrKeyboardFocus.OnDemand : WlrKeyboardFocus.None
        exclusiveZone: 0
        anchors { top: !low; bottom: low; left: side < 0; right: side > 0 }
        margins { top: th.gap - pad; bottom: th.gap - pad; left: th.gap - pad; right: th.gap - pad }
        implicitWidth: th.px(o.width) + pad * 2
        // Room for the whole stack is reserved in steps, so the surface is not resized on every frame
        implicitHeight: Math.min((screen?.height ?? 900) - th.px(80), Math.max(1, Math.ceil((list.contentHeight + pad * 2 + 20) / 120) * 120))
        mask: Region { item: catcher }
        Item { id: catcher; x: list.x; width: list.width; y: win.low ? parent.height - win.pad - height : win.pad; height: Math.min(list.height, list.contentHeight) }
        ListView {
            id: list
            x: win.pad; y: win.pad; width: win.width - win.pad * 2; height: win.height - win.pad * 2
            spacing: th.px(10); interactive: false; clip: false
            verticalLayoutDirection: win.low ? ListView.BottomToTop : ListView.TopToBottom
            model: ScriptModel { values: [...Notifs.stack] }
            add: Transition { ParallelAnimation { Fade { property: "opacity"; from: 0; to: 1; duration: Motion.normal } Anim { property: "x"; from: Motion.moves ? (win.side || 0) * th.px(120) : 0; to: 0; duration: Motion.enter } Anim { property: "scale"; from: Motion.moves ? 0.85 : 1; to: 1; duration: Motion.enter } } }
            remove: Transition { ParallelAnimation { Fade { property: "opacity"; to: 0; duration: Motion.exit } Fade { property: "x"; to: Motion.moves ? (win.side || 0) * th.px(160) : 0; duration: Motion.exit } } }
            displaced: Transition { Anim { properties: "y"; duration: Motion.slow } Fade { property: "opacity"; to: 1 } Fade { property: "scale"; to: 1 } }
            delegate: Card {
                id: c
                required property var modelData
                entry: modelData
                popup: true
                width: list.width
                onGone: Notifs.remove(modelData)
                readonly property real life: {
                    const t = modelData.n?.expireTimeout ?? -1;
                    if (modelData.critical && win.o.criticalStay) return 0;
                    return t > 0 ? Math.max(2, Math.min(30, t > 200 ? t / 1000 : t)) : win.o.timeout;
                }
                HoverHandler { id: hh }
                property real left_: 1
                NumberAnimation {
                    id: run
                    target: c; property: "left_"; from: 1; to: 0; duration: Math.max(1, c.life * 1000); running: c.life > 0
                    paused: running && hh.hovered
                    onFinished: { if (c.modelData.n?.transient) Notifs.remove(c.modelData); else Notifs.hide(c.modelData); }
                }
                Rectangle {
                    visible: win.o.progress && c.life > 0
                    readonly property real inset: th.corner("popup", th.radius, parent.height); x: inset; y: parent.height - th.px(5); height: th.px(2); radius: th.corner("marks", 1, height)
                    width: (parent.width - inset * 2) * Math.round(c.left_ * 60) / 60
                    color: th.accent; opacity: 0.7
                }
            }
        }
    }
}

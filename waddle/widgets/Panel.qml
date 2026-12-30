import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Wayland
import qs.config
import qs.services
// A frosted panel hanging off the bar. The window only covers the panel, so blur and redraw stay cheap.
PanelWindow {
    id: win
    required property string name
    readonly property QtObject th: Skins.of(name)
    readonly property string place: th.s.place ?? ""     // where customise mode puts it
    property string align: "center"     // where it goes when opened by a key: left | center | right
    property bool floating: false       // centred on the screen instead of hanging off the bar
    readonly property bool floats: place ? place === "middle" : floating
    readonly property string side: place && place !== "middle" ? place : align
    readonly property real anchorX: place ? -1 : Panels.anchorX
    property real boxWidth: th.px(380)
    property real boxHeight: th.px(400)          // may change while open, up to maxHeight
    property real maxHeight: boxHeight
    property bool grabKeys: true
    property bool grab: true              // a click elsewhere closes it
    property bool plain: false          // no glass box
    property alias focusItem: focusRoot
    default property alias inner: holder.data
    readonly property bool wanted: Panels.current === name
    property bool shown: false
    readonly property bool atBottom: Config.o.bar.position === "bottom"
    readonly property int pad: th.px(26)
    readonly property real room: (screen?.height ?? 900) - th.px(Config.o.bar.height) - th.gap * 3
    readonly property real limit: Math.min(maxHeight, room)
    readonly property real corner: th.corner(name, th.corner("panel", th.radius, 0), 0)
    signal opened()

    screen: Panels.screen
    color: "transparent"
    WlrLayershell.namespace: "waddle-panel"
    WlrLayershell.layer: Custom.on ? WlrLayer.Top : WlrLayer.Overlay
    WlrLayershell.keyboardFocus: !wanted || Custom.on ? WlrKeyboardFocus.None : grabKeys ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.OnDemand
    exclusionMode: floats ? ExclusionMode.Ignore : ExclusionMode.Normal
    exclusiveZone: 0
    visible: wanted || t > 0.001

    readonly property real wide: Math.min((screen?.width ?? 1920) - th.gap * 2, boxWidth * (th.s.width ?? 1))
    // The editor needs its own strip of the screen, so a panel moves over, and shrinks if it still doesn't fit
    readonly property real fit: Custom.on ? Math.min(1, ((screen?.width ?? 1920) - Custom.room - th.gap * 2) / wide, ((screen?.height ?? 1080) - th.gap * 4 - th.px(Config.o.bar.height)) / Math.max(1, limit)) : 1
    readonly property real goalX: {
        const sw = screen?.width ?? 1920, w = wide * fit, gap = th.gap, lo = gap + (Custom.on && !Custom.right ? Custom.room : 0), hi = sw - w - gap - (Custom.on && Custom.right ? Custom.room : 0);
        const x = anchorX >= 0 && !floats ? anchorX - w / 2 : floats ? (sw - w) / 2 : side === "left" ? gap : side === "right" ? sw - w - gap : (sw - w) / 2;
        return Math.round(Math.max(lo, Math.min(hi, x)));
    }
    anchors { left: true; top: floats || !atBottom; bottom: !floats && atBottom }
    margins {
        left: goalX - pad
        top: floats ? Math.round(((screen?.height ?? 900) - limit) * 0.42) - pad : th.gap - pad
        bottom: th.gap - pad
    }
    implicitWidth: wide + pad * 2
    implicitHeight: limit + pad * 2
    mask: Region { item: win.shown ? box : null }

    onBackingWindowVisibleChanged: if (backingWindowVisible) Qt.callLater(() => { shown = Qt.binding(() => win.wanted); focusRoot.forceActiveFocus(); win.opened(); })
    property real t: shown ? 1 : 0
    Behavior on t {
        NumberAnimation {
            duration: Math.max(1, win.shown ? Motion.enter : Motion.exit)
            easing.type: win.shown ? Motion.type : Easing.InQuad
            easing.overshoot: 1.1
        }
    }
    readonly property string entrance: Motion.moves ? th.s.entrance ?? Config.o.motion.entrance : "fade"

    HyprlandFocusGrab {
        active: Hypr.present && win.shown && win.grab && !Custom.on
        windows: [win, ...Panels.barWindows]
        onCleared: if (win.wanted) Panels.close()
    }

    FocusScope {
        id: focusRoot
        anchors.fill: parent
        focus: true
        Keys.onEscapePressed: Panels.close()
        Item {
            id: box
            x: win.pad
            y: win.atBottom && !win.floats ? parent.height - height - win.pad : win.pad
            width: win.wide
            height: Math.min(win.limit, win.boxHeight) * (win.entrance === "unfold" ? Math.max(0.05, Math.min(1.05, win.t)) : 1)
            Behavior on height { enabled: Motion.moves && win.shown && win.t > 0.99; Anim { duration: Motion.normal; easing.type: Easing.OutCubic } }
            opacity: Math.max(0, Math.min(1, win.t * 1.6))
            clip: win.entrance === "unfold"
            readonly property real dir: win.floats ? 0.6 : win.atBottom ? 1 : -1
            transform: [
                Scale { xScale: win.fit; yScale: win.fit },
                Scale {
                    origin.x: win.anchorX >= 0 && !win.floats ? Math.max(0, Math.min(box.width, win.anchorX - win.goalX)) : box.width / 2
                    origin.y: win.floats ? box.height / 2 : win.atBottom ? box.height : 0
                    xScale: win.entrance === "pop" ? 0.82 + 0.18 * win.t : 1
                    yScale: xScale
                },
                Translate { y: (1 - win.t) * box.dir * (win.entrance === "slide" ? th.px(70) : win.entrance === "pop" ? th.px(18) : 0) }
            ]
            Glass { anchors.fill: parent; visible: !win.plain; radius: win.corner }
            readonly property string skinId: win.name
            Item { id: holder; anchors.fill: parent }
            Picker { search: box }
        }
    }
}

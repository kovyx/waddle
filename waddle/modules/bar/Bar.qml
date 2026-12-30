import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.widgets

PanelWindow {
    id: bar
    required property var modelData
    screen: modelData
    readonly property QtObject th: Skins.of("bar")
    readonly property var o: Config.o.bar
    readonly property int spill: Math.ceil(Math.min(26, th.px(th.look.glow ?? 0)))      // room for a glow, clicks fall through it
    readonly property bool atBottom: o.position === "bottom"
    readonly property bool docked: o.layout === "docked"
    readonly property int thick: th.px(o.height)
    readonly property int margin: docked ? 0 : th.gap
    readonly property var monitor: Hypr.monitorFor(screen)
    property alias tip: tip
    color: "transparent"
    WlrLayershell.namespace: "waddle-bar"
    WlrLayershell.layer: WlrLayer.Top
    anchors { left: true; right: true; top: !atBottom; bottom: atBottom }
    implicitHeight: thick + margin + spill
    exclusiveZone: o.autohide && !Custom.on ? 0 : thick + margin
    Component.onCompleted: Panels.barWindows = [...Panels.barWindows, bar]
    Component.onDestruction: Panels.barWindows = Panels.barWindows.filter(w => w !== bar)

    // --- autohide: slides away and leaves a two pixel strip to touch
    readonly property bool out: !o.autohide || Custom.on || hover.hovered || linger.running || (Panels.current !== "" && Panels.screen === screen)
    Timer { id: linger; interval: 500 }
    HoverHandler { id: hover; onHoveredChanged: if (!hovered) linger.restart() }
    property real slide: 0
    Component { id: none; Item {} }
    mask: Region { x: 0; y: bar.atBottom ? (bar.out ? bar.spill : bar.height - 2) : 0; width: bar.width; height: bar.out ? bar.thick + bar.margin : 2 }

    Item {
        id: stage
        readonly property string skinId: "bar"
        x: bar.margin; width: parent.width - bar.margin * 2
        height: bar.thick
        readonly property real home: bar.atBottom ? bar.spill : bar.margin
        property real shift: bar.out && started ? 0 : (bar.atBottom ? 1 : -1) * (bar.thick + bar.margin)
        property bool started: false
        Component.onCompleted: Qt.callLater(() => started = true)
        Behavior on shift { enabled: Motion.moves; Anim { duration: Motion.enter } }
        y: home + shift
        opacity: Motion.moves || bar.out ? 1 : 0

        // One slab behind everything for "floating" and "docked"
        Glass { anchors.fill: parent; visible: bar.o.layout !== "islands"; radius: th.corner("bar", bar.docked && !th.ownRad ? 0 : th.radius, height) }
        MouseArea { anchors.fill: parent; onClicked: Panels.close() }

        readonly property var island: Config.o.island.enabled ? living.item : null
        readonly property real core: island ? island.homeWidth : mid.width
        Island { id: mid; zone: "bar.center"; bar: bar; ids: Config.list(bar.o.center).filter(i => !stage.island || !["clock", "media", "lyrics", "timer"].includes(i)); room: stage.island ? stage.width * 0.2 : stage.width * 0.5; x: Math.round(stage.island ? (stage.width + stage.core) / 2 + th.gap : (stage.width - width) / 2) }
        Island { zone: "bar.left"; bar: bar; ids: Config.list(bar.o.left); room: (stage.width - stage.core) / 2 - th.gap; x: 0 }
        Island { zone: "bar.right"; bar: bar; ids: Config.list(bar.o.right); room: (stage.width - stage.core) / 2 - th.gap - (stage.island ? mid.width : 0); x: stage.width - width }
        Picker { search: stage }
    }
    BarTip { id: tip; bar: bar }
    LazyLoader { id: living; active: Config.o.island.enabled; Living { bar: tip.bar; shift: stage.shift } }
}

import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.widgets
import qs.modules.bar.live
// The living island in the middle of the bar. One shape that turns into whatever matters right now.
PanelWindow {
    id: win
    readonly property QtObject th: Skins.of("island")
    readonly property bool styled: Skins.slab("island")        // then black or glass no longer decides
    required property var bar
    property real shift: 0                      // follows the bar when it hides
    readonly property var host: bar
    screen: host.screen
    readonly property var o: Config.o.island
    readonly property bool mine: Config.o.bar.screens === "first" || !Hypr.present || Hypr.focusedScreen === screen
    color: "transparent"
    WlrLayershell.namespace: "waddle-island"
    WlrLayershell.layer: flash ? WlrLayer.Overlay : WlrLayer.Top     // news shows over full-screen windows, the clock does not
    exclusionMode: ExclusionMode.Ignore
    anchors { top: !host.atBottom; bottom: host.atBottom }
    implicitWidth: th.px(660); implicitHeight: th.px(330)
    mask: Region { item: cap }

    // --- colours: always readable on black, whatever the theme
    readonly property bool black: o.style === "black" && !styled
    readonly property color ground: black ? "#060608" : Qt.alpha(th.bg, styled ? th.glassAlpha : Math.max(0.6, th.glassAlpha))
    readonly property color ink: black ? "#ffffff" : th.text
    readonly property color soft: black ? "#a8ffffff" : th.sub
    readonly property color tone: black ? glow(th.accent) : th.accent
    readonly property color tone2: black ? glow(th.accent2) : th.accent2
    function glow(c: color): color { return Qt.hsla(Math.max(0, c.hslHue), c.hslSaturation, Math.max(0.72, c.hslLightness), 1); }

    // --- what to show
    readonly property bool osd: mine && o.osd && Osd.visible
    readonly property var note: mine && Notifs.inIsland ? Notifs.popups.find(e => !e.canReply) ?? null : null
    property bool plug: false
    property bool song: false
    property bool pinned: false
    property bool peek: false
    readonly property bool open: (peek || pinned) && Panels.current === "" && !Custom.on
    readonly property bool flash: osd || !!note || plug
    readonly property string mode: osd ? "osd" : note ? "note" : open ? (fresh ? "player" : "day") : plug ? "plug" : song && Media.active ? "song" : "home"
    readonly property real homeWidth: p_home.item?.implicitWidth ?? th.px(120)
    readonly property int thick: host.thick
    readonly property real homeRadius: th.corner("island", host.docked ? th.px(13) : th.corner("bar", th.radius, 0), 0)

    Connections {
        target: Power
        function onChargingChanged() { if (Power.charging && win.o.charging) { win.plug = true; unplug.restart(); } else win.plug = false; }
    }
    Timer { id: unplug; interval: 3200; onTriggered: win.plug = false }
    Connections {
        target: Media
        function onTitleChanged() { if (Media.active && Media.playing && win.o.song && Media.player?.trackTitle) { win.song = true; sung.restart(); } }
    }
    Timer { id: sung; interval: 3600; onTriggered: win.song = false }
    Timer { id: inT; interval: 170; onTriggered: win.peek = true }
    Timer { id: outT; interval: 320; onTriggered: { win.peek = false; win.pinned = false; } }
    readonly property string busy: Panels.current
    onBusyChanged: if (busy) { peek = false; pinned = false; }
    readonly property bool dances: Media.playing && Media.active
    onDancesChanged: { watch(); if (dances) { fresh = true; stale.stop(); } else stale.restart(); }
    property bool fresh: Media.active && Media.playing      // a song that has been paused for a while makes room for the day
    Timer { id: stale; interval: Media.active ? 45000 : 1; onTriggered: win.fresh = false }
    property bool _watch: false
    function watch(): void { const w = dances && o.bars; if (w !== _watch) { _watch = w; Viz.watchers += w ? 1 : -1; } }
    Component.onCompleted: { Lyrics.watchers++; watch(); }
    Component.onDestruction: { Lyrics.watchers--; if (_watch) Viz.watchers--; }

    // --- the shape
    Item {
        id: cap
        readonly property string skinId: "island"
        readonly property var page: ({ home: p_home, song: p_song, osd: p_osd, note: p_note, plug: p_plug, player: p_player, day: p_day })[win.mode].item
        readonly property real wantW: Math.min(win.width - th.px(40), page?.implicitWidth ?? win.homeWidth)
        readonly property real wantH: Math.max(win.thick, page?.implicitHeight ?? win.thick)
        property real w: wantW
        property real h: wantH
        Behavior on w { enabled: Motion.moves; SpringAnimation { spring: 4.2 * Motion.k2; damping: 0.36; epsilon: 0.4 } }
        Behavior on h { enabled: Motion.moves; SpringAnimation { spring: 4.2 * Motion.k2; damping: 0.36; epsilon: 0.4 } }
        readonly property real away: win.flash || win.open ? 0 : win.shift
        width: Math.round(w); height: Math.max(win.thick, Math.round(h)); x: Math.round((win.width - width) / 2)
        y: (win.host.atBottom ? win.height - height - win.host.margin : win.host.margin) + away
        property real r: Math.min(height / 2, win.homeRadius + Math.min(1, (height - win.thick) / th.px(60)) * th.px(14))

        Loader { active: win.styled && !win.host.docked; anchors.fill: parent; sourceComponent: Glass { radius: cap.r } }
        Rectangle { visible: !win.host.docked && !win.styled; anchors.fill: parent; radius: cap.r; color: win.ground; border.width: th.edge; border.color: win.black ? "#24ffffff" : th.outline; Behavior on color { CFade {} } }
        Shape {     // docked: hangs from the edge of the screen like a notch
            id: notch
            visible: win.host.docked; anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
            readonly property real e: th.px(9)
            transform: Scale { origin.y: cap.height / 2; yScale: win.host.atBottom ? -1 : 1 }
            ShapePath {
                strokeWidth: -1; fillColor: win.ground
                startX: -notch.e; startY: 0
                PathArc { x: 0; y: notch.e; radiusX: notch.e; radiusY: notch.e }
                PathLine { x: 0; y: cap.height - cap.r }
                PathArc { x: cap.r; y: cap.height; radiusX: cap.r; radiusY: cap.r; direction: PathArc.Counterclockwise }
                PathLine { x: cap.width - cap.r; y: cap.height }
                PathArc { x: cap.width; y: cap.height - cap.r; radiusX: cap.r; radiusY: cap.r; direction: PathArc.Counterclockwise }
                PathLine { x: cap.width; y: notch.e }
                PathArc { x: cap.width + notch.e; y: 0; radiusX: notch.e; radiusY: notch.e }
            }
        }
        // breathes with the bass
        Rectangle { visible: win._watch && win.mode === "home" && Motion.moves; anchors { fill: parent; margins: 1 } radius: cap.r; color: win.tone; opacity: Math.min(0.2, Viz.bass * 0.22) }

        Picker { search: cap }
        HoverHandler {
            id: hov
            onHoveredChanged: { if (hovered) { outT.stop(); if (win.o.hover && win.mode !== "osd") inT.restart(); } else { inT.stop(); outT.restart(); } }
        }
        MouseArea {
            anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton; cursorShape: Qt.PointingHandCursor
            property real acc: 0
            onClicked: m => {
                if (win.note) { if (m.button === Qt.LeftButton) Notifs.activate(win.note); else Notifs.remove(win.note); return; }
                if (m.button === Qt.MiddleButton) Media.toggle();
                else if (m.button === Qt.RightButton) Panels.toggle("calendar", -1, win.screen);
                else if (!win.open) { win.pinned = true; }
                else Panels.toggle(win.mode === "player" ? "media" : "calendar", -1, win.screen);
            }
            onWheel: w => { acc += w.angleDelta.y; if (Math.abs(acc) >= 60) { Audio.step(acc > 0 ? 1 : -1); acc = 0; } }
        }
        Item {
            id: inside
            anchors.fill: parent; clip: true
            component Page: Loader {
                id: pg
                required property string k
                property bool keep: false
                readonly property bool on: win.mode === k
                active: on || keep || opacity > 0.01
                anchors.horizontalCenter: parent.horizontalCenter
                y: win.host.atBottom ? parent.height - height : 0
                opacity: on ? 1 : 0; visible: opacity > 0.01; enabled: on
                scale: on || !Motion.moves ? 1 : 0.86
                Behavior on opacity { NumberAnimation { duration: pg.on ? Motion.normal : Motion.fast; easing.type: Easing.OutQuad } }
                Behavior on scale { enabled: Motion.moves; Anim { duration: Motion.enter } }
                onLoaded: { item.isl = win; }
            }
            Page { id: p_home; k: "home"; keep: true; sourceComponent: LHome {} }
            Page { id: p_song; k: "song"; sourceComponent: LSong {} }
            Page { id: p_osd; k: "osd"; sourceComponent: LOsd {} }
            Page { id: p_note; k: "note"; sourceComponent: LNote {} }
            Page { id: p_plug; k: "plug"; sourceComponent: LPlug {} }
            Page { id: p_player; k: "player"; sourceComponent: LPlayer {} }
            Page { id: p_day; k: "day"; sourceComponent: LDay {} }
        }
    }
}

import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.config
import qs.services
import qs.modules.desktop
// Desktop background with a transition. The old picture is let go once the new one covers it.
PanelWindow {
    id: win
    required property var modelData
    screen: modelData
    color: th.bg
    WlrLayershell.namespace: "waddle-wallpaper"
    WlrLayershell.layer: WlrLayer.Background
    exclusionMode: ExclusionMode.Ignore
    anchors { left: true; right: true; top: true; bottom: true }
    mask: Region {}
    readonly property string wanted: Wall.pathFor(modelData.name)
    readonly property bool live: Wall.isLive(wanted)
    readonly property bool video: Wall.isVideo(wanted)
    readonly property string picture: Wall.still(wanted)
    onPictureChanged: if (picture && ("file://" + picture) != base.source) next.source = "file://" + picture
    Component.onCompleted: base.source = picture ? "file://" + picture : ""
    // things that move are paused while a window covers the whole screen
    readonly property bool seen: !(Hypr.monitorFor(modelData)?.activeWorkspace?.hasFullscreen ?? false) && !Lock.locked && !Modes.game
    readonly property var o: Config.o.wallpaper
    readonly property int ws: Math.max(1, Hypr.monitorFor(modelData)?.activeWorkspace?.id ?? 1)
    readonly property bool slides: o.parallax && Motion.moves && Hypr.present
    readonly property string sky: { const s = Config.o.effects.sky; return s === "auto" ? (Weather.ready ? Weather.sky : season) : s === "weather" ? Weather.sky : s; }
    readonly property string season: { const m = Clock.now.getMonth(); return m === 11 || m < 2 ? "snow" : m < 5 ? "petals" : m < 8 ? "fireflies" : "rain"; }
    readonly property size full: Qt.size(Math.round(width * devicePixelRatio), Math.round(height * devicePixelRatio))
    component Pic: Image { width: win.width; height: win.height; fillMode: Image.PreserveAspectCrop; asynchronous: true; cache: false; sourceSize: win.full.width > 1 ? win.full : Qt.size(1920, 1080); retainWhileLoading: true }

    Item {
    id: stage
    width: win.width; height: win.height
    property real breathe: 0
    SequentialAnimation on breathe { running: win.o.drift && Motion.moves && win.seen; loops: Animation.Infinite; NumberAnimation { to: 1; duration: 38000; easing.type: Easing.InOutSine } NumberAnimation { to: 0; duration: 38000; easing.type: Easing.InOutSine } }
    property real way: win.slides ? Math.max(-1, Math.min(1, (win.ws - 3) / 3)) : 0
    Behavior on way { NumberAnimation { duration: Math.max(1, Motion.slow * 2.2); easing.type: Easing.OutCubic } }
    transform: [
        Scale { origin.x: win.width / 2; origin.y: win.height / 2; xScale: 1 + (win.slides ? 0.05 : 0) + stage.breathe * 0.055; yScale: xScale },
        Translate { x: -stage.way * win.width * 0.022 }
    ]
    Pic { id: base }
    ClippingRectangle {
        id: hole
        readonly property string kind: Motion.moves ? Config.o.wallpaper.transition : Config.o.wallpaper.transition === "none" || !Motion.on ? "none" : "fade"
        property real t: 0
        visible: next.source != "" && t > 0
        color: "transparent"
        readonly property real reach: Math.hypot(win.width, win.height) * t
        readonly property real cx: win.width / 2
        readonly property real cy: win.height
        x: kind === "splash" ? cx - reach : kind === "slide" ? win.width * (1 - t) : 0
        y: kind === "splash" ? cy - reach : 0
        width: kind === "splash" ? reach * 2 : win.width
        height: kind === "splash" ? reach * 2 : win.height
        radius: kind === "splash" ? reach : 0
        opacity: kind === "fade" ? t : 1
        Pic {
            id: next
            x: -hole.x; y: -hole.y
            onStatusChanged: {
                if (status === Image.Ready && source != "") { hole.t = 0; go.restart(); }
                else if (status === Image.Error) { console.warn("wallpaper could not be loaded:", source); source = ""; }
            }
        }
    }
    // By address, not by type: without Qt Multimedia only video wallpapers are missing, not the whole shell
    Loader { anchors.fill: parent; active: win.video; source: Qt.resolvedUrl("desktop/Movie.qml"); onLoaded: { item.file = Qt.binding(() => win.wanted); item.running = Qt.binding(() => win.seen); } }
    Loader { anchors.fill: parent; active: win.live; sourceComponent: Component { Fx { kind: "live-" + win.wanted.slice(5); running: win.seen; opacity: 0; Component.onCompleted: opacity = 1; Behavior on opacity { NumberAnimation { duration: 900 } } } } }
    }
    ShaderEffectSource { id: shot; anchors.fill: parent; sourceItem: win.sky === "glass" ? stage : null; visible: false; live: true }
    Repeater {
        model: win.sky === "off" ? [] : [win.sky]
        Fx { required property string modelData; anchors.fill: parent; kind: modelData; src: modelData === "glass" ? shot : null; amount: Config.o.effects.amount; running: win.seen; opacity: 0; Component.onCompleted: opacity = 1; Behavior on opacity { NumberAnimation { duration: 1200 } } }
    }
    NumberAnimation {
        id: go
        target: hole; property: "t"; from: 0.001; to: 1; easing.type: Easing.InOutCubic
        duration: hole.kind === "none" ? 1 : Math.max(1, Config.o.wallpaper.duration * (Motion.on ? 1 / Math.max(0.25, Config.o.motion.speed) : 0))
        onFinished: base.source = next.source
    }
    Connections { target: base; function onStatusChanged() { if (base.status === Image.Ready && hole.t >= 1 && next.source == base.source) { hole.t = 0; next.source = ""; } } }
}

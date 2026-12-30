import QtQuick
import Quickshell
import Quickshell.Wayland
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
// Wallpapers as a row of slanted cards over a full-size preview of the one you are looking at
Overlay {
    id: win
    name: "wallpaper"
    dim: 1; clickCloses: false
    WlrLayershell.namespace: "waddle-carousel"
    property string target: ""
    property string only: ""             // "" | still | moving
    readonly property string current: target ? Wall.pathFor(target) : Wall.main
    readonly property var hits: { const q = find.text.trim().toLowerCase(); return Wall.files.filter(f => { const m = Wall.isLive(f) || Wall.isVideo(f); return (only === "" || (only === "moving") === m) && (!q || (Wall.nameOf(f) + (m ? " live moving" : "")).toLowerCase().includes(q)); }); }
    property int index: 0
    property real pos: index
    Behavior on pos { enabled: Motion.moves && win.settled; SpringAnimation { spring: 3.4 * Motion.k2; damping: 0.42; epsilon: 0.002 } }
    property bool settled: false
    readonly property string picked: hits[index] ?? ""
    readonly property real slant: 0.13
    readonly property real cardH: Math.min(th.px(430), height * 0.5)
    readonly property real bigW: cardH * 1.42
    readonly property real smallW: cardH * 0.33
    readonly property real gapW: th.px(12)
    readonly property real fx: Math.max(0, t)
    function go(d: int): void { if (hits.length) index = Math.max(0, Math.min(hits.length - 1, index + d)); }
    function use(): void { if (!picked) return; Wall.set(picked, target); done.restart(); mark.restart(); }
    function home(): void { settled = false; index = Math.max(0, hits.indexOf(current)); pos = Qt.binding(() => win.index); Qt.callLater(() => settled = true); }
    onHitsChanged: if (find.text || only) index = Math.min(index, Math.max(0, hits.length - 1)); else home()
    onOpened: { find.input.forceActiveFocus(); home(); }
    Component.onCompleted: Wall.scan()
    Timer { id: done; interval: Math.max(260, Motion.slow); onTriggered: Panels.close() }

    // --- the full-size preview
    Item {
        anchors.fill: parent; opacity: win.fx
        Image { id: a; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize.width: win.width; cache: false }
        Image { id: b; anchors.fill: parent; fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize.width: win.width; cache: false; opacity: 0; onStatusChanged: if (status === Image.Ready) swap.restart()
            scale: 1 + (1 - opacity) * 0.06 }
        SequentialAnimation { id: swap; Fade { target: b; property: "opacity"; from: 0; to: 1; duration: Math.max(1, Motion.slow) } ScriptAction { script: { a.source = b.source; } } PauseAnimation { duration: 180 } ScriptAction { script: { b.opacity = 0; b.source = ""; } } }
        Timer { id: later; interval: 190; onTriggered: { const s = Wall.still(win.picked); if (s && "file://" + s != a.source) { swap.stop(); b.opacity = 0; b.source = "file://" + s; } } }
        Loader { anchors.fill: parent; active: Wall.isLive(win.picked) && !later.running; sourceComponent: Component { Fx { kind: "live-" + win.picked.slice(5); opacity: 0; Component.onCompleted: opacity = 1; Behavior on opacity { Fade { duration: 500 } } } } }
        Rectangle { anchors.fill: parent; gradient: Gradient { GradientStop { position: 0; color: "#a6000000" } GradientStop { position: 0.3; color: "#40000000" } GradientStop { position: 0.62; color: "#4d000000" } GradientStop { position: 1; color: "#d9000000" } } }
    }
    onPickedChanged: later.restart()

    // --- the cards
    MouseArea { anchors.fill: parent; property real acc: 0; onClicked: Panels.close(); onWheel: w => { acc += w.angleDelta.y + w.angleDelta.x; if (Math.abs(acc) >= 60) { win.go(acc > 0 ? -1 : 1); acc = 0; } } }
    Item {
        id: row
        width: parent.width; height: win.cardH; y: (parent.height - height) * 0.47
        Repeater {
            model: win.hits.length
            Item {
                id: c
                required property int index
                readonly property real d: index - win.pos
                readonly property real ad: Math.abs(d)
                readonly property bool near: ad < 9
                readonly property real near1: Math.max(0, 1 - ad)              // 1 in the middle, 0 from the next one on
                readonly property string file: win.hits[index] ?? ""
                readonly property bool on: file === win.current
                width: win.smallW + (win.bigW - win.smallW) * near1; height: row.height * (0.8 + 0.2 * near1)
                x: row.width / 2 - width / 2 + Math.sign(d) * (Math.min(1, ad) * ((win.bigW + win.smallW) / 2 + win.gapW) + Math.max(0, ad - 1) * (win.smallW + win.gapW))
                readonly property real rise: Motion.moves ? Math.max(0, 1 - Math.max(0, win.t * 1.9 - ad * 0.12)) : 0
                y: (row.height - height) / 2 + rise * th.px(260) * (index % 2 ? 1 : -1)
                visible: near && x < row.width && x + width > 0
                opacity: Math.min(1, win.fx * 1.6 - ad * 0.07) * (1 - Math.max(0, ad - 3) * 0.12)
                z: -ad
                transform: Matrix4x4 { matrix: Qt.matrix4x4(1, -win.slant, 0, win.slant * c.height / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                Loader {
                    active: c.near; anchors.fill: parent
                    sourceComponent: Item {
                        ClippingRectangle {
                            anchors.fill: parent; radius: th.corner("wallThumb", th.radiusM, width); color: "#55101018"
                            border.width: c.on ? 3 : 2; border.color: c.on ? th.accent : Qt.alpha("#ffffff", 0.18 + 0.6 * c.near1); contentUnderBorder: true
                            Image {
                                readonly property real over: win.slant * parent.height
                                width: win.bigW + over; height: parent.height; x: (parent.width - width) / 2 - c.d * th.px(14)
                                source: Wall.still(c.file) ? "file://" + Wall.still(c.file) : ""; asynchronous: true; cache: false; fillMode: Image.PreserveAspectCrop; sourceSize.height: Math.round(win.cardH * 1.1)
                                opacity: status === Image.Ready ? 1 : 0; Behavior on opacity { Fade { duration: Motion.normal } }
                                transform: Matrix4x4 { matrix: Qt.matrix4x4(1, win.slant, 0, -win.slant * c.height / 2, 0, 1, 0, 0, 0, 0, 1, 0, 0, 0, 0, 1) }
                            }
                            Rectangle { anchors.fill: parent; color: "#000000"; opacity: cm.containsMouse ? 0.08 : 0.42 * (1 - c.near1); Behavior on opacity { Fade {} } }
                            Icon { visible: Wall.isLive(c.file) || Wall.isVideo(c.file); x: th.px(14); y: th.px(12); icon: Wall.isLive(c.file) ? "animation" : "movie"; size: 22; fill: true; color: "#ffffff" }
                            Rectangle { visible: c.on; x: parent.width - width - th.px(14); y: th.px(12); width: th.px(28); height: width; radius: width / 2; color: th.accent; Icon { anchors.centerIn: parent; icon: "check"; size: 19; color: th.accentInk } }
                        }
                        MouseArea { id: cm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { if (c.index === win.index) win.use(); else win.index = c.index; } }
                    }
                }
            }
        }
        SequentialAnimation { id: mark; ParallelAnimation { Fade { target: tick; property: "opacity"; from: 0; to: 1; duration: 90 } Anim { target: tick; property: "scale"; from: 0.3; to: 1; duration: Motion.enter } } }
        Rectangle { id: tick; opacity: 0; anchors.centerIn: parent; width: th.px(110); height: width; radius: width / 2; color: th.accent; Icon { anchors.centerIn: parent; icon: "check"; size: 74; color: th.accentInk } }
    }
    Empty { visible: Wall.scanned && win.hits.length === 0; width: th.px(360); anchors.centerIn: parent; title: "No pictures"; body: find.text ? "Nothing is called that" : "Looked in " + Config.o.wallpaper.folder }

    // --- top: search and switches
    component Chip: Rectangle {
        id: ch
        property string i: ""
        property string t: ""
        property bool on: false
        signal hit()
        height: th.px(42); width: cr.implicitWidth + th.px(t ? 30 : 22); radius: th.corner("chip", height / 2, height)
        color: on ? th.accent : Qt.alpha("#ffffff", cm2.containsMouse ? 0.26 : 0.14); Behavior on color { CFade {} }
        scale: cm2.pressed && Motion.moves ? 0.92 : 1; Behavior on scale { enabled: Motion.moves; Anim {} }
        Row { id: cr; anchors.centerIn: parent; spacing: th.px(7); Icon { visible: ch.i !== ""; icon: ch.i; size: 20; fill: ch.on; color: ch.on ? th.accentInk : "#ffffff"; anchors.verticalCenter: parent.verticalCenter } Txt { visible: ch.t !== ""; text: ch.t; size: 13; font.weight: Font.DemiBold; color: ch.on ? th.accentInk : "#ffffff"; anchors.verticalCenter: parent.verticalCenter } }
        MouseArea { id: cm2; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: ch.hit() }
    }
    Row {
        anchors.horizontalCenter: parent.horizontalCenter; y: th.px(34) - (1 - win.fx) * th.px(80); spacing: th.px(8); opacity: win.fx
        Chip { t: "All"; on: win.only === ""; onHit: win.only = "" }
        Chip { t: "Pictures"; on: win.only === "still"; onHit: win.only = "still" }
        Chip { t: "Moving"; on: win.only === "moving"; onHit: win.only = "moving" }
        Rectangle {
            width: th.px(270); height: th.px(42); radius: th.corner("field", height / 2, height); color: Qt.alpha("#ffffff", 0.14); border.width: 1; border.color: Qt.alpha("#ffffff", find.input.activeFocus ? 0.5 : 0.15)
            Field {
                id: find
                anchors.fill: parent; color: "transparent"; border.width: 0; icon: "search"; placeholder: "Just type"; hintColor: "#b3ffffff"; iconColor: "#b3ffffff"; input.color: "#ffffff"
                onAccepted: win.use()
                Keys.priority: Keys.BeforeItem
                Keys.onPressed: e => {
                    if (e.key === Qt.Key_Right || e.key === Qt.Key_Down || e.key === Qt.Key_Tab) win.go(1); else if (e.key === Qt.Key_Left || e.key === Qt.Key_Up || e.key === Qt.Key_Backtab) win.go(-1);
                    else if (e.key === Qt.Key_PageDown) win.go(6); else if (e.key === Qt.Key_PageUp) win.go(-6); else return;
                    e.accepted = true;
                }
            }
        }
        Repeater { model: Quickshell.screens.length > 1 ? ["", ...Quickshell.screens.map(s => s.name)] : []; Chip { required property string modelData; t: modelData || "Every screen"; on: win.target === modelData; onHit: win.target = modelData } }
        Chip { i: "shuffle"; onHit: if (win.hits.length) win.index = Math.floor(Math.random() * win.hits.length) }
        Chip { i: th.dark ? "dark_mode" : "light_mode"; onHit: Config.set("appearance.mode", th.dark ? "light" : "dark") }
        Chip { i: "grid_view"; onHit: { Panels.close(); Config.set("wallpaper.picker", "grid"); Qt.callLater(() => Panels.open("wallpaper")); } }
        Chip { i: "close"; onHit: Panels.close() }
    }
    // --- bottom: name and the colours it gives you
    ColorQuantizer { id: quant; source: { const s = later.running ? "" : Wall.still(win.picked); return s ? "file://" + s : ""; } depth: 3; rescaleSize: 64 }
    Column {
        anchors.horizontalCenter: parent.horizontalCenter; y: parent.height - height - th.px(38) + (1 - win.fx) * th.px(90); spacing: th.px(8); opacity: win.fx
        Txt { anchors.horizontalCenter: parent.horizontalCenter; text: Wall.nameOf(win.picked).replace(/\.[a-z0-9]+$/i, "").replace(/[-_]+/g, " "); display: true; size: 54; color: "#ffffff"; width: Math.min(implicitWidth, win.width * 0.8) }
        Row {
            anchors.horizontalCenter: parent.horizontalCenter; spacing: th.px(8)
            Repeater { model: quant.colors; Rectangle { id: sw; required property color modelData; required property int index; width: th.px(26); height: width; radius: th.corner("swatch", width / 2, width); color: modelData; border.width: 1; border.color: "#40ffffff"; scale: 0; Component.onCompleted: sa.start(); SequentialAnimation { id: sa; PauseAnimation { duration: sw.index * 35 * Motion.k } Anim { target: sw; property: "scale"; to: 1; duration: Motion.enter } } } }
        }
        Txt { anchors.horizontalCenter: parent.horizontalCenter; text: win.hits.length ? (win.index + 1) + " of " + win.hits.length + "   ·   " + (win.picked === win.current ? "On your desktop" : "Enter to use it") : ""; size: 13; color: "#ccffffff" }
    }
}

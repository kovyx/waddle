import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.login
// The lock screen, in the style of the login screen: a poster clock, one glass card, your song and its lyrics.
// If this file ever fails to load, LockScreen falls back to LockPlain, so you can always get in.
Item {
    id: v
    property var screen
    readonly property var o: Config.o.lock
    readonly property bool centre: o.style === "centre"
    property bool shown: false
    property string photo: ""       // ~/.face or the login picture, if there is one
    Process { running: true; command: ["sh", "-c", 'for f in "$@"; do [ -r "$f" ] && { printf "file://%s" "$f"; exit; }; done', "sh", Config.o.login.avatar ? Config.expand(Config.o.login.avatar) : "", Quickshell.env("HOME") + "/.face"]; stdout: StdioCollector { onStreamFinished: v.photo = text } }
    readonly property bool leaving: Lock.opening
    readonly property bool here: shown && !leaving
    property real mx: 0
    property real my: 0
    Behavior on mx { enabled: Motion.moves; NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
    Behavior on my { enabled: Motion.moves; NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
    readonly property bool sway: Motion.moves
    readonly property bool music: o.showMedia && Media.active
    Component.onCompleted: { Qt.callLater(() => shown = true); Hypr.refreshKeyboard(); if (music) hear(1); field.input.forceActiveFocus(); }
    Component.onDestruction: hear(0)
    property int _ears: 0
    function hear(n: int): void { if (n === _ears) return; Lyrics.watchers += n - _ears; Viz.watchers += n - _ears; _ears = n; }
    onMusicChanged: hear(music ? 1 : 0)
    readonly property string hello: { const h = Clock.now.getHours(); return o.greeting || (h < 5 ? "Still up?" : h < 12 ? "Good morning" : h < 18 ? "Good afternoon" : "Good evening"); }

    // --- behind
    Rectangle { anchors.fill: parent; color: th.bg }
    Item {
        anchors.fill: parent; scale: (v.sway ? 1.03 : 1) + (v.leaving && Motion.moves ? 0.14 : 0) + (v.shown || !Motion.moves ? 0 : 0.1)
        Behavior on scale { NumberAnimation { duration: v.leaving ? 420 : 1100; easing.type: v.leaving ? Easing.InCubic : Easing.OutExpo } }
        transform: Translate { x: -v.mx * v.width * 0.008; y: -v.my * v.height * 0.008 }
        Image { id: pic; anchors.fill: parent; source: "file://" + Wall.still(Wall.pathFor(v.screen?.name ?? "")); fillMode: Image.PreserveAspectCrop; asynchronous: true; sourceSize.width: v.width }
        MultiEffect { anchors.fill: parent; source: small; visible: opacity > 0; opacity: v.o.blur ? 1 : 0; blurEnabled: true; blur: 0.42; blurMax: 40; autoPaddingEnabled: false }
    }
    Image { id: small; width: 480; height: 480 * v.height / Math.max(1, v.width); visible: false; source: pic.source; sourceSize.width: 480; fillMode: Image.PreserveAspectCrop; asynchronous: true }
    MultiEffect { id: soft; width: small.width; height: small.height; source: small; visible: false; blurEnabled: true; blur: 0.9; blurMax: 40; autoPaddingEnabled: false; saturation: 0.15; layer.enabled: true }
    Rectangle { anchors.fill: parent; color: th.bg; opacity: th.dark ? 0.28 : 0.3 }
    Rectangle { anchors.fill: parent; visible: !v.centre; gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: Qt.alpha(th.bg, th.dark ? 0.62 : 0.78) } GradientStop { position: 0.62; color: "transparent" } } }
    Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: parent.height * 0.34; gradient: Gradient { GradientStop { position: 0; color: "transparent" } GradientStop { position: 1; color: Qt.alpha(th.bg, 0.62) } } }
    Sky { anchors.fill: parent; kind: v.o.effect }
    HoverHandler { onPointChanged: { v.mx = point.position.x / Math.max(1, v.width) * 2 - 1; v.my = point.position.y / Math.max(1, v.height) * 2 - 1; } }
    TapHandler { onTapped: field.input.forceActiveFocus() }

    // --- clock
    Item {
        anchors.fill: parent; opacity: v.here ? 1 : 0; Behavior on opacity { Fade { duration: v.leaving ? 260 : 700 } }
        transform: Translate { x: v.mx * 9 * (v.sway ? 1 : 0) - (v.leaving && Motion.moves ? th.px(80) : 0); y: v.my * 6 * (v.sway ? 1 : 0); Behavior on x { enabled: v.leaving; NumberAnimation { duration: 380; easing.type: Easing.InCubic } } }
        Item {
            visible: !v.centre
            property real s: v.height * (v.music ? 0.38 : 0.44) / th.scale
            Behavior on s { enabled: Motion.moves; Anim { duration: 700; easing.overshoot: 0.6 } }
            x: v.width * 0.065; y: v.height * (v.music ? 0.4 : 0.5) - s * th.scale * 0.98 + (v.shown || !Motion.moves ? 0 : 60)
            Behavior on y { enabled: Motion.moves; Anim { duration: 900 } }
            Roll { id: hours; text: Clock.time.slice(0, Clock.time.indexOf(":")).padStart(2, "0"); size: parent.s; color: th.text }
            Roll { y: parent.s * th.scale * 0.77; text: Clock.time.split(":")[1] ?? ""; size: parent.s; color: th.accent }
            Column {
                x: hours.width + th.px(28); y: parent.s * th.scale * 1.9 - height; spacing: -th.px(2)
                Txt { text: Qt.formatDate(Clock.now, "dddd"); display: true; size: 48 }
                Txt { text: Qt.formatDate(Clock.now, "d MMMM yyyy"); size: 18; font.weight: Font.DemiBold; color: th.accent }
                Txt { topPadding: th.px(6); visible: Weather.ready && v.o.showWeather; text: Weather.temp + "  " + Weather.text; size: 14; color: th.sub }
            }
        }
        Column {
            visible: v.centre; anchors.horizontalCenter: parent.horizontalCenter; y: v.height * (v.music ? 0.02 : 0.06); spacing: -v.height * 0.035
            Roll { anchors.horizontalCenter: parent.horizontalCenter; text: Clock.time; size: v.height * (v.music ? 0.24 : 0.27) / th.scale }
            Txt { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDate(Clock.now, "dddd, d MMMM"); size: 20; font.weight: Font.Bold; color: th.accent }
        }
    }

    // --- the card
    Frost {
        id: card
        blurred: soft; stage: v; nudge: slide.x + slide.y + x + y
        width: th.px(390); height: list.implicitHeight + th.px(60); radius: th.corner("panel", th.radius * 1.4, height)
        x: v.centre ? (v.width - width) / 2 : v.width - width - v.width * 0.085
        y: v.centre ? (v.music ? song.y - height - th.px(14) : Math.max(v.height * 0.4, (v.height - height) * 0.7)) : (v.height - height) / 2 - (apps.visible ? th.px(30) : 0)
        opacity: v.here ? 1 : 0; Behavior on opacity { Fade { duration: v.leaving ? 220 : 360 } }
        scale: v.leaving && Motion.moves ? 0.9 : 1; Behavior on scale { NumberAnimation { duration: 320; easing.type: Easing.InBack } }
        transform: [
            Translate { id: slide; x: v.shown || !Motion.moves || v.centre ? 0 : th.px(110); y: v.shown || !Motion.moves || !v.centre ? 0 : th.px(80); Behavior on x { Anim { duration: 700 } } Behavior on y { Anim { duration: 700 } } },
            Translate { id: shake }
        ]
        SequentialAnimation { id: no; loops: 2; NumberAnimation { target: shake; property: "x"; to: 13; duration: 50 } NumberAnimation { target: shake; property: "x"; to: -13; duration: 90 } NumberAnimation { target: shake; property: "x"; to: 0; duration: 50 } }
        Column {
            id: list
            anchors { left: parent.left; right: parent.right; margins: th.px(32) } y: th.px(30); spacing: th.px(12)
            Item {
                width: th.px(122); height: width; anchors.horizontalCenter: parent.horizontalCenter
                Repeater {      // the ring beats with the music
                    model: v.music && Viz.active && !Lock.checking ? 48 : 0
                    Item { required property int index; x: parent.width / 2; y: parent.height / 2; rotation: index * 7.5; Rectangle { width: 3; radius: 1.5; height: 3 + th.px(15) * Math.min(1, Viz.bars[Math.floor(Math.abs(parent.index - 23.5) * 1.95)] ?? 0); x: -1.5; y: -th.px(63) - height; color: Qt.tint(th.accent, Qt.alpha(th.accent2, Math.abs(parent.index / 24 - 1))) } }
                }
                Shape {
                    id: ring
                    anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
                    property real sweep: Lock.checking ? 100 : 360; Behavior on sweep { NumberAnimation { duration: 400; easing.type: Easing.InOutCubic } }
                    ShapePath { strokeWidth: th.px(3); strokeColor: Lock.opening ? th.good : Lock.failed ? th.bad : th.accent; Behavior on strokeColor { ColorAnimation { duration: 250 } } fillColor: "transparent"; capStyle: ShapePath.RoundCap; PathAngleArc { centerX: ring.width / 2; centerY: ring.height / 2; radiusX: ring.width / 2 - 3; radiusY: radiusX; startAngle: -90; sweepAngle: ring.sweep } }
                    RotationAnimation on rotation { running: Lock.checking; from: 0; to: 360; duration: 900; loops: Animation.Infinite; onRunningChanged: if (!running) ring.rotation = 0 }
                }
                ClippingRectangle {
                    anchors { fill: parent; margins: th.px(9) } radius: width / 2; color: th.accentDim
                    Image { id: face; anchors.fill: parent; source: v.photo; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(256, 256); visible: status === Image.Ready }
                    Tux { id: tux; visible: !face.visible; anchors.centerIn: parent; size: 80; mood: field.text || Lock.checking || Lock.opening ? "awake" : "asleep" }
                }
                Rectangle { anchors { right: parent.right; bottom: parent.bottom } width: th.px(36); height: width; radius: width / 2; color: th.good; scale: Lock.opening ? 1 : 0; visible: scale > 0; Behavior on scale { NumberAnimation { duration: 260; easing.type: Easing.OutBack; easing.overshoot: 2.5 } } Icon { anchors.centerIn: parent; icon: "lock_open"; fill: true; size: 21; color: th.bg } }
            }
            Column {
                width: parent.width
                Txt { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: Quickshell.env("USER") ?? ""; display: true; size: 40 }
                Txt { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: v.hello; size: 14; color: th.sub }
            }
            Secret {
                id: field
                width: parent.width; bad: Lock.failed; busy: Lock.checking || Lock.opening; go: "Unlock"
                onAccepted: t => { Lock.submit(t); field.text = ""; }
                onEdited: if (text && Lock.failed) { Lock.failed = false; Lock.message = ""; }
                input.Keys.onEscapePressed: field.text = ""
            }
            Txt { width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; maximumLineCount: 3; size: 13; font.weight: Font.DemiBold; visible: text !== ""; color: Lock.failed ? th.bad : field.caps || Hypr.capsLock ? th.warn : th.sub; text: Lock.message || (field.caps || Hypr.capsLock ? "Caps Lock is on" : "") }
        }
        Connections { target: Lock; function onRejected() { field.text = ""; if (Motion.moves) no.restart(); tux.shake(); field.input.forceActiveFocus(); } }
    }
    // which apps called while you were away, never what they said
    Row {
        id: apps
        visible: v.o.showNotifications && Notifs.count > 0
        anchors.horizontalCenter: card.horizontalCenter; y: card.y + card.height + th.px(16); spacing: th.px(8); opacity: v.here ? 1 : 0; Behavior on opacity { Fade { duration: 300 } }
        Repeater {
            model: apps.visible ? Notifs.groups.slice(0, 5) : []
            Frost { id: ap; required property var modelData; blurred: soft; stage: v; nudge: apps.x + apps.y + x; width: ar.implicitWidth + th.px(22); height: th.px(44); radius: th.corner("lockMedia", height / 2, height)
                Row { id: ar; anchors.centerIn: parent; spacing: th.px(8); AppIcon { size: 24; icon: ap.modelData.items[0]?.appIcon ?? ""; name: ap.modelData.app } Txt { anchors.verticalCenter: parent.verticalCenter; text: ap.modelData.items.length; size: 14; font.weight: Font.Bold } } }
        }
    }

    // --- your song
    Frost {
        id: song
        visible: opacity > 0; opacity: v.music && v.here ? 1 : 0; Behavior on opacity { Fade { duration: 400 } }
        blurred: soft; stage: v; nudge: sm.y
        x: v.centre ? (v.width - width) / 2 : v.width * 0.065; y: v.height - height - th.px(v.centre ? 22 : 34); width: th.px(470); height: th.px(104); radius: th.corner("lockMedia", th.radius * 1.2, height)
        transform: Translate { id: sm; y: v.here || !Motion.moves ? 0 : th.px(70); Behavior on y { Anim { duration: 700 } } }
        Timer { interval: 1000; repeat: true; running: song.visible && Media.playing; onTriggered: Media.player?.positionChanged() }
        ClippingRectangle { anchors.fill: parent; radius: song.radius; color: "transparent"; Bands { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: parent.height * 0.62; opacity: 0.28; live: song.visible } }
        ClippingRectangle { x: th.px(14); y: th.px(14); width: th.px(76); height: width; radius: th.corner("albumArt", th.radiusM, width); color: th.accentDim; Icon { anchors.centerIn: parent; icon: "album"; size: 40; color: th.sub } Image { anchors.fill: parent; source: Media.art; sourceSize: Qt.size(180, 180); fillMode: Image.PreserveAspectCrop; asynchronous: true } }
        Column {
            x: th.px(106); y: th.px(15); width: parent.width - x - th.px(118)
            Txt { width: parent.width; text: Media.title; size: 16; font.weight: Font.Bold }
            Txt { width: parent.width; text: Media.artist; size: 12.5; color: th.sub }
            Txt { width: parent.width; topPadding: th.px(6); visible: Lyrics.synced && Lyrics.index >= 0; text: Lyrics.line || "♪"; size: 13.5; font.italic: true; font.weight: Font.DemiBold; color: th.accent }
        }
        Row { anchors { right: parent.right; rightMargin: th.px(14); verticalCenter: parent.verticalCenter } spacing: th.px(2); IconBtn { size: 46; active: true; fill: true; radius: height / 2; icon: Media.playing ? "pause" : "play_arrow"; onClicked: { Media.toggle(); field.input.forceActiveFocus(); } } IconBtn { size: 42; flat: true; fill: true; icon: "skip_next"; onClicked: { Media.next(); field.input.forceActiveFocus(); } } }
        Rectangle { x: th.px(106); y: parent.height - th.px(13); width: parent.width - x - th.px(24); height: th.px(3); radius: 2; color: Qt.alpha(th.text, 0.15); Rectangle { height: parent.height; radius: 2; width: parent.width * Media.progress; color: th.accent } }
    }

    // --- the small things
    component Pill: Tap {
        id: pill
        property string i: ""
        property string t: ""
        height: th.px(42); width: pr.implicitWidth + th.px(t ? 28 : 22); radius: th.corner("iconButton", height / 2, height); fillColor: Qt.alpha(th.bg, 0.42)
        Row { id: pr; anchors.centerIn: parent; spacing: th.px(8); Icon { icon: pill.i; size: 20; fill: true; anchors.verticalCenter: parent.verticalCenter } Txt { visible: pill.t !== ""; text: pill.t; size: 13; font.weight: Font.Bold; anchors.verticalCenter: parent.verticalCenter } }
    }
    Row {
        anchors { right: parent.right; bottom: parent.bottom; margins: th.px(30) } spacing: th.px(8); opacity: v.here ? 1 : 0; Behavior on opacity { Fade { duration: 400 } }
        Pill { visible: v.centre && v.o.showWeather && Weather.ready; i: Weather.icon; t: Weather.temp }
        Pill { visible: Hypr.layouts.length > 1; i: "keyboard"; t: Hypr.layoutCode; onClicked: { Hypr.nextLayout(); field.input.forceActiveFocus(); } }
        Pill { visible: v.o.showBattery && Power.hasBattery; i: Power.icon; t: Math.round(Power.level * 100) + "%"; onClicked: field.input.forceActiveFocus() }
        Pill { i: "bedtime"; onClicked: { field.input.forceActiveFocus(); Power.suspend(); } }
    }
}

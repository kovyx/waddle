import QtQuick
import QtQuick.Effects
import Quickshell
import qs.config
import qs.services
import qs.widgets
Item {
    id: v
    property var screen
    readonly property var o: Config.o.lock
    property bool shown: false
    property bool wide: height > th.px(620)
    Component.onCompleted: { Qt.callLater(() => shown = true); Hypr.refreshKeyboard(); }

    Image {
        id: pic
        anchors.fill: parent; visible: !v.o.blur; source: "file://" + Wall.still(Wall.pathFor(v.screen?.name ?? "")); fillMode: Image.PreserveAspectCrop; asynchronous: true
        // blurred anyway, so a small copy is enough
        sourceSize.width: v.o.blur ? 640 : v.width
    }
    MultiEffect { anchors.fill: parent; source: pic; visible: v.o.blur && pic.status === Image.Ready; blurEnabled: true; blur: 0.7; blurMax: 40; autoPaddingEnabled: false; scale: Motion.moves && !v.shown ? 1.08 : 1; Behavior on scale { enabled: Motion.moves; Fade { duration: Motion.slow * 2 } } }
    Rectangle { anchors.fill: parent; color: th.bg; opacity: th.dark ? 0.5 : 0.35 }

    Column {
        id: top
        anchors.horizontalCenter: parent.horizontalCenter
        y: v.height * 0.09 - (v.shown || !Motion.moves ? 0 : th.px(50)); opacity: v.shown ? 1 : 0
        Behavior on y { enabled: Motion.moves; Anim { duration: Motion.slow * 1.4 } }
        Behavior on opacity { Fade { duration: Motion.slow } }
        Roll { anchors.horizontalCenter: parent.horizontalCenter; text: Clock.time; size: Math.min(170, v.height / th.scale * 0.24) }
        Txt { anchors.horizontalCenter: parent.horizontalCenter; text: Qt.formatDate(Clock.now, "dddd, d MMMM"); size: 20; font.weight: Font.DemiBold; color: th.accent }
    }
    Column {
        id: mid
        anchors.horizontalCenter: parent.horizontalCenter; spacing: th.px(12)
        y: v.height * 0.5 + (v.shown || !Motion.moves ? 0 : th.px(60)); opacity: v.shown ? 1 : 0
        Behavior on y { enabled: Motion.moves; Anim { duration: Motion.slow * 1.4 } }
        Behavior on opacity { Fade { duration: Motion.slow } }
        Tux { id: tux; visible: Theme.a.penguin; anchors.horizontalCenter: parent.horizontalCenter; size: v.wide ? 112 : 84; mood: field.text || Lock.checking ? "awake" : "asleep" }
        Txt { anchors.horizontalCenter: parent.horizontalCenter; text: v.o.greeting; size: 17; font.weight: Font.DemiBold; visible: text !== "" }
        Item {
            width: th.px(320); height: th.px(50); anchors.horizontalCenter: parent.horizontalCenter
            transform: Translate { id: sh }
            SequentialAnimation { id: nope; loops: 3; NumberAnimation { target: sh; property: "x"; to: 10; duration: 45 } NumberAnimation { target: sh; property: "x"; to: -10; duration: 85 } NumberAnimation { target: sh; property: "x"; to: 0; duration: 45 } }
            Field {
                id: field
                anchors.fill: parent; radius: th.corner("lockField", th.radiusM, height); secret: true; icon: Lock.checking ? "hourglass_top" : "lock"; placeholder: "Password"; color: th.glass; fontSize: 15; focus: true
                border.color: Lock.failed ? th.bad : input.activeFocus ? th.accent : th.outline
                input.readOnly: Lock.checking
                Component.onCompleted: input.forceActiveFocus()
                onAccepted: t => { if (t) { Lock.submit(t); field.text = ""; } }
                onEdited: if (Lock.failed) { Lock.failed = false; Lock.message = ""; }
                Keys.onEscapePressed: field.text = ""
            }
            IconBtn { anchors { right: parent.right; rightMargin: th.px(6); verticalCenter: parent.verticalCenter } size: 38; icon: "arrow_forward"; label: "Unlock"; active: field.text !== ""; opacity: active ? 1 : 0; Behavior on opacity { Fade {} } onClicked: { Lock.submit(field.text); field.text = ""; } }
        }
        Txt { anchors.horizontalCenter: parent.horizontalCenter; height: th.px(20); color: Lock.failed ? th.bad : th.sub; text: Lock.checking ? "Checking" : Lock.message || (Hypr.capsLock ? "Caps Lock is on" : "") }
        Connections { target: Lock; function onRejected() { if (Motion.moves) nope.restart(); tux.shake(); field.input.forceActiveFocus(); } }
    }
    MouseArea { anchors.fill: parent; z: -1; onClicked: field.input.forceActiveFocus() }

    Rectangle {
        visible: v.o.showMedia && Media.active
        anchors { left: parent.left; bottom: parent.bottom; margins: th.px(24) } width: th.px(300); height: th.px(64); radius: th.corner("lockMedia", th.radius, height); color: th.glass; border.width: 1; border.color: th.outline
        Icon { x: th.px(16); anchors.verticalCenter: parent.verticalCenter; icon: "music_note"; color: th.accent; size: 24 }
        Column { x: th.px(52); width: parent.width - x - th.px(92); anchors.verticalCenter: parent.verticalCenter; Txt { width: parent.width; text: Media.title; font.weight: Font.DemiBold } Txt { width: parent.width; text: Media.artist; size: 11.5; color: th.sub } }
        Row { anchors { right: parent.right; rightMargin: th.px(10); verticalCenter: parent.verticalCenter } IconBtn { flat: true; fill: true; icon: Media.playing ? "pause" : "play_arrow"; onClicked: Media.toggle() } IconBtn { flat: true; fill: true; icon: "skip_next"; onClicked: Media.next() } }
    }
    Row {
        anchors { right: parent.right; bottom: parent.bottom; margins: th.px(24) } spacing: th.px(16)
        component Bit: Row { property string i; property string t; spacing: th.px(6); Icon { icon: parent.i; size: 20; fill: true; anchors.verticalCenter: parent.verticalCenter } Txt { text: parent.t; visible: text !== ""; font.weight: Font.DemiBold; anchors.verticalCenter: parent.verticalCenter } }
        Bit { visible: v.o.showNotifications && Notifs.count > 0; i: "notifications"; t: "" + Notifs.count }
        Bit { visible: Hypr.layouts.length > 1; i: "keyboard"; t: Hypr.layoutCode; TapHandler { onTapped: Hypr.nextLayout() } }
        Bit { visible: v.o.showBattery && Power.hasBattery; i: Power.icon; t: Math.round(Power.level * 100) + "%" }
        IconBtn { size: 40; icon: "bedtime"; label: "Sleep"; onClicked: Power.suspend() }
    }
}

import QtQuick
import QtQuick.Effects
import QtQuick.Shapes
import Quickshell
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets

FocusScope {
    id: v
    property var screen
    property bool primary: true
    property real dpr: 1
    readonly property var o: Config.o.login
    readonly property string style: o.layout
    property bool cover: primary && o.cover          // only the clock
    property bool arrived: false                     // the logo has landed
    property bool leaving: false
    property string menu: ""                         // session | wifi | restart | poweroff
    property bool osk: false
    readonly property bool open: primary && arrived && !cover && !leaving
    // pointer position, -1..1, for the parallax
    property real mx: 0
    property real my: 0
    Behavior on mx { enabled: Motion.moves; NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
    Behavior on my { enabled: Motion.moves; NumberAnimation { duration: 700; easing.type: Easing.OutCubic } }
    readonly property real sway: o.parallax && Motion.moves ? 1 : 0
    readonly property string hello: { const h = Clock.now.getHours(); return o.greeting || (h < 5 ? "Still up?" : h < 12 ? "Good morning" : h < 18 ? "Good afternoon" : "Good evening"); }

    function wake(text: string): void {
        rest.restart();
        if (!primary || leaving) return;
        if (cover) { cover = false; if (text && text >= " ") secret.input.insert(secret.input.length, text); }
        secret.input.forceActiveFocus();
    }
    Component.onCompleted: { Hypr.refreshKeyboard(); Greeter.shown(); start.start(); if (!cover) secret.input.forceActiveFocus(); else forceActiveFocus(); }
    Timer { id: rest; interval: 60000; running: v.primary; onTriggered: if (v.o.cover && !secret.text && Greeter.phase === "idle" && !v.osk) { v.menu = ""; v.cover = true; v.forceActiveFocus(); } }
    Keys.onPressed: e => {
        if (e.key === Qt.Key_Escape) {
            if (menu) menu = ""; else if (secret.text) secret.text = ""; else if (Greeter.phase === "asking") Greeter.cancel(); else if (!cover && o.cover) { cover = true; forceActiveFocus(); } else if (Greeter.demo) Qt.quit();
            e.accepted = true; return;
        }
        if (e.key === Qt.Key_F1) { cover = false; menu = menu === "session" ? "" : "session"; e.accepted = true; return; }
        if (cover) { wake([Qt.Key_Return, Qt.Key_Enter, Qt.Key_Space].includes(e.key) ? "" : e.text); e.accepted = true; }
    }

    // --- background --------------------------------------------------------------------------
    Item {
        id: back
        anchors.fill: parent
        Image {
            id: pic
            width: parent.width; height: parent.height; source: "file://" + Wall.still(Wall.pathFor(v.screen?.name ?? "")); fillMode: Image.PreserveAspectCrop; asynchronous: false; sourceSize.width: v.width * v.dpr
            property real zoom: v.o.drift && Motion.moves ? 1.05 : v.o.parallax ? 1.03 : 1
            scale: zoom + (v.leaving && Motion.moves ? 0.08 : 0)
            Behavior on scale { enabled: v.leaving; NumberAnimation { duration: 900; easing.type: Easing.InCubic } }
            SequentialAnimation on zoom { running: v.o.drift && Motion.moves && !v.leaving; loops: Animation.Infinite; NumberAnimation { to: 1.11; duration: 40000; easing.type: Easing.InOutSine } NumberAnimation { to: 1.05; duration: 40000; easing.type: Easing.InOutSine } }
            x: -v.mx * 10 * v.sway; y: -v.my * 8 * v.sway
        }
    }
    Image { id: small; width: 480; height: 480 * v.height / Math.max(1, v.width); visible: false; source: pic.source; sourceSize.width: 480; fillMode: Image.PreserveAspectCrop }
    MultiEffect { id: soft; width: small.width; height: small.height; source: small; visible: false; blurEnabled: true; blur: v.o.blur / 100; blurMax: 40; autoPaddingEnabled: false; saturation: 0.15; layer.enabled: true }
    Rectangle { anchors.fill: parent; color: th.bg; opacity: v.o.dim / 100 + (v.open ? 0.08 : 0); Behavior on opacity { Fade { duration: 500 } } }
    Rectangle { anchors.fill: parent; gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: Qt.alpha(th.bg, v.style === "poster" ? (th.dark ? 0.62 : 0.4) : 0.2) } GradientStop { position: 0.6; color: "transparent" } } }
    Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: parent.height * 0.3; gradient: Gradient { GradientStop { position: 0; color: "transparent" } GradientStop { position: 1; color: Qt.alpha(th.bg, 0.6) } } }
    Sky { anchors.fill: parent; kind: v.o.effect }

    HoverHandler { onPointChanged: { v.mx = point.position.x / v.width * 2 - 1; v.my = point.position.y / v.height * 2 - 1; if (!v.cover) rest.restart(); } }
    TapHandler { onTapped: { if (v.menu) v.menu = ""; else v.wake(""); } }

    // --- clock -------------------------------------------------------------------------------
    Item {
        id: clock
        anchors.fill: parent
        readonly property bool stacked: v.style === "poster"
        opacity: v.arrived && !v.leaving && !v.osk ? 1 : 0      // makes room for the keyboard
        scale: v.leaving && Motion.moves ? 1.12 : 1
        Behavior on opacity { Fade { duration: 600 } }
        Behavior on scale { NumberAnimation { duration: 700; easing.type: Easing.InCubic } }
        transform: Translate { x: v.mx * 9 * v.sway; y: v.my * 6 * v.sway }
        readonly property string hh: Qt.formatTime(Clock.now, Config.o.clock.use24h ? "HH" : "hh ap").slice(0, 2)
        readonly property string mm: Qt.formatTime(Clock.now, "mm")

        Item {      // poster: hours on top of minutes, as tall as the screen allows
            visible: clock.stacked
            readonly property real s: v.height * 0.46 / th.scale
            x: v.width * 0.065; y: v.height * 0.5 - s * th.scale * 0.98 + (v.arrived || !Motion.moves ? 0 : 40)
            Behavior on y { enabled: Motion.moves; Anim { duration: 900 } }
            Roll { id: hours; text: clock.hh; size: parent.s; color: th.text }
            Roll { y: parent.s * th.scale * 0.77; text: clock.mm; size: parent.s; color: th.accent }
            Column {
                x: Math.max(hours.width, v.height * 0.36) + th.px(26); y: parent.s * th.scale * 1.36; spacing: -th.px(2)
                Txt { text: Qt.formatDate(Clock.now, "dddd"); display: true; size: 50 }
                Txt { text: Qt.formatDate(Clock.now, "d MMMM yyyy"); size: 19; font.weight: Font.DemiBold; color: th.accent }
                Txt { topPadding: th.px(8); text: v.hello; size: 15; color: th.sub }
            }
        }
        Column {    // centre and side: one line
            visible: !clock.stacked
            anchors.horizontalCenter: v.style === "centre" ? parent.horizontalCenter : undefined
            x: v.width * 0.065
            y: v.style === "centre" ? v.height * (v.cover ? 0.25 : 0.07) : v.height - th.px(104) - height
            Behavior on y { enabled: Motion.moves; Anim { duration: 700 } }
            Roll { anchors.horizontalCenter: v.style === "centre" ? parent.horizontalCenter : undefined; text: Clock.time; size: v.height * 0.27 / th.scale; color: th.text }
            Row {
                anchors.horizontalCenter: v.style === "centre" ? parent.horizontalCenter : undefined; spacing: th.px(10)
                Txt { text: Qt.formatDate(Clock.now, "dddd"); size: 21; font.weight: Font.Bold; color: th.accent }
                Txt { text: Qt.formatDate(Clock.now, "d MMMM"); size: 21; font.weight: Font.DemiBold }
            }
        }
    }

    // --- the card ----------------------------------------------------------------------------
    Frost {
        id: card
        blurred: soft; stage: v; nudge: slide.x + slide.y + card.x
        readonly property bool side: v.style === "side"
        width: th.px(side ? 440 : 400); height: side ? v.height : list.implicitHeight + th.px(64)
        radius: side ? 0 : th.corner("panel", th.radius * 1.4, height)
        x: side ? v.width - width : v.style === "centre" ? (v.width - width) / 2 : v.width - width - v.width * 0.085
        readonly property real homeY: v.style === "centre" ? Math.max(v.height * 0.42, (v.height - height) * 0.72) : (v.height - height) / 2
        y: side ? 0 : v.osk ? Math.max(th.px(14), Math.min(homeY, board.y - height - th.px(14))) : homeY
        Behavior on y { enabled: Motion.moves && v.arrived; Anim { duration: 420 } }
        Behavior on height { enabled: Motion.moves; Anim { duration: 260; easing.overshoot: 0.6 } }
        opacity: v.open ? 1 : 0; visible: opacity > 0; enabled: v.open
        Behavior on opacity { Fade { duration: v.leaving ? 260 : 320 } }
        transform: [
            Translate { id: slide; x: v.open || !Motion.moves ? 0 : v.style === "centre" ? 0 : th.px(90); y: v.open || !Motion.moves || v.style !== "centre" ? 0 : th.px(70); Behavior on x { Anim { duration: 620 } } Behavior on y { Anim { duration: 620 } } },
            Translate { id: shake }
        ]
        SequentialAnimation { id: no; loops: 2; NumberAnimation { target: shake; property: "x"; to: 13; duration: 50 } NumberAnimation { target: shake; property: "x"; to: -13; duration: 90 } NumberAnimation { target: shake; property: "x"; to: 0; duration: 60 } }
        TapHandler { onTapped: { v.menu = ""; secret.input.forceActiveFocus(); } }

        Column {
            id: list
            anchors { left: parent.left; right: parent.right; margins: th.px(card.side ? 46 : 34) }
            y: card.side ? (parent.height - implicitHeight) / 2 : th.px(34)
            spacing: th.px(14)

            Item {      // face, with a ring that spins while the password is checked
                width: th.px(118); height: width; anchors.horizontalCenter: parent.horizontalCenter
                readonly property bool ok: Greeter.phase === "done"
                Shape {
                    id: ring
                    anchors.fill: parent; preferredRendererType: Shape.CurveRenderer
                    property real sweep: parent.ok ? 360 : Greeter.phase === "checking" ? 100 : 360
                    Behavior on sweep { NumberAnimation { duration: 400; easing.type: Easing.InOutCubic } }
                    ShapePath { strokeWidth: th.px(3); strokeColor: ring.parent.ok ? th.good : Greeter.failed ? th.bad : th.accent; Behavior on strokeColor { ColorAnimation { duration: 250 } } fillColor: "transparent"; capStyle: ShapePath.RoundCap; PathAngleArc { centerX: ring.width / 2; centerY: ring.height / 2; radiusX: ring.width / 2 - 2; radiusY: radiusX; startAngle: -90; sweepAngle: ring.sweep } }
                    RotationAnimation on rotation { running: Greeter.phase === "checking"; from: 0; to: 360; duration: 900; loops: Animation.Infinite }
                }
                ClippingRectangle {
                    anchors { fill: parent; margins: th.px(8) } radius: width / 2; color: th.accentDim
                    Image { id: face; anchors.fill: parent; source: Greeter.user?.face ? "file://" + Greeter.user.face : ""; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(256, 256); visible: status === Image.Ready }
                    Tux { visible: !face.visible && Theme.a.penguin; anchors.centerIn: parent; size: 78; mood: secret.text || Greeter.phase !== "idle" ? "awake" : "asleep" }
                    Txt { visible: !face.visible && !Theme.a.penguin; anchors.centerIn: parent; text: (Greeter.user?.full ?? "?")[0].toUpperCase(); display: true; size: 60 }
                }
                Rectangle {
                    anchors { right: parent.right; bottom: parent.bottom } width: th.px(34); height: width; radius: width / 2; color: th.good; scale: parent.ok ? 1 : 0; visible: scale > 0
                    Behavior on scale { NumberAnimation { duration: 320; easing.type: Easing.OutBack; easing.overshoot: 2.5 } }
                    Icon { anchors.centerIn: parent; icon: "check"; size: 22; color: th.bg }
                }
            }
            Column {
                width: parent.width; spacing: th.px(2)
                Txt { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: Greeter.user?.full ?? ""; display: true; size: 40 }
                Txt { width: parent.width; horizontalAlignment: Text.AlignHCenter; visible: v.style !== "poster"; text: v.hello; size: 14; color: th.sub }
            }
            Row {       // other people on this computer
                visible: Greeter.users.length > 1; anchors.horizontalCenter: parent.horizontalCenter; spacing: th.px(8)
                Repeater { model: Greeter.users; Tap { required property var modelData; required property int index; width: th.px(40); height: width; radius: width / 2; active: index === Greeter.userIndex; Txt { anchors.centerIn: parent; text: modelData.full[0].toUpperCase(); font.weight: Font.Bold; color: parent.parent.active ? th.accentInk : th.text } onClicked: { Greeter.pickUser(index); secret.text = ""; secret.input.forceActiveFocus(); } } }
            }
            Secret {
                id: secret
                width: parent.width; bad: Greeter.failed; busy: Greeter.phase === "checking" || Greeter.phase === "done"; plain: Greeter.phase === "asking" && Greeter.echo; hint: Greeter.phase === "asking" ? "Answer" : "Password"
                onAccepted: t => { Greeter.submit(t); if (Greeter.phase === "checking") hold.restart(); }
                onEdited: { if (text) { Greeter.failed = false; if (Greeter.phase === "idle") Greeter.message = ""; } rest.restart(); }
            }
            Txt {
                width: parent.width; horizontalAlignment: Text.AlignHCenter; wrapMode: Text.WordWrap; maximumLineCount: 3; size: 13; font.weight: Font.DemiBold
                color: Greeter.failed ? th.bad : secret.caps ? th.warn : th.sub
                text: Greeter.message || (secret.caps ? "Caps Lock is on" : Greeter.phase === "done" ? "Welcome back" : ""); visible: text !== ""
            }
            Tap {       // what to log in to
                id: pick
                anchors.horizontalCenter: parent.horizontalCenter; width: chip.implicitWidth + th.px(32); height: th.px(38); radius: th.corner("chip", 999, height)
                active: false; onClicked: { v.menu = v.menu === "session" ? "" : "session"; }
                Row { id: chip; anchors.centerIn: parent; spacing: th.px(8); Icon { icon: Greeter.session?.icon ?? ""; size: 18; fill: true; color: th.accent; anchors.verticalCenter: parent.verticalCenter } Txt { text: Greeter.session?.name ?? ""; font.weight: Font.DemiBold; anchors.verticalCenter: parent.verticalCenter } Icon { icon: "expand_more"; size: 18; color: th.sub; rotation: v.menu === "session" ? 180 : 0; Behavior on rotation { Anim {} } anchors.verticalCenter: parent.verticalCenter } }
            }
        }
    }
    Timer { id: hold; interval: 250; onTriggered: if (Greeter.phase !== "asking") secret.input.text = "" }
    Connections {
        target: Greeter
        enabled: v.primary
        function onRejected() { secret.text = ""; secret.reveal = false; if (Motion.moves) no.restart(); secret.input.forceActiveFocus(); }
        function onAccepted() { v.menu = ""; v.osk = false; bye.start(); }
    }

    // --- bottom bar --------------------------------------------------------------------------
    component Pill: Tap {
        id: pill
        property string i: ""
        property string t: ""
        height: th.px(42); width: pr.implicitWidth + th.px(t ? 28 : 22); radius: th.corner("iconButton", 999, height); fillColor: Qt.alpha(th.bg, 0.42)
        Row { id: pr; anchors.centerIn: parent; spacing: th.px(8); Icon { visible: pill.i !== ""; icon: pill.i; size: 20; fill: true; color: pill.active ? th.accentInk : th.text; anchors.verticalCenter: parent.verticalCenter } Txt { visible: pill.t !== ""; text: pill.t; font.weight: Font.DemiBold; color: pill.active ? th.accentInk : th.text; anchors.verticalCenter: parent.verticalCenter } }
    }
    Item {
        id: bar
        visible: v.primary
        anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: th.px(28) } height: th.px(42)
        opacity: v.arrived && !v.leaving ? 1 : 0
        Behavior on opacity { Fade { duration: 500 } }
        transform: Translate { y: v.arrived && !v.leaving || !Motion.moves ? 0 : th.px(60); Behavior on y { Anim { duration: 700 } } }
        Row {
            id: leftBar
            spacing: th.px(8)
            Pill { id: wifiPill; visible: v.o.showWifi && Net.available && !!(Net.wifi || Net.wired); i: Net.icon; t: Net.label; onClicked: v.menu = v.menu === "wifi" ? "" : "wifi" }
            Pill { visible: v.o.showBattery && Power.hasBattery; i: Power.icon; t: Math.round(Power.level * 100) + "%"; squish: false; cursorShape: Qt.ArrowCursor }
            Rectangle {
                visible: v.o.showBrightness && Brightness.available; width: th.px(172); height: th.px(42); radius: th.corner("iconButton", 999, height); color: Qt.alpha(th.bg, 0.42)
                Icon { x: th.px(12); anchors.verticalCenter: parent.verticalCenter; icon: Brightness.icon; size: 20; fill: true }
                Slide { x: th.px(42); width: th.px(116); anchors.verticalCenter: parent.verticalCenter; from: 0.05; value: Brightness.value; onMoved: x => Brightness.set(x) }
            }
            Pill { visible: Hypr.layouts.length > 1; i: "language"; t: Hypr.layoutCode; onClicked: { Hypr.nextLayout(); secret.input.forceActiveFocus(); } }
            Pill { visible: v.o.showKeyboard; i: "keyboard"; active: v.osk; onClicked: { v.cover = false; v.osk = !v.osk; secret.input.forceActiveFocus(); } }
        }
        Row {
            anchors.right: v.style === "side" ? undefined : parent.right; x: v.style === "side" ? leftBar.width + th.px(24) : 0
            spacing: th.px(8)
            Pill { i: th.dark ? "light_mode" : "contrast"; onClicked: { Config.o.appearance.mode = th.dark ? "light" : "dark"; } }
            Pill { visible: v.o.showPower; i: "bedtime"; onClicked: Greeter.power("suspend") }
            Pill { visible: v.o.showPower; i: "restart_alt"; active: v.menu === "restart"; onClicked: v.menu = v.menu === "restart" ? "" : "restart" }
            Pill { visible: v.o.showPower; i: "power_settings_new"; active: v.menu === "poweroff"; onClicked: v.menu = v.menu === "poweroff" ? "" : "poweroff" }
        }
        Rectangle {     // hint on the cover
            x: Math.max((parent.width - width) / 2, leftBar.width + th.px(8)); width: hint.implicitWidth + th.px(36); height: parent.height; radius: th.corner("chip", 999, height); color: "transparent"
            visible: opacity > 0; opacity: v.cover && v.arrived && v.style !== "side" ? 1 : 0; Behavior on opacity { Fade { duration: 400 } }
            Row { id: hint; anchors.centerIn: parent; spacing: th.px(8); Icon { icon: "keyboard"; size: 20; color: th.sub } Txt { text: "Just start typing"; size: 15; font.weight: Font.DemiBold; color: th.sub; anchors.verticalCenter: parent.verticalCenter } }
            SequentialAnimation on scale { running: v.cover && Motion.moves; loops: Animation.Infinite; NumberAnimation { to: 1.05; duration: 1400; easing.type: Easing.InOutSine } NumberAnimation { to: 1; duration: 1400; easing.type: Easing.InOutSine } }
        }
    }

    // --- popovers ----------------------------------------------------------------------------
    component Pop_: Frost {
        id: pp
        property string which: ""
        property string head: ""
        default property alias items: col.data
        blurred: soft; stage: v; tint: th.dark ? 0.62 : 0.66; nudge: rise.y
        width: th.px(320); height: col.implicitHeight + th.px(24); radius: th.corner("menu", th.radius, 0)
        readonly property bool up: v.menu === which && !v.leaving
        opacity: up ? 1 : 0; visible: opacity > 0; enabled: up
        scale: up || !Motion.moves ? 1 : 0.92; transformOrigin: Item.Bottom
        Behavior on opacity { Fade {} }
        Behavior on scale { Anim {} }
        transform: Translate { id: rise; y: pp.up || !Motion.moves ? 0 : th.px(18); Behavior on y { Anim {} } }
        TapHandler {}
        Column { id: col; x: th.px(12); y: th.px(12); width: parent.width - th.px(24); spacing: th.px(4); Txt { text: pp.head; visible: text !== ""; size: 13; font.weight: Font.Bold; color: th.accent; leftPadding: th.px(8); height: th.px(28) } }
    }
    component Line: Tap {
        id: ln
        property string i: ""
        property string t: ""
        property string sub: ""
        property bool on: false
        width: parent?.width ?? 0; height: th.px(50); fillColor: on ? Qt.alpha(th.accent, 0.22) : "transparent"; radius: th.corner("row", th.radiusM, height)
        Icon { x: th.px(12); anchors.verticalCenter: parent.verticalCenter; icon: ln.i; size: 22; fill: ln.on; color: ln.on ? th.accent : th.text }
        Column { x: th.px(46); width: parent.width - x - th.px(38); anchors.verticalCenter: parent.verticalCenter; Txt { width: parent.width; text: ln.t; font.weight: Font.DemiBold } Txt { width: parent.width; visible: text !== ""; text: ln.sub; size: 11.5; color: th.sub } }
        Icon { visible: ln.on; anchors { right: parent.right; rightMargin: th.px(12); verticalCenter: parent.verticalCenter } icon: "check"; size: 20; color: th.accent }
    }
    Pop_ {
        which: "session"; head: "Log in to"; width: card.width - th.px(32)
        x: card.x + (card.width - width) / 2; y: Math.max(th.px(20), card.y + list.y + pick.y - height - th.px(10))
        Repeater { model: Greeter.sessions; Line { required property var modelData; required property int index; i: modelData.icon; t: modelData.name; sub: modelData.note; on: index === Greeter.sessionIndex; onClicked: { Greeter.sessionIndex = index; v.menu = ""; secret.input.forceActiveFocus(); } } }
    }
    Pop_ {
        which: "wifi"; head: Net.wifiOn ? "Wi-Fi" : "Wi-Fi is off"; x: bar.x; y: v.height - th.px(84) - height
        onUpChanged: Net.scan(up)
        Repeater {
            model: Net.networks.slice(0, 7)
            Line { required property var modelData; i: Net.bars(modelData.signalStrength); t: modelData.name; on: modelData.connected; sub: modelData.stateChanging ? "Connecting" : modelData.connected ? "Connected" : modelData.known ? "Saved" : "New, join it after you log in"; enabledTap: modelData.known || modelData.connected; onClicked: if (!modelData.connected && !Greeter.demo) modelData.connect() }
        }
        Line { visible: Net.networks.length === 0; i: "wifi_find"; t: "Nothing found yet"; enabledTap: false }
    }
    Pop_ {
        which: "restart"; head: "Restart"; x: Math.max(th.px(28), (v.style === "side" ? bar.x + leftBar.width : v.width - th.px(28) - width)); y: v.height - th.px(84) - height; width: th.px(270)
        Line { i: "restart_alt"; t: "Restart now"; onClicked: { v.menu = ""; Greeter.power("reboot"); } }
        Line { i: "memory"; t: "Open the BIOS settings"; sub: "Restarts first"; onClicked: { v.menu = ""; Greeter.power("firmware"); } }
    }
    Pop_ {
        which: "poweroff"; head: "Shut down"; x: Math.max(th.px(28), (v.style === "side" ? bar.x + leftBar.width : v.width - th.px(28) - width)); y: v.height - th.px(84) - height; width: th.px(270)
        Line { i: "power_settings_new"; t: "Shut down now"; onClicked: { v.menu = ""; Greeter.power("poweroff"); } }
        Line { i: "close"; t: "Stay here"; onClicked: { v.menu = ""; secret.input.forceActiveFocus(); } }
    }
    Frost {
        id: board
        blurred: soft; stage: v; nudge: up.y; width: keys.implicitWidth + th.px(36); height: keys.implicitHeight + th.px(32)
        x: v.style === "side" ? (v.width - card.width - width) / 2 : (v.width - width) / 2; y: v.height - height - th.px(86)
        opacity: v.osk && v.open ? 1 : 0; visible: opacity > 0; Behavior on opacity { Fade {} }
        transform: Translate { id: up; y: v.osk || !Motion.moves ? 0 : th.px(80); Behavior on y { Anim { duration: 420 } } }
        TapHandler {}
        Osk { id: keys; anchors.centerIn: parent; onTyped: t => { secret.input.insert(secret.input.length, t); secret.input.forceActiveFocus(); } onErase: secret.input.remove(secret.input.length - 1, secret.input.length); onEnter: if (secret.text) secret.accepted(secret.text) }
    }

    // --- the boot logo arrives, and the curtain ----------------------------------------------
    Rectangle { id: curtain; anchors.fill: parent; color: "black"; opacity: 1; visible: opacity > 0 }
    Row {
        id: mark
        spacing: th.px(10); visible: v.primary
        // same size and place as the last picture of the boot logo
        readonly property real big: 291 / v.dpr
        readonly property real little: th.px(26)
        property real k: v.o.intro && Motion.moves ? 0 : 1
        x: (v.width - big) / 2 * (1 - k) + th.px(30) * k; y: ((v.height - big) / 2 + 1 / v.dpr) * (1 - k) + th.px(26) * k
        opacity: v.leaving ? 0 : 1; Behavior on opacity { Fade { duration: 300 } }
        Image { width: mark.big + (mark.little - mark.big) * mark.k; height: width; source: Quickshell.shellPath("assets/arch.svg"); sourceSize: Qt.size(300, 300); smooth: true; mipmap: true }
        Txt { anchors.verticalCenter: parent.verticalCenter; text: "Arch Linux"; size: 15; font.weight: Font.DemiBold; color: "#ffffff"; opacity: Math.max(0, mark.k * 4 - 3) }
    }
    SequentialAnimation {
        id: start
        PauseAnimation { duration: v.o.intro && Motion.moves ? 350 : 50 }
        ParallelAnimation {
            NumberAnimation { target: curtain; property: "opacity"; to: 0; duration: 900 * (Motion.on ? 1 : 0); easing.type: Easing.InOutQuad }
            NumberAnimation { target: mark; property: "k"; to: 1; duration: 950; easing.type: Easing.InOutCubic }
            SequentialAnimation { PauseAnimation { duration: 420 * (Motion.on ? 1 : 0) } ScriptAction { script: { v.arrived = true; if (!v.cover) secret.input.forceActiveFocus(); } } }
        }
    }
    SequentialAnimation {
        id: bye
        PauseAnimation { duration: 480 }
        ScriptAction { script: v.leaving = true }
        PauseAnimation { duration: 260 * (Motion.on ? 1 : 0) }
        NumberAnimation { target: curtain; property: "opacity"; to: 1; duration: 520 * (Motion.on ? 1 : 0); easing.type: Easing.InQuad }
        ScriptAction { script: Greeter.launch() }
    }

    Rectangle {     // only in the preview
        visible: Greeter.demo; anchors { top: parent.top; topMargin: th.px(18); horizontalCenter: parent.horizontalCenter } width: pv.implicitWidth + th.px(28); height: th.px(40); radius: height / 2; color: Qt.alpha(th.bg, 0.75)
        Row { id: pv; anchors.centerIn: parent; spacing: th.px(10); Txt { text: "Preview. Any password works, \"wrong\" shows the error"; font.weight: Font.DemiBold; anchors.verticalCenter: parent.verticalCenter } Btn { height: th.px(28); text: "Close"; primary: true; onClicked: Qt.quit() } }
    }
}

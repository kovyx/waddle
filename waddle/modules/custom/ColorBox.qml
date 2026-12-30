import QtQuick
import Quickshell.Io
import qs.config
import qs.services
import qs.widgets
// Colour square, hue bar, hex field, a dropper and a few colours that already fit
Column {
    id: cb
    property color value: "#ff2e7e"
    property bool mine: false
    signal picked(string hex)
    signal cleared()
    property real h: 0
    property real s: 1
    property real v: 1
    property bool held: sq.pressed || hb.pressed
    function read(): void { if (held || Qt.colorEqual(value, Qt.hsva(h, s, v, 1))) return; if (value.hsvHue >= 0) h = value.hsvHue; s = value.hsvSaturation; v = value.hsvValue; }
    function hex(c: color): string { return "#" + ("" + Qt.rgba(c.r, c.g, c.b, 1)).slice(-6); }
    onValueChanged: read()
    Component.onCompleted: read()
    function send(): void { picked(hex(Qt.hsva(h, s, v, 1))); }
    spacing: th.px(8); topPadding: th.px(4); bottomPadding: th.px(8)
    Rectangle {
        width: parent.width; height: th.px(112); radius: th.radiusS; color: Qt.hsva(cb.h, 1, 1, 1); clip: true
        Rectangle { anchors.fill: parent; radius: parent.radius; gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: "#ffffff" } GradientStop { position: 1; color: "#00ffffff" } } }
        Rectangle { anchors.fill: parent; radius: parent.radius; gradient: Gradient { GradientStop { position: 0; color: "#00000000" } GradientStop { position: 1; color: "#000000" } } }
        Rectangle { width: th.px(16); height: width; radius: width / 2; x: cb.s * parent.width - width / 2; y: (1 - cb.v) * parent.height - width / 2; color: Qt.hsva(cb.h, cb.s, cb.v, 1); border.width: 2; border.color: cb.v > 0.6 && cb.s < 0.5 ? "#000000" : "#ffffff" }
        MouseArea { id: sq; anchors.fill: parent; preventStealing: true; cursorShape: Qt.CrossCursor; function at(m: var): void { cb.s = Math.max(0, Math.min(1, m.x / width)); cb.v = 1 - Math.max(0, Math.min(1, m.y / height)); cb.send(); } onPressed: m => at(m); onPositionChanged: m => at(m) }
    }
    Rectangle {
        width: parent.width; height: th.px(18); radius: height / 2
        gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: "#ff0000" } GradientStop { position: 0.167; color: "#ffff00" } GradientStop { position: 0.333; color: "#00ff00" } GradientStop { position: 0.5; color: "#00ffff" } GradientStop { position: 0.667; color: "#0000ff" } GradientStop { position: 0.833; color: "#ff00ff" } GradientStop { position: 1; color: "#ff0000" } }
        Rectangle { width: th.px(10); height: parent.height + 4; y: -2; radius: width / 2; x: cb.h * parent.width - width / 2; color: Qt.hsva(cb.h, 1, 1, 1); border.width: 2; border.color: "#ffffff" }
        MouseArea { id: hb; anchors.fill: parent; preventStealing: true; cursorShape: Qt.PointingHandCursor; function at(m: var): void { cb.h = Math.max(0, Math.min(0.999, m.x / width)); if (cb.s < 0.08) cb.s = 0.7; if (cb.v < 0.12) cb.v = 0.8; cb.send(); } onPressed: m => at(m); onPositionChanged: m => at(m) }
    }
    Row {
        width: parent.width; spacing: th.px(6)
        Field { id: hx; width: th.px(104); height: th.px(32); mono: true; fontSize: 12.5; text: cb.hex(cb.value); onEdited: t => { const x = t.trim().replace(/^#?/, "#"); if (/^#[0-9a-f]{6}$/i.test(x)) cb.picked(x.toLowerCase()); }
            Connections { target: cb; function onValueChanged() { if (!hx.input.activeFocus) hx.text = cb.hex(cb.value); } } }
        IconBtn { size: 32; iconSize: 18; icon: "colorize"; label: "Pick from the screen"; visible: drop.there; onClicked: drop.running = true }
        Btn { height: th.px(32); text: "Automatic"; icon: "undo"; enabledTap: cb.mine; onClicked: cb.cleared() }
    }
    Process { id: drop; property bool there: false; command: ["hyprpicker", "-f", "hex"]; stdout: StdioCollector { onStreamFinished: { const m = text.match(/#[0-9a-f]{6}/i); if (m) cb.picked(m[0].toLowerCase()); } } }
    Process { running: true; command: ["sh", "-c", "command -v hyprpicker"]; onExited: c => drop.there = c === 0 }
    Flow {
        width: parent.width; spacing: th.px(5)
        Repeater {
            model: [Theme.accent, Theme.accent2, Theme.bg, Theme.text, "#ff2e97", "#ff7a45", "#ffd23f", "#4be38a", "#19e3ff", "#5a7dff", "#a06bff", "#ffffff", "#0b0b10"]
            Rectangle { id: dot; required property color modelData; width: th.px(20); height: width; radius: width / 2; color: modelData; border.width: 1; border.color: th.outline; scale: dm.containsMouse && Motion.moves ? 1.2 : 1; Behavior on scale { Anim {} } MouseArea { id: dm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: cb.picked(cb.hex(dot.modelData)) } }
        }
    }
}

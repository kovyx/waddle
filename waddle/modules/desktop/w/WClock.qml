import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
DW {
    id: w
    glass: style === 2
    readonly property date now: Clock.now
    readonly property int h: now.getHours()
    readonly property int m: now.getMinutes()
    function words(): string {
        const n = ["twelve", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve"], r = Math.round(m / 5) * 5, nx = r > 30 ? 1 : 0, hr = n[(h + nx) % 12 || 12];
        const p = { 0: "", 5: "five past", 10: "ten past", 15: "quarter past", 20: "twenty past", 25: "twenty-five past", 30: "half past", 35: "twenty-five to", 40: "twenty to", 45: "quarter to", 50: "ten to", 55: "five to", 60: "" }[r];
        return p ? p + "\n" + hr : hr + "\no’clock";
    }
    Loader { sourceComponent: [stacked, line, hands, word, binary][w.style] ?? stacked }
    Component {
        id: stacked
        Item {
            width: Math.max(a.width, b.width, dt.implicitWidth); height: th.px(262)
            Roll { id: a; text: String(Config.o.clock.use24h ? w.h : w.h % 12 || 12).padStart(2, "0"); size: 158; color: "#ffffff"; y: -th.px(26) }
            Roll { id: b; text: String(w.m).padStart(2, "0"); size: 158; color: th.dark ? th.accent : th.accentDim; y: th.px(88) }
            DW.On { id: dt; text: Qt.formatDate(w.now, "dddd d MMMM"); size: 15; font.weight: Font.DemiBold; y: th.px(246) }
        }
    }
    Component {
        id: line
        Column {
            spacing: -th.px(14)
            Roll { text: Clock.time; size: 118; color: "#ffffff" }
            DW.On { text: Qt.formatDate(w.now, "dddd, d MMMM"); size: 20; font.weight: Font.Medium }
        }
    }
    Component {
        id: hands
        Item {
            id: face
            width: th.px(190); height: width
            property real sec: 0
            Timer { interval: 1000; repeat: true; running: true; triggeredOnStart: true; onTriggered: { const s = new Date().getSeconds() * 6; face.sec += ((s - face.sec % 360) + 360) % 360; } }
            Behavior on sec { enabled: Motion.moves; NumberAnimation { duration: 260; easing.type: Easing.OutBack } }
            Repeater { model: 60; Item { required property int index; anchors.fill: parent; rotation: index * 6; Rectangle { anchors.horizontalCenter: parent.horizontalCenter; width: parent.index % 5 ? 1.5 : 3; height: th.px(parent.index % 5 ? 5 : 11); radius: width / 2; color: parent.index % 5 ? th.faint : th.text } } }
            component Hand: Item { property real len: 0.3; property real thick: 6; property color c: th.text; anchors.fill: parent; Rectangle { width: th.px(parent.thick); height: parent.height * parent.len; radius: width / 2; color: parent.c; anchors.horizontalCenter: parent.horizontalCenter; y: parent.height / 2 - height + th.px(8) } }
            Hand { rotation: w.h % 12 * 30 + w.m / 2; len: 0.3; thick: 7 }
            Hand { rotation: w.m * 6; len: 0.43; thick: 5 }
            Hand { rotation: face.sec; len: 0.47; thick: 2; c: th.accent }
            Rectangle { anchors.centerIn: parent; width: th.px(12); height: width; radius: width / 2; color: th.accent }
        }
    }
    Component { id: word; DW.On { text: w.words(); display: true; size: 74; lineHeight: 0.86; color: "#ffffff" } }
    Component {
        id: binary
        Row {
            spacing: th.px(9)
            Repeater {
                model: Qt.formatTime(w.now, "HHmm").split("").map(Number)
                Column {
                    id: dc
                    required property int modelData
                    required property int index
                    spacing: th.px(9); rightPadding: index === 1 ? th.px(14) : 0
                    Repeater { model: [8, 4, 2, 1]; Rectangle { required property int modelData; readonly property bool on: (dc.modelData & modelData) > 0; width: th.px(30); height: width; radius: th.corner("widget", width / 2, width); color: on ? th.accent : "#33ffffff"; scale: on ? 1 : 0.72; Behavior on scale { Anim {} } Behavior on color { CFade {} } } }
                    DW.On { width: th.px(30); horizontalAlignment: Text.AlignHCenter; text: dc.modelData; mono: true; size: 13 }
                }
            }
        }
    }
}

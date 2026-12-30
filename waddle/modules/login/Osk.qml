import QtQuick
import qs.config
import qs.widgets
// On-screen keyboard
Column {
    id: o
    property bool shift: false
    property bool signs: false
    signal typed(string t)
    signal erase()
    signal enter()
    spacing: th.px(6)
    readonly property var rows: signs ? ["1234567890", "@#$%&-+()/", "*\"':;!?_=~", "[]{}<>\\|^`"] : ["1234567890", "qwertyuiop", "asdfghjkl", "zxcvbnm,."]
    component Cap: Tap { property string t: ""; property string i: ""; property real w: 1; width: th.px(48) * w + th.px(6) * (w - 1); height: th.px(46); radius: th.corner("keycap", th.px(12), height); Txt { anchors.centerIn: parent; text: parent.parent.t; size: 17; font.weight: Font.DemiBold; color: parent.parent.active ? th.accentInk : th.text } Icon { anchors.centerIn: parent; icon: parent.parent.i; size: 20; color: parent.parent.active ? th.accentInk : th.text } }
    Repeater {
        model: o.rows
        Row {
            id: line
            required property string modelData
            required property int index
            anchors.horizontalCenter: parent.horizontalCenter; spacing: th.px(6)
            Cap { visible: line.index === 3 && !o.signs; i: "shift"; w: 1.3; active: o.shift; onClicked: o.shift = !o.shift }
            Repeater { model: line.modelData.split(""); Cap { required property string modelData; t: o.shift ? modelData.toUpperCase() : modelData; onClicked: { o.typed(t); o.shift = false; } } }
            Cap { visible: line.index === 3; i: "backspace"; w: 1.3; onClicked: o.erase() }
        }
    }
    Row {
        anchors.horizontalCenter: parent.horizontalCenter; spacing: th.px(6)
        Cap { t: o.signs ? "abc" : "#+="; w: 1.6; onClicked: o.signs = !o.signs }
        Cap { t: "space"; w: 5; onClicked: o.typed(" ") }
        Cap { i: "keyboard_return"; w: 1.6; active: true; onClicked: o.enter() }
    }
}

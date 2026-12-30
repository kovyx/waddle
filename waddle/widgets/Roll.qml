import QtQuick
import qs.config
// Text where only the characters that change roll over, like an old station clock
Row {
    id: roll
    property string text: ""
    property real size: 20
    property bool display: true
    property color color: th.text
    property int weight: Font.Normal
    Repeater {
        model: roll.text.length
        Item {
            id: cell
            required property int index
            readonly property string ch: roll.text[index] ?? ""
            property string cur: ""
            property string old: ""
            width: Math.max(a.implicitWidth, 1); height: a.implicitHeight
            clip: true
            Behavior on width { enabled: Motion.moves; Fade {} }
            Component.onCompleted: cur = ch
            onChChanged: { if (cur === ch) return; old = cur; cur = ch; if (Motion.moves) turn.restart(); }
            Txt { id: a; text: cell.cur; size: roll.size; display: roll.display; color: roll.color; font.weight: roll.weight }
            Txt { id: b; text: cell.old; size: roll.size; display: roll.display; color: roll.color; font.weight: roll.weight; visible: turn.running }
            ParallelAnimation {
                id: turn
                Anim { target: a; property: "y"; from: -a.implicitHeight; to: 0; duration: Motion.slow }
                Fade { target: b; property: "y"; from: 0; to: a.implicitHeight; duration: Motion.normal }
            }
        }
    }
}

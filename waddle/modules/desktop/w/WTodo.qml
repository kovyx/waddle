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
    Column {
        width: th.px(250); spacing: th.px(4)
        Item {
            width: parent.width; height: th.px(32)
            Txt { text: "To-do"; display: true; size: 26; height: parent.height }
            Txt { x: th.px(62); height: parent.height; text: Notes.open || ""; size: 13; color: th.accent; font.weight: Font.Bold }
            IconBtn { anchors.right: parent.right; size: 30; iconSize: 18; icon: "add"; enabledTap: !w.preview; onClicked: Panels.open("dash", -1, null, "notes") }
        }
        Repeater {
            model: Notes.tasks.slice().sort((a, b) => a.done - b.done || b.star - a.star).slice(0, 7)
            Tap {
                id: r
                required property var modelData
                flat: true; width: parent.width; height: th.px(30); radius: th.corner("row", th.radiusS, height); enabledTap: !w.preview; onClicked: Notes.toggle(modelData.id)
                Icon { x: th.px(2); height: parent.height; icon: r.modelData.done ? "check_circle" : r.modelData.star ? "stars" : "radio_button_unchecked"; fill: r.modelData.done || r.modelData.star; size: 19; color: r.modelData.done ? th.accent : r.modelData.star ? th.warn : th.sub }
                Txt { x: th.px(30); width: parent.width - x - 4; height: parent.height; text: r.modelData.text; size: 13; opacity: r.modelData.done ? 0.5 : 1; font.strikeout: r.modelData.done }
            }
        }
        Txt { visible: !Notes.tasks.length; text: "All done. Go outside."; size: 13; color: th.sub; height: th.px(30) }
    }
}

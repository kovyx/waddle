import QtQuick
import qs.config
import qs.services
import qs.widgets
import qs.modules.bar
BarItem {
    id: it
    tip: "Down " + Stats.speed(Stats.down) + ", up " + Stats.speed(Stats.up)
    onClicked: Panels.toggle("dash", -1, bar.screen, "system")
    Component.onCompleted: Stats.watchers++
    Component.onDestruction: Stats.watchers--
    Icon { icon: "swap_vert"; size: 18; color: th.accent; height: parent.height }
    Txt { text: Stats.speed(Stats.down); size: 12; mono: true; height: parent.height; width: th.px(74); horizontalAlignment: Text.AlignRight }
}

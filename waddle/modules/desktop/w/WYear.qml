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
    readonly property date n: Clock.now
    readonly property int day: Math.round((new Date(n.getFullYear(), n.getMonth(), n.getDate()) - new Date(n.getFullYear(), 0, 1)) / 864e5) + 1
    readonly property int all: new Date(n.getFullYear(), 1, 29).getMonth() === 1 ? 366 : 365
    Column {
        spacing: th.px(10)
        Row { spacing: th.px(10); Txt { text: w.n.getFullYear(); display: true; size: 28; height: th.px(28) } Txt { text: w.all - w.day > 1 ? w.all - w.day + " days left" : w.all - w.day ? "One day left" : "Last day!"; size: 12.5; color: th.sub; height: th.px(28) } }
        Grid { visible: w.style === 0; columns: 31; spacing: th.px(3); Repeater { model: w.style === 0 ? w.all : 0; Rectangle { required property int index; width: th.px(7); height: width; radius: th.corner("marks", width / 2, width); color: index + 1 === w.day ? th.accent2 : index < w.day ? th.accent : th.cardPress } } }
        Rectangle { visible: w.style === 1; width: th.px(280); height: th.px(16); radius: height / 2; color: th.card; Rectangle { width: parent.width * w.day / w.all; height: parent.height; radius: height / 2; color: th.accent } }
    }
}

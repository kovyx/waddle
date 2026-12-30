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
    Component.onCompleted: Stats.fastWatchers++
    Component.onDestruction: Stats.fastWatchers--
    Loader { sourceComponent: [rings, graph, net][w.style] ?? rings }
    component Dial: Item { id: d; property real v; property string t; property string big; property color c: th.accent; width: th.px(92); height: th.px(112); Ring { width: th.px(88); height: width; thickness: 8; value: d.v; tone: d.c } Txt { width: th.px(88); height: width; horizontalAlignment: Text.AlignHCenter; text: d.big; display: true; size: 28 } Txt { y: th.px(94); width: th.px(88); horizontalAlignment: Text.AlignHCenter; text: d.t; size: 12; color: th.sub } }
    Component { id: rings; Row { spacing: th.px(12); Dial { v: Stats.cpu; big: Math.round(Stats.cpu * 100); t: "CPU" } Dial { v: Stats.mem; big: Math.round(Stats.mem * 100); t: "Memory"; c: th.accent2 } Dial { visible: Stats.temp > 0; v: Stats.temp / 100; big: Stats.temp + "°"; t: "Heat"; c: Stats.temp > 80 ? th.bad : th.good } } }
    Component { id: graph; Column { spacing: th.px(8); Row { spacing: th.px(16); Txt { text: "CPU " + Math.round(Stats.cpu * 100) + "%"; size: 13; font.weight: Font.Bold; color: th.accent } Txt { text: "Memory " + Math.round(Stats.mem * 100) + "%"; size: 13; font.weight: Font.Bold; color: th.accent2 } } Graph { width: th.px(300); height: th.px(96); values: Stats.cpuPast; values2: Stats.memPast } } }
    Component { id: net; Column { spacing: th.px(8); Row { spacing: th.px(16); Txt { text: "↓ " + Stats.speed(Stats.down); size: 13; font.weight: Font.Bold; color: th.accent } Txt { text: "↑ " + Stats.speed(Stats.up); size: 13; font.weight: Font.Bold; color: th.accent2 } } Graph { width: th.px(300); height: th.px(96); values: Stats.downPast; values2: Stats.upPast; peak: Math.max(20000, ...Stats.downPast, ...Stats.upPast) * 1.1 } } }
}

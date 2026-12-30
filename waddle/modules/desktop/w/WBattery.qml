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
    readonly property color c: Power.low ? th.bad : Power.charging ? th.good : th.accent
    Loader { sourceComponent: w.style === 1 ? bar : ring }
    Component { id: ring; Item { width: th.px(130); height: width; Ring { anchors.fill: parent; thickness: 10; value: Power.level; tone: w.c } Column { anchors.centerIn: parent; Icon { anchors.horizontalCenter: parent.horizontalCenter; icon: Power.icon; fill: true; size: 22; color: w.c } Txt { anchors.horizontalCenter: parent.horizontalCenter; text: Math.round(Power.level * 100); display: true; size: 40; height: th.px(40) } } } }
    Component { id: bar; Column { spacing: th.px(8); Txt { text: Math.round(Power.level * 100) + "%"; display: true; size: 34; height: th.px(34) } Rectangle { width: th.px(230); height: th.px(22); radius: th.corner("battery", height / 2, height); color: th.card; clip: true; Rectangle { width: Math.max(height, parent.width * Power.level); height: parent.height; radius: parent.radius; color: w.c; Behavior on width { Anim {} } } } Txt { text: Power.state + (Power.time ? ", " + Power.time : ""); size: 12; color: th.sub } } }
}

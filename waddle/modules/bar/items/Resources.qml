import QtQuick
import Quickshell
import qs.config
import qs.services
import qs.widgets
import qs.modules.bar
BarItem {
    id: it
    tip: `CPU ${Math.round(Stats.cpu * 100)}% · memory ${Stats.memUsed.toFixed(1)} of ${Stats.memTotal.toFixed(1)} GB` + (Stats.temp ? ` · ${Stats.temp}°C` : "")
    spacing: th.px(7)
    Component.onCompleted: Stats.watchers++
    Component.onDestruction: Stats.watchers--
    onClicked: Quickshell.execDetached(["sh", "-c", 'for t in btop htop top; do command -v $t >/dev/null && exec "$0" -e $t; done', Config.o.launcher.terminal])
    component Gauge: Row {
        id: g
        property string icon; property real v; property string t: Math.round(v * 100) + "%"
        spacing: th.px(4); height: parent.height
        Ring {
            anchors.verticalCenter: parent.verticalCenter; value: g.v; thickness: 2.6
            tone: g.v > 0.9 ? th.bad : g.v > 0.75 ? th.warn : th.accent
            Icon { anchors.centerIn: parent; icon: g.icon; size: 13 }
        }
        Txt { visible: Config.o.bar.labels; text: g.t; size: 12; height: parent.height; color: th.sub }
    }
    Gauge { icon: "speed"; v: Stats.cpu }
    Gauge { icon: "memory"; v: Stats.mem }
    Gauge { visible: Config.o.bar.resourceTemp && Stats.temp > 0; icon: "device_thermostat"; v: Stats.temp / 100; t: Stats.temp + "°" }
}

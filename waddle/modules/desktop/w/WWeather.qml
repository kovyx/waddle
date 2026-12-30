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
        spacing: th.px(12)
        width: w.style ? th.px(330) : Math.max(th.px(170), top.width)
        Row {
            id: top
            spacing: th.px(14)
            Icon { icon: Weather.icon; size: 58; fill: true; color: th.accent; anchors.verticalCenter: parent.verticalCenter }
            Column {
                Txt { text: Weather.temp; display: true; size: 46; height: th.px(46) }
                Txt { text: Weather.text; size: 13; font.weight: Font.DemiBold }
                Txt { text: Weather.ready ? Weather.place + "  ·  feels like " + Weather.deg(Weather.now.apparent_temperature) : "Pick one in Settings > Weather"; size: 11.5; color: th.sub }
            }
        }
        Row {
            visible: w.style === 1 && Weather.ready
            Repeater { model: w.style === 1 ? Weather.hours.filter((h, i) => i % 3 === 0).slice(0, 6) : []; Column { required property var modelData; width: th.px(55); spacing: th.px(4); Txt { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: modelData.at; size: 11; color: th.sub } Icon { anchors.horizontalCenter: parent.horizontalCenter; icon: Weather.iconFor(modelData.code, modelData.day); size: 22; fill: true } Txt { width: parent.width; horizontalAlignment: Text.AlignHCenter; text: Weather.deg(modelData.temp); size: 13; font.weight: Font.Bold } } }
        }
        Column {
            visible: w.style === 2 && Weather.ready; width: parent.width; spacing: th.px(6)
            Repeater { model: w.style === 2 ? Weather.days.slice(0, 6) : []; Row { required property var modelData; spacing: th.px(10); height: th.px(24); Txt { width: th.px(92); height: parent.height; text: Qt.formatDate(modelData.date, "dddd"); size: 12.5 } Icon { height: parent.height; icon: Weather.iconFor(modelData.code, 1); size: 20; fill: true } Txt { width: th.px(60); height: parent.height; text: modelData.rain > 9 ? modelData.rain + "%" : ""; size: 11.5; color: th.accent } Txt { width: th.px(50); height: parent.height; text: Weather.deg(modelData.lo); color: th.sub; size: 12.5; horizontalAlignment: Text.AlignRight } Txt { width: th.px(40); height: parent.height; text: Weather.deg(modelData.hi); size: 12.5; font.weight: Font.Bold; horizontalAlignment: Text.AlignRight } } }
        }
    }
    TapHandler { enabled: !w.preview; onTapped: Weather.on ? Panels.open("dash", -1, null, "weather") : Panels.settings("weather") }
}

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
Scroll {
    id: d
    spacing: th.px(12)
    Empty { visible: !Weather.ready; width: parent.width; topPadding: th.px(60); title: Weather.loading ? "Looking out of the window" : Weather.error || "Where are you?"; body: Weather.on ? "" : "Type a city. It is looked up on open-meteo.com and nothing is sent before that." }
    Field { visible: !Weather.ready; anchors.horizontalCenter: parent.horizontalCenter; width: th.px(320); icon: "pin_drop"; placeholder: "City"; text: Weather.o.city; onAccepted: t => Config.set("weather.city", t) }
    ClippingRectangle {
        visible: Weather.ready; width: parent.width; height: th.px(190); radius: th.corner("card", th.radiusM, 0); color: th.accentDim
        Rectangle { anchors.fill: parent; gradient: Gradient { GradientStop { position: 0; color: Weather.now?.is_day ? Qt.tint("#5aa0e0", Qt.alpha(th.pal.accent, 0.35)) : Qt.tint("#141a3a", Qt.alpha(th.pal.accent, 0.2)) } GradientStop { position: 1; color: Weather.now?.is_day ? Qt.tint("#a9cdea", Qt.alpha(th.pal.accent, 0.3)) : Qt.tint("#2d2a55", Qt.alpha(th.pal.accent, 0.25)) } } }
        Fx { anchors.fill: parent; kind: Weather.sky === "off" ? "" : Weather.sky; visible: kind !== "" }
        Icon { anchors { right: parent.right; rightMargin: th.px(30); verticalCenter: parent.verticalCenter } icon: Weather.icon; size: 128; fill: true; color: "#ffffff"; opacity: 0.95; transform: Translate { SequentialAnimation on y { running: Motion.moves; loops: Animation.Infinite; NumberAnimation { to: 6; duration: 2600; easing.type: Easing.InOutSine } NumberAnimation { to: -6; duration: 2600; easing.type: Easing.InOutSine } } } }
        Column { x: th.px(26); anchors.verticalCenter: parent.verticalCenter; Txt { text: Weather.place; size: 15; font.weight: Font.Bold; color: "#ffffff" } Txt { text: Weather.temp; display: true; size: 88; height: th.px(82); color: "#ffffff" } Txt { text: Weather.text + ", feels like " + (Weather.now ? Weather.deg(Weather.now.apparent_temperature) : ""); size: 13.5; font.weight: Font.Medium; color: "#ffffff" } }
        IconBtn { anchors { right: parent.right; top: parent.top; margins: th.px(10) } size: 32; iconSize: 18; icon: "refresh"; iconColor: "#ffffff"; onClicked: Weather.refresh() }
    }
    Row { visible: Weather.ready; spacing: th.px(12); Repeater { model: Weather.ready ? [["humidity_percentage", "Humidity", Weather.now.relative_humidity_2m + "%"], ["air", "Wind", Math.round(Weather.now.wind_speed_10m) + " km/h"], ["wb_twilight", "Sunrise", (Weather.days[0]?.up ?? "").slice(11)], ["bedtime", "Sunset", (Weather.days[0]?.down ?? "").slice(11)]] : []; DCard { id: q; required property var modelData; required property int index; order: 1 + index; width: (d.width - th.px(36)) / 4; height: th.px(70); Icon { icon: q.modelData[0]; size: 26; color: th.accent; height: parent.height } Column { x: th.px(38); anchors.verticalCenter: parent.verticalCenter; Txt { text: q.modelData[2]; size: 15; font.weight: Font.Bold } Txt { text: q.modelData[1]; size: 11.5; color: th.sub } } } } }
    DCard {
        visible: Weather.ready; width: parent.width; height: th.px(172); order: 5; title: "Next 24 hours"
        readonly property var hs: Weather.hours
        readonly property real lo: Math.min(...hs.map(h => h.temp)) - 1
        readonly property real hi: Math.max(...hs.map(h => h.temp)) + 1
        id: day
        Graph { width: parent.width; y: th.px(24); height: th.px(56); grid: false; span: Math.max(2, day.hs.length); values: day.hs.map(h => (h.temp - day.lo) / Math.max(1, day.hi - day.lo)) }
        Row { Repeater { model: day.hs.filter((h, i) => i % 2 === 0); Item { required property var modelData; width: day.body.width / 12; height: th.px(118); Txt { width: parent.width; text: Weather.deg(modelData.temp); size: 12; font.weight: Font.Bold } Icon { y: th.px(82); icon: Weather.iconFor(modelData.code, modelData.day); size: 19; fill: true; color: th.sub } Txt { y: th.px(104); text: modelData.at.slice(0, 2) + "h" + (modelData.rain > 24 ? " " + modelData.rain + "%" : ""); size: 10.5; color: modelData.rain > 24 ? th.accent : th.sub } } } }
    }
    DCard {
        visible: Weather.ready; width: parent.width; order: 6; title: "This week"; id: wk
        readonly property real lo: Math.min(...Weather.days.map(x => x.lo))
        readonly property real hi: Math.max(...Weather.days.map(x => x.hi))
        Column { width: parent.width; Repeater { model: Weather.days; Item { id: r; required property var modelData; required property int index; width: parent.width; height: th.px(34); Txt { height: parent.height; text: index === 0 ? "Today" : Qt.formatDate(modelData.date, "dddd"); size: 13; font.weight: Font.DemiBold } Icon { x: th.px(110); height: parent.height; icon: Weather.iconFor(r.modelData.code, 1); size: 22; fill: true; color: th.accent } Txt { x: th.px(144); height: parent.height; text: r.modelData.rain > 9 ? r.modelData.rain + "%" : ""; size: 12; color: th.accent } Txt { x: th.px(196); width: th.px(36); height: parent.height; horizontalAlignment: Text.AlignRight; text: Weather.deg(r.modelData.lo); size: 13; color: th.sub } Rectangle { id: br; x: th.px(246); width: parent.width - x - th.px(50); height: th.px(7); radius: 4; color: th.card; anchors.verticalCenter: parent.verticalCenter; Rectangle { readonly property real s: Math.max(1, wk.hi - wk.lo); x: br.width * (r.modelData.lo - wk.lo) / s; width: Math.max(height, br.width * (r.modelData.hi - r.modelData.lo) / s); height: parent.height; radius: 4; gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: th.accent } GradientStop { position: 1; color: th.accent2 } } } } Txt { anchors.right: parent.right; height: parent.height; text: Weather.deg(r.modelData.hi); size: 13; font.weight: Font.Bold } } } }
    }
}

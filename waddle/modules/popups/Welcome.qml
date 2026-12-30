import QtQuick
import qs.config
import qs.services
import qs.widgets
Panel {
    id: win
    name: "welcome"
    floating: true; grab: false
    boxWidth: th.px(560); boxHeight: col.implicitHeight + th.px(44); maxHeight: th.px(620)
    Column {
        id: col
        x: th.px(28); y: th.px(22); width: parent.width - x * 2; spacing: th.px(14)
        Row {
            spacing: th.px(18)
            Tux { id: tux; visible: Theme.a.penguin; size: 96; Component.onCompleted: hello.start(); Timer { id: hello; interval: 600; onTriggered: tux.waddle() } TapHandler { onTapped: tux.hop() } }
            Column { anchors.verticalCenter: parent.verticalCenter; Txt { text: "Welcome to Waddle"; display: true; size: 38 } Txt { text: "Pick a look. You can change all of it later."; color: th.sub } }
        }
        component Line: Item { property string t; default property alias c: sl.data; width: col.width; height: th.px(38); Txt { text: parent.t; height: parent.height; font.weight: Font.Medium } Item { id: sl; anchors.right: parent.right; anchors.verticalCenter: parent.verticalCenter; width: childrenRect.width; height: childrenRect.height } }
        Line { t: "Mode"; Segments { options: [{ v: "dark", t: "Dark", icon: "dark_mode" }, { v: "light", t: "Light", icon: "light_mode" }]; value: Theme.a.mode; onPicked: v => Config.set("appearance.mode", v) } }
        Line { t: "Bar"; Segments { options: [{ v: "islands", t: "Islands" }, { v: "floating", t: "Floating" }, { v: "docked", t: "Edge to edge" }]; value: Config.o.bar.layout; onPicked: v => Config.set("bar.layout", v) } }
        Line { t: "Animations"; Segments { options: [{ v: "full", t: "Full" }, { v: "reduced", t: "Reduced" }, { v: "off", t: "Off" }]; value: Config.o.motion.level; onPicked: v => { Config.set("motion.level", v); tux.hop(); } } }
        Grid {
            columns: 2; columnSpacing: th.px(20); rowSpacing: th.px(8)
            Repeater {
                model: [["Super", "Apps and search"], ["Super + Tab", "All windows"], ["Super + I", "Settings"], ["Super + N", "Control centre"], ["Super + L", "Lock"], ["Super + F1", "Every shortcut"]]
                Row { id: kr; required property var modelData; width: (col.width - th.px(20)) / 2; spacing: th.px(10); Rectangle { width: th.px(104); height: th.px(28); radius: th.corner("keycap", th.px(8), height); color: th.cardHover; Txt { anchors.centerIn: parent; text: kr.modelData[0]; mono: true; size: 11.5 } } Txt { height: th.px(28); text: kr.modelData[1]; size: 13 } }
            }
        }
        Item { width: parent.width; height: th.px(40); Row { anchors.right: parent.right; spacing: th.px(8); Btn { text: "All settings"; icon: "settings"; onClicked: Panels.settings("look") } Btn { text: "Wallpaper"; icon: "wallpaper"; onClicked: Panels.open("wallpaper") } Btn { text: "Let's go"; primary: true; onClicked: Panels.close() } } }
    }
}

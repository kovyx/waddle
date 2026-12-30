import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
// Everything in one place, one tab each
Panel {
    id: win
    name: "dash"
    floating: true
    boxWidth: Math.min(th.px(1020), (screen?.width ?? 1366) - th.px(48)); boxHeight: Math.min(th.px(640), room)
    readonly property var tabs: { const l = Config.list(Config.o.parts.dashTabs).map(i => every.find(t => t.id === i)).filter(t => t); return l.length ? l : every; }
    readonly property var every: [{ id: "home", file: "DHome", icon: "dashboard", name: "Home" }, { id: "notes", file: "DNotes", icon: "checklist", name: "Notes" }, { id: "time", file: "DTime", icon: "timer", name: "Time" }, { id: "weather", file: "DWeather", icon: "partly_cloudy_day", name: "Weather" }, { id: "system", file: "DSystem", icon: "monitoring", name: "System" }, { id: "usage", file: "DUsage", icon: "hourglass", name: "Screen time" }, { id: "trophies", file: "DTrophies", icon: "trophy", name: "Trophies" }]
    property string tab: "home"
    readonly property int at: Math.max(0, tabs.findIndex(t => t.id === tab))
    function go(i: int): void { ld.dir = i > at ? 1 : -1; tab = tabs[(i + tabs.length) % tabs.length].id; }
    onOpened: if (tabs.some(t => t.id === Panels.arg)) tab = Panels.arg
    Component.onCompleted: if (tabs.some(t => t.id === Panels.arg)) tab = Panels.arg
    Item {
        id: rail
        x: th.px(12); y: th.px(12); width: th.px(158); height: parent.height - y * 2
        Row { x: th.px(8); height: th.px(56); spacing: th.px(10); Tux { id: tx; visible: Theme.a.penguin; size: 44; anchors.verticalCenter: parent.verticalCenter; TapHandler { onTapped: tx.hop() } } Column { anchors.verticalCenter: parent.verticalCenter; Txt { text: Clock.time; display: true; size: 28; height: th.px(28) } Txt { text: Clock.date; size: 11.5; color: th.sub } } }
        Rectangle { y: th.px(68) + win.at * th.px(46); width: parent.width; height: th.px(42); radius: th.corner("tile", th.radiusM, height); color: th.accent; Behavior on y { enabled: Motion.moves; Anim { duration: Motion.slow } } }
        Column {
            y: th.px(68); width: parent.width; spacing: th.px(4)
            Repeater { model: ScriptModel { values: win.tabs; objectProp: "id" } Tap { id: tb; kind: "tile"; readonly property var sort: ({ path: "parts.dashTabs", id: modelData.id, group: "dashTabs" }); required property var modelData; required property int index; readonly property bool on: win.at === index; flat: true; width: parent.width; height: th.px(42); radius: th.corner("tile", th.radiusM, height); onClicked: win.go(index); Icon { x: th.px(13); height: parent.height; icon: tb.modelData.icon; size: 20; fill: tb.on; color: tb.on ? th.accentInk : th.sub } Txt { x: th.px(44); height: parent.height; text: tb.modelData.name; size: 13.5; font.weight: Font.DemiBold; color: tb.on ? th.accentInk : th.text } } }
        }
    }
    Item {
        anchors { left: rail.right; leftMargin: th.px(14); right: parent.right; rightMargin: th.px(14) } y: th.px(14); height: parent.height - y * 2; clip: true
        Loader {
            id: ld
            property int dir: 1
            width: parent.width; height: parent.height; source: (win.tabs[win.at]?.file ?? "DHome") + ".qml"
            onLoaded: if (Motion.moves) come.restart()
            ParallelAnimation { id: come; Anim { target: ld; property: "y"; from: ld.dir * th.px(46); to: 0; duration: Motion.slow } Fade { target: ld; property: "opacity"; from: 0; to: 1; duration: Motion.normal } }
        }
    }
    Item { Keys.onPressed: e => {} }
    Shortcut { sequences: ["Ctrl+Tab", "Ctrl+Down"]; onActivated: win.go(win.at + 1) }
    Shortcut { sequences: ["Ctrl+Shift+Tab", "Ctrl+Up"]; onActivated: win.go(win.at - 1) }
}

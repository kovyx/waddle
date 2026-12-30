import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
Scroll {
    id: h
    spacing: th.px(12)
    Component.onCompleted: { Stats.fastWatchers++; Stats.refreshUptime(); Lyrics.watchers++; }
    Component.onDestruction: { Stats.fastWatchers--; Lyrics.watchers--; }
    readonly property int hr: Clock.now.getHours()
    Component { id: hello; Block { part: "dash/hello"; still: true
    Item {
        width: parent.width; height: th.px(64)
        Column { Txt { text: (h.hr < 5 ? "Still up, " : h.hr < 12 ? "Good morning, " : h.hr < 18 ? "Good afternoon, " : "Good evening, ") + (Quickshell.env("USER") ?? "you"); display: true; size: 38; height: th.px(40) } Txt { text: [Notes.open ? Notes.open + (Notes.open === 1 ? " thing" : " things") + " to do" : "Nothing left to do", Notes.upcoming[0] && Notes.upcoming[0].days < 8 ? Notes.upcoming[0].text + (Notes.upcoming[0].days === 0 ? " today" : Notes.upcoming[0].days === 1 ? " tomorrow" : " in " + Notes.upcoming[0].days + " days") : "", "up " + Stats.uptimeText].filter(x => x).join("  ·  "); size: 13; color: th.sub } }
    }
    } }
    Component { id: music
        DCard {
            part: "dash/music"
            height: th.px(150); order: 1
            ClippingRectangle { anchors.fill: parent; anchors.margins: -th.px(14); radius: parent.parent.radius; color: "transparent"; Image { anchors.fill: parent; source: Media.art; sourceSize: Qt.size(48, 48); fillMode: Image.PreserveAspectCrop; opacity: 0.3 } Bands { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: th.px(74); opacity: 0.35; count: 40 } }
            ClippingRectangle { id: art; width: th.px(122); height: width; radius: th.corner("albumArt", th.radiusS, width); color: th.accentDim; Icon { anchors.centerIn: parent; icon: "album"; size: 50; color: th.sub } Image { anchors.fill: parent; source: Media.art; sourceSize: Qt.size(256, 256); fillMode: Image.PreserveAspectCrop; asynchronous: true } }
            Column { x: art.width + th.px(14); width: parent.width - x; anchors.verticalCenter: art.verticalCenter; spacing: th.px(2)
                Txt { width: parent.width; text: Media.title; size: 16; font.weight: Font.Bold } Txt { width: parent.width; text: Media.active ? Media.artist : "Put something on"; size: 12.5; color: th.sub }
                Txt { width: parent.width; height: th.px(22); text: Lyrics.line; size: 12.5; font.italic: true; color: th.accent }
                Row { spacing: th.px(4); IconBtn { size: 36; flat: true; fill: true; icon: "skip_previous"; onClicked: Media.prev() } IconBtn { size: 38; active: true; fill: true; icon: Media.playing ? "pause" : "play_arrow"; onClicked: Media.toggle() } IconBtn { size: 36; flat: true; fill: true; icon: "skip_next"; onClicked: Media.next() } IconBtn { size: 36; flat: true; icon: "lyrics"; label: "Lyrics"; onClicked: Panels.open("lyrics") } } }
        }
    }
    Component { id: weather
        DCard {
            part: "dash/weather"
            height: th.px(150); order: 2; title: Weather.on ? Weather.place || Weather.o.city : "Weather"
            side: Btn { visible: !Weather.on; height: th.px(28); text: "Pick a city"; onClicked: Panels.settings("weather") }
            Row { spacing: th.px(12); Icon { icon: Weather.icon; size: 56; fill: true; color: th.accent } Column { Txt { text: Weather.temp; display: true; size: 44; height: th.px(42) } Txt { text: Weather.text; size: 12.5; color: th.sub } } }
            Row { anchors { right: parent.right } y: th.px(2); spacing: th.px(14); Repeater { model: Weather.days.slice(1, 4); Column { required property var modelData; spacing: th.px(3); Txt { text: Qt.formatDate(modelData.date, "ddd"); size: 11.5; color: th.sub; anchors.horizontalCenter: parent.horizontalCenter } Icon { icon: Weather.iconFor(modelData.code, 1); size: 24; fill: true; anchors.horizontalCenter: parent.horizontalCenter } Txt { text: Weather.deg(modelData.hi); size: 13; font.weight: Font.Bold; anchors.horizontalCenter: parent.horizontalCenter } } } }
        }
    }
    Component { id: todo
        DCard {
            part: "dash/todo"
            height: th.px(212); order: 3; title: "To-do"
            side: IconBtn { size: 28; iconSize: 17; icon: "open_in_full"; onClicked: Panels.open("dash", -1, null, "notes") }
            Column { width: parent.width; spacing: th.px(4)
                Field { width: parent.width; height: th.px(34); icon: "add"; placeholder: "Add something"; onAccepted: t => { Notes.addTask(t); text = ""; } }
                Repeater { model: Notes.tasks.filter(t => !t.done).slice(0, 4); Tap { id: tr; required property var modelData; flat: true; width: parent.width; height: th.px(28); radius: th.radiusS; onClicked: Notes.toggle(modelData.id); Icon { height: parent.height; icon: "radio_button_unchecked"; size: 18; color: tr.modelData.star ? th.warn : th.sub } Txt { x: th.px(26); width: parent.width - x; height: parent.height; text: tr.modelData.text; size: 12.5 } } }
                Txt { visible: !Notes.open; text: "All clear"; size: 12.5; color: th.sub; height: th.px(30) } }
        }
    }
    Component { id: system
        DCard {
            part: "dash/system"
            height: th.px(212); order: 4; title: "System"
            Row { anchors.horizontalCenter: parent.horizontalCenter; spacing: th.px(10); Repeater { model: [[Stats.cpu, "CPU", th.accent], [Stats.mem, "Mem", th.accent2], [Stats.temp / 100, "°C", Stats.temp > 80 ? th.bad : th.good]]; Item { required property var modelData; width: th.px(72); height: th.px(76); Ring { width: parent.width; height: width; thickness: 7; value: modelData[0]; tone: modelData[2] } Column { anchors.centerIn: parent; anchors.verticalCenterOffset: -2; Txt { anchors.horizontalCenter: parent.horizontalCenter; text: Math.round(modelData[0] * 100); display: true; size: 22; height: th.px(22) } Txt { anchors.horizontalCenter: parent.horizontalCenter; text: modelData[1]; size: 10; color: th.sub; height: th.px(11) } } } } }
            Graph { y: th.px(88); width: parent.width; height: th.px(68); values: Stats.cpuPast; values2: Stats.memPast }
        }
    }
    Component { id: focus
        DCard {
            part: "dash/focus"
            height: th.px(212); order: 5; title: Timers.pomo ? Timers.phase === "work" ? "Focus, round " + Timers.round : "Break" : "Focus"
            Item { anchors.horizontalCenter: parent.horizontalCenter; width: th.px(108); height: width; Ring { anchors.fill: parent; thickness: 8; value: Timers.pomo ? Timers.left / Timers.total : 1 } Txt { anchors.centerIn: parent; text: Timers.clock(Timers.left); display: true; size: 32 } }
            Row { y: th.px(118); anchors.horizontalCenter: parent.horizontalCenter; spacing: th.px(6); IconBtn { size: 36; active: true; fill: true; icon: Timers.pomo && !Timers.paused ? "pause" : "play_arrow"; onClicked: Timers.pause() } IconBtn { size: 36; fill: true; icon: "skip_next"; enabledTap: Timers.pomo; onClicked: Timers.skip() } IconBtn { size: 36; fill: true; icon: "stop"; enabledTap: Timers.pomo; onClicked: Timers.stop() } }
        }
    }
    Component { id: fun
        DCard {
            part: "dash/fun"
            height: th.px(112); order: 6; title: "Fun and handy"
            Flow { id: fl; readonly property int n: Math.max(1, Config.list(Config.o.parts.dashFun).length); width: parent.width; spacing: th.px(8); Repeater { model: Config.list(Config.o.parts.dashFun).map(i => Actions.get(i)).filter(a => a); Tap { id: q; required property var modelData; width: Math.max(th.px(56), (fl.width - (fl.n - 1) * th.px(8)) / fl.n - 0.1); height: th.px(58); radius: th.corner("tile", th.radiusM, height); kind: "tile"; onClicked: { Panels.close(); modelData.run(); } Icon { anchors.horizontalCenter: parent.horizontalCenter; y: th.px(8); icon: q.modelData.icon; size: 22 } Txt { y: th.px(35); width: parent.width - 4; x: 2; horizontalAlignment: Text.AlignHCenter; text: q.modelData.short ?? q.modelData.name; size: 11; color: th.sub } } } }
        }
    }
    Blocks {
        width: h.width; path: "parts.dashHome"; base: "dash"
        kit: ({ hello, music, weather, todo, system, focus, fun })
        shares: ({ music: 0.5, weather: 0.5, todo: 1 / 3, system: 1 / 3, focus: 1 / 3 })
    }
}

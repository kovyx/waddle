import QtQuick
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
Column {
    id: pg
    width: parent?.width ?? 0
    component Tiles: Flow {
        id: fl
        property string path; property var list
        width: parent?.width ?? 0; spacing: th.px(8); bottomPadding: th.px(10)
        Repeater { model: fl.list; Tap { id: ti; required property var modelData; readonly property bool sel: Config.get(fl.path) === modelData[0]; width: th.px(126); height: th.px(84); radius: th.corner("card", th.radiusM, height); fillColor: "#1a1d2b"; border.width: sel ? 3 : 1; border.color: sel ? th.accent : th.outline; clip: true; onClicked: Config.set(fl.path, modelData[0])
            Fx { anchors { fill: parent; margins: 3 } visible: kind !== ""; kind: ti.modelData[2] ?? ""; running: ti.hovered || ti.sel; beat: false; speed: 1 } Icon { visible: !!ti.modelData[3]; anchors.centerIn: parent; anchors.verticalCenterOffset: -th.px(8); icon: ti.modelData[3] ?? ""; size: 28; color: "#ffffff" } Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom; margins: 3 } height: th.px(24); color: "#99000000"; Txt { anchors.centerIn: parent; text: ti.modelData[1]; size: 11.5; font.weight: Font.DemiBold; color: "#ffffff" } } } }
    }
    Group {
        title: "Over the wallpaper"
        Opt { title: "Weather and magic"; desc: "By season: snow in winter, petals in spring, fireflies in summer, rain in autumn. With a city set, it copies the real weather"; words: "effects sky snow rain stars fireflies petals bubbles aurora glass"
            below: Tiles { path: "effects.sky"; list: [["off", "Off", "", "block"], ["auto", "By season", "", "calendar_month"], ["rain", "Rain", "rain"], ["glass", "Rain on glass", "", "water_drop"], ["snow", "Snow", "snow"], ["stars", "Shooting stars", "stars"], ["fireflies", "Fireflies", "fireflies"], ["petals", "Petals", "petals"], ["bubbles", "Bubbles", "bubbles"], ["aurora", "Aurora", "aurora"]] } }
        OptSlide { title: "How much"; path: "effects.amount"; from: 0.3; to: 2; step: 0.1; shows: 100; unit: "%" }
    }
    Group {
        title: "Screen"
        OptToggle { title: "Edges glow with the music"; path: "effects.glow"; words: "bass visualizer light" }
        OptToggle { title: "Rounded screen corners"; path: "effects.roundScreen" }
        OptSlide { title: "How round"; path: "effects.roundSize"; from: 6; to: 60; unit: " px"; on: Config.o.effects.roundScreen }
        Opt { title: "Screen filter"; desc: "Changes everything you see. Goes away by itself after 12 seconds unless you keep it"; words: "shader crt old tv black white sepia invert"
            below: Flow { width: parent.width; spacing: th.px(6); bottomPadding: th.px(8); Repeater { model: Modes.filters; Btn { required property var modelData; height: th.px(32); icon: modelData.icon; text: modelData.t; primary: Modes.filter === modelData.v; onClicked: Modes.setFilter(modelData.v) } } } }
        Opt { title: "Party mode"; desc: "All colours go round and round, faster with the bass"; words: "rainbow rgb disco"; Toggle { checked: Modes.party; onToggled: on => Modes.party = on } }
    }
    Group {
        title: "Screensaver"
        Opt { title: "Which one"; words: "saver idle dvd warp matrix"; Btn { text: "Try it"; icon: "play_arrow"; onClicked: { Panels.settingsOpen = false; Modes.saver = true; } }
            below: Tiles { path: "effects.saver"; list: [["tux", "Bouncing Tux", "live-aurora"], ["warp", "Warp speed", "live-warp"], ["matrix", "Matrix", "live-matrix"], ["clock", "Clock in space", "live-nebula"]] } }
        OptSlide { title: "Starts after"; path: "effects.saverMinutes"; to: 60; unit: " min"; zero: "never" }
    }
    Group {
        title: "Hot corners"
        Repeater { model: [["hotTL", "Top left"], ["hotTR", "Top right"], ["hotBL", "Bottom left"], ["hotBR", "Bottom right"]]; Opt { id: h; required property var modelData; title: modelData[1]; path: "effects." + modelData[0]; words: "hot corner"
            Row { spacing: th.px(6); readonly property var ids: ["", "overview", "launcher", "controls", "dash", "lyrics", "saver", "lock", "radial", "shot", "session"]; id: rr; IconBtn { size: 30; icon: "chevron_left"; onClicked: h.put(rr.ids[(rr.ids.indexOf(h.value) + rr.ids.length - 1) % rr.ids.length]) } Txt { width: th.px(150); height: th.px(30); horizontalAlignment: Text.AlignHCenter; size: 12.5; font.weight: Font.DemiBold; text: h.value ? Actions.get(h.value)?.name ?? h.value : "Nothing" } IconBtn { size: 30; icon: "chevron_right"; onClicked: h.put(rr.ids[(rr.ids.indexOf(h.value) + 1) % rr.ids.length]) } } } }
    }
}

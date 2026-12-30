import QtQuick
import qs.config
import qs.services
import qs.widgets
import qs.modules.bar
import qs.modules.desktop
// Where things are and what is on them
Column {
    id: pg
    width: parent?.width ?? 0; spacing: th.px(4)
    readonly property string s: Custom.surface
    readonly property bool panel: ["controls", "launcher", "notifications", "calendar", "media", "dash", "keys", "arcade"].includes(s) || s === "wallpaper" && Config.o.wallpaper.picker === "grid"
    readonly property var acts: Actions.all.map(a => ({ id: a.id, name: a.short ?? a.name, icon: a.icon }))
    function names(set: string): var { const n = Custom.blockNames[set] ?? {}; return Object.keys(n).map(k => ({ id: k, name: n[k], icon: "add" })); }
    // Always about the whole surface, also while a part of it is picked
    component W: CSlide { property string skey; readonly property var own: Skins.styles[pg.s]?.[skey]; value: own ?? 1; mine: own !== undefined; function put(v: var): void { Custom.write(pg.s, skey, v); } function undo(): void { Custom.write(pg.s, skey, undefined); } }
    component P: CPick { property string skey; readonly property var own: Skins.styles[pg.s]?.[skey]; value: own; mine: own !== undefined; none: "auto"; function put(v: var): void { Custom.write(pg.s, skey, v); } function undo(): void { Custom.write(pg.s, skey, undefined); } }
    component Hint: Row { property string t; width: pg.width; spacing: th.px(8); Icon { icon: "touch_app"; size: 18; color: th.accent; anchors.verticalCenter: parent.verticalCenter } Txt { width: parent.width - th.px(30); text: parent.t; size: 12; color: th.sub; wrapMode: Text.Wrap; maximumLineCount: 4 } }
    Hint { visible: ["controls", "bar", "dash", "calendar", "media", "session", "dock"].includes(pg.s); t: pg.s === "controls" ? "Drag tiles, buttons and whole blocks where you want them. The cross takes one off, the arrows change its width, the grip moves the block." : pg.s === "bar" ? "Drag things along the bar, also from one end to the other. The cross takes one off." : pg.s === "dock" ? "Drag pinned apps to put them in order." : "Drag parts to put them in order. The cross takes one off." }

    Part {
        visible: pg.panel || pg.s === "session"; title: "The panel"
        W { visible: pg.panel; title: "Width"; skey: "width"; from: 0.6; to: 1.8; step: 0.05; shows: 100; unit: "%" }
        P { visible: pg.panel; title: "Where it opens"; skey: "place"; columns: 5; options: [{ v: "auto", t: "Usual" }, { v: "left", t: "Left" }, { v: "center", t: "Centre" }, { v: "right", t: "Right" }, { v: "middle", t: "Middle" }] }
        P { visible: pg.panel; title: "How it opens"; skey: "entrance"; columns: 5; options: [{ v: "auto", t: "Usual" }, { v: "pop", t: "Pop" }, { v: "unfold", t: "Unfold" }, { v: "slide", t: "Slide" }, { v: "fade", t: "Fade" }] }
        Txt { visible: pg.s === "session"; text: "It fills the screen"; size: 12; color: th.sub; height: th.px(26) }
    }
    Part {
        visible: pg.s === "controls"; title: "Tiles"
        CPick { title: "Style"; path: "parts.tileStyle"; columns: 3; options: [{ v: "row", t: "Wide", i: "view_agenda" }, { v: "tall", t: "Tall", i: "grid_view" }, { v: "icon", t: "Icon only", i: "apps" }] }
        CSlide { title: "In a row"; path: "parts.tileColumns"; from: 1; to: 6; step: 1 }
        CSlide { title: "Height"; path: "parts.tileHeight"; from: 36; to: 120; step: 2; unit: " px" }
        CSlide { title: "Between blocks"; path: "parts.gap"; to: 32; step: 1; unit: " px" }
        CSlide { title: "Around them"; path: "parts.inset"; to: 40; step: 1; unit: " px" }
    }
    Tray { visible: pg.s === "controls"; title: "Add a block"; path: "parts.controls"; every: pg.names("controls") }
    Part {
        visible: pg.s === "controls"; title: "Add a widget"
        Flow {
            width: parent.width; spacing: th.px(5)
            Repeater { model: Kinds.all; Btn { id: kb; required property var modelData; readonly property var here: Config.list(Config.o.parts.controls).filter(i => i.startsWith("w:" + modelData.t + ":")).length; height: th.px(30); icon: modelData.icon; text: modelData.name; enabledTap: here < modelData.styles.length
                onClicked: { const l = Config.list(Config.o.parts.controls); for (let i = 0; i < modelData.styles.length; i++) if (!l.includes("w:" + modelData.t + ":" + i)) { Custom.add("parts.controls", "w:" + modelData.t + ":" + i); return; } } } }
        }
    }
    Tray { visible: pg.s === "controls"; title: "Add a tile"; path: "parts.tiles"; every: [...Quick.all.filter(t => t.show).map(t => ({ id: t.id, name: t.name, icon: t.icon })), ...pg.acts.filter(a => !["wifi", "bluetooth", "dnd", "night", "dark", "caffeine"].includes(a.id)).map(a => ({ id: "a:" + a.id, name: a.name, icon: a.icon }))] }
    Tray { visible: pg.s === "controls"; title: "Add a shortcut"; path: "parts.shortcuts"; every: pg.acts }
    Tray { visible: pg.s === "controls"; title: "Add a button at the top"; path: "parts.head"; every: pg.acts }
    Tray { visible: pg.s === "calendar"; title: "Add a part"; path: "parts.calendar"; every: pg.names("calendar") }
    Tray { visible: pg.s === "media"; title: "Add a part"; path: "parts.media"; every: pg.names("media") }
    Tray { visible: pg.s === "session"; title: "Add a button"; path: "parts.session"; every: pg.names("session") }
    Tray { visible: pg.s === "dash"; title: "Add a card to Home"; path: "parts.dashHome"; every: pg.names("dash") }
    Tray { visible: pg.s === "dash"; title: "Add a page"; path: "parts.dashTabs"; every: [{ id: "home", name: "Home" }, { id: "notes", name: "Notes" }, { id: "time", name: "Time" }, { id: "weather", name: "Weather" }, { id: "system", name: "System" }, { id: "usage", name: "Screen time" }, { id: "trophies", name: "Trophies" }] }
    Tray { visible: pg.s === "dash"; title: "Add to Fun and handy"; path: "parts.dashFun"; every: pg.acts }

    Part {
        id: bp
        visible: pg.s === "bar"; title: "Bar"
        CPick { title: "Shape"; path: "bar.layout"; columns: 3; options: [{ v: "islands", t: "Islands" }, { v: "floating", t: "Floating" }, { v: "docked", t: "Edge to edge" }] }
        CPick { title: "Where"; path: "bar.position"; columns: 2; options: [{ v: "top", t: "Top" }, { v: "bottom", t: "Bottom" }] }
        CSlide { title: "Height"; path: "bar.height"; from: 24; to: 72; step: 1; unit: " px" }
        CPick { title: "Workspaces"; path: "bar.workspaceStyle"; columns: 3; options: [{ v: "numbers", t: "Numbers" }, { v: "dots", t: "Dots" }, { v: "icons", t: "App icons" }] }
        CSwitch { title: "Words next to icons"; path: "bar.labels" }
        CSwitch { title: "Hide when not in use"; path: "bar.autohide" }
    }
    Part {
        id: ba
        visible: pg.s === "bar"; title: "Add to the bar"
        property string side: "right"
        readonly property var used: [...Config.list(Config.o.bar.left), ...Config.list(Config.o.bar.center), ...Config.list(Config.o.bar.right)]
        Segments { options: [{ v: "left", t: "Left" }, { v: "center", t: "Middle" }, { v: "right", t: "Right" }]; value: ba.side; onPicked: v => ba.side = v }
        Item { width: 1; height: th.px(5) }
        Flow { width: parent.width; spacing: th.px(5); Repeater { model: Items.all.filter(i => !ba.used.includes(i.id)); Btn { required property var modelData; height: th.px(30); icon: modelData.icon; text: modelData.name; onClicked: Custom.add("bar." + ba.side, modelData.id) } } }
    }
    Part {
        visible: pg.s === "island"; title: "Living island"
        CSwitch { title: "Use it"; path: "island.enabled" }
        CPick { title: "Style"; path: "island.style"; columns: 2; options: [{ v: "black", t: "Black" }, { v: "glass", t: "Glass" }] }
        CSwitch { title: "Opens when you point at it"; path: "island.hover" }
        CSwitch { title: "Notifications in it"; path: "island.notifications" }
        CSwitch { title: "Volume and brightness in it"; path: "island.osd" }
        CSwitch { title: "Lyrics instead of the title"; path: "island.lyrics" }
        CSwitch { title: "Dancing bars"; path: "island.bars" }
    }
    Part {
        visible: pg.s === "dock"; title: "Dock"
        CSwitch { title: "Use it"; path: "dock.enabled" }
        CPick { title: "Where"; path: "dock.position"; columns: 3; options: [{ v: "auto", t: "Opposite the bar" }, { v: "bottom", t: "Bottom" }, { v: "top", t: "Top" }] }
        CSlide { title: "Icons"; path: "dock.iconSize"; from: 24; to: 80; step: 1; unit: " px" }
        CSlide { title: "Between them"; path: "dock.spacing"; to: 24; step: 1; unit: " px" }
        CSwitch { title: "Grows under the mouse"; path: "dock.magnify" }
        CSlide { title: "How much"; path: "dock.magnifyScale"; from: 1; to: 2; step: 0.05; shows: 100; unit: "%" }
        CSwitch { title: "Dots under open apps"; path: "dock.dots" }
        CSwitch { title: "Hide when not in use"; path: "dock.autohide" }
    }
    Part {
        visible: pg.s === "launcher"; title: "Launcher"
        CPick { title: "Where"; path: "launcher.position"; columns: 2; options: [{ v: "center", t: "Centre" }, { v: "bar", t: "At the bar" }] }
        CSlide { title: "Rows"; path: "launcher.visibleRows"; from: 3; to: 12; step: 1 }
    }
    Part {
        visible: pg.s === "popup"; title: "Popups"
        CPick { title: "Where"; path: "notifications.position"; columns: 3; options: [{ v: "top-left", t: "Top left" }, { v: "top-center", t: "Top" }, { v: "top-right", t: "Top right" }, { v: "bottom-left", t: "Bottom left" }, { v: "bottom-center", t: "Bottom" }, { v: "bottom-right", t: "Bottom right" }] }
        CSlide { title: "Width"; path: "notifications.width"; from: 260; to: 560; step: 10; unit: " px" }
        CSwitch { title: "In the living island instead"; path: "island.notifications" }
    }
    Part {
        visible: pg.s === "osd"; title: "Volume popup"
        CPick { title: "Where"; path: "osd.position"; columns: 4; options: [{ v: "bottom", t: "Bottom" }, { v: "top", t: "Top" }, { v: "left", t: "Left" }, { v: "right", t: "Right" }] }
        CSwitch { title: "In the living island instead"; path: "island.osd" }
    }
    Part {
        visible: pg.s === "lock"; title: "Lock screen"
        CPick { title: "Style"; path: "lock.style"; columns: 3; options: [{ v: "poster", t: "Poster" }, { v: "centre", t: "Centred" }, { v: "plain", t: "Plain" }] }
        CSwitch { title: "Blurred picture"; path: "lock.blur" }
        CSwitch { title: "Song and lyrics"; path: "lock.showMedia" }
        CSwitch { title: "Weather"; path: "lock.showWeather" }
    }
    Part {
        visible: pg.s === "wallpaper"; title: "Wallpaper picker"
        CPick { title: "Style"; path: "wallpaper.picker"; columns: 2; options: [{ v: "carousel", t: "Carousel" }, { v: "grid", t: "Grid" }] }
    }
    Part {
        visible: pg.s === "widget"; title: "Widgets"
        Txt { width: parent.width; text: "Drag them on the desktop, scroll to resize, and add new ones from the box at the bottom."; size: 12; color: th.sub; wrapMode: Text.Wrap; maximumLineCount: 3 }
    }
    Part {
        visible: pg.s === "all"; title: "Everywhere"
        CSlide { title: "Gaps"; path: "appearance.gaps"; to: 30; step: 1; unit: " px" }
        CSwitch { title: "Thin edge lines"; path: "appearance.outline" }
        CSwitch { title: "Blur behind glass"; path: "appearance.blur" }
        CSlide { title: "Blur size"; path: "appearance.blurSize"; from: 1; to: 20; step: 1 }
        CSwitch { title: "Tux"; path: "appearance.penguin" }
    }
    Part {
        visible: pg.s === "all"; title: "Motion"
        CPick { title: "Panels open with"; path: "motion.entrance"; columns: 4; options: [{ v: "pop", t: "Pop" }, { v: "unfold", t: "Unfold" }, { v: "slide", t: "Slide" }, { v: "fade", t: "Fade" }] }
        CSlide { title: "Speed"; path: "motion.speed"; from: 0.3; to: 2.5; step: 0.05; shows: 100; unit: "%" }
    }
    Txt { visible: ["tooltip", "menu", "settings", "lyrics", "radial", "switcher", "overview", "notifications", "keys", "arcade"].includes(pg.s) && !pg.panel; width: parent.width; height: th.px(60); wrapMode: Text.Wrap; maximumLineCount: 3; text: "Nothing to move around here. Its colours and shape are under Look."; size: 12.5; color: th.sub; horizontalAlignment: Text.AlignHCenter }
    readonly property var lists: ({ controls: ["controls", "tiles", "shortcuts", "head", "sizes", "tileColumns", "tileStyle", "tileHeight", "gap", "inset"].map(k => "parts." + k), calendar: ["parts.calendar"], media: ["parts.media"], session: ["parts.session"], dash: ["parts.dashHome", "parts.dashTabs", "parts.dashFun"], bar: ["bar.left", "bar.center", "bar.right", "bar.height", "bar.layout"] })[s] ?? []
    Btn { visible: pg.lists.some(p => !Config.same(Config.get(p), Config.def(p))); anchors.horizontalCenter: parent.horizontalCenter; icon: "undo"; text: "Put the layout back"; onClicked: { for (const p of pg.lists) Config.reset(p); } }
    Item { width: 1; height: th.px(6) }
}

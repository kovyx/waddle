import QtQuick
import qs.config
import qs.widgets
import qs.modules.bar
Column {
    id: pg
    width: parent?.width ?? 0
    readonly property var b: Config.o.bar
    readonly property var i: Config.o.island
    Group {
        title: "Bar"
        OptPick { title: "Position"; path: "bar.position"; options: [{ v: "top", t: "Top" }, { v: "bottom", t: "Bottom" }] }
        OptPick { title: "Layout"; path: "bar.layout"; words: "floating docked islands"; options: [{ v: "islands", t: "Islands" }, { v: "floating", t: "Floating" }, { v: "docked", t: "Edge to edge" }] }
        OptSlide { title: "Height"; path: "bar.height"; from: 28; to: 60; unit: " px" }
        OptToggle { title: "Hide when not in use"; desc: "Touch the screen edge to bring it back"; path: "bar.autohide"; words: "autohide" }
        OptPick { title: "Screens"; path: "bar.screens"; words: "monitor"; options: [{ v: "all", t: "All" }, { v: "first", t: "First only" }] }
    }
    Group {
        title: "Living island"
        OptToggle { title: "Use it"; desc: "Takes the place of the clock, song and lyrics in the middle of the bar"; path: "island.enabled"; words: "dynamic notch morph" }
        OptPick { title: "Style"; path: "island.style"; on: pg.i.enabled; options: [{ v: "black", t: "Black" }, { v: "glass", t: "Glass" }] }
        OptToggle { title: "Open when you point at it"; desc: "Otherwise with a click"; path: "island.hover"; on: pg.i.enabled }
        OptToggle { title: "Notifications"; desc: "One at a time. Off: the usual popups"; path: "island.notifications"; on: pg.i.enabled }
        OptToggle { title: "Volume and brightness"; path: "island.osd"; on: pg.i.enabled }
        OptToggle { title: "Charger"; path: "island.charging"; on: pg.i.enabled }
        OptToggle { title: "New song"; path: "island.song"; on: pg.i.enabled }
        OptToggle { title: "Lyrics instead of the title"; path: "island.lyrics"; on: pg.i.enabled }
        OptToggle { title: "Dancing bars"; path: "island.bars"; on: pg.i.enabled; words: "visualizer cava" }
    }
    Group {
        title: "What is on it"
        Opt { title: "Items"; desc: "Move items up and down, or to another side"; words: "widgets order " + Items.all.map(i => i.name).join(" "); below: Zones { width: parent.width } }
    }
    Group {
        title: "Items"
        OptPick { title: "Workspaces"; path: "bar.workspaceStyle"; options: [{ v: "numbers", t: "Numbers" }, { v: "dots", t: "Dots" }, { v: "icons", t: "App icons" }] }
        OptSlide { title: "Workspaces always shown"; path: "bar.workspaceCount"; from: 1; to: 10 }
        OptToggle { title: "Scroll to switch workspace"; path: "bar.workspaceScroll" }
        OptToggle { title: "Labels"; desc: "Text next to network, volume and the gauges"; path: "bar.labels" }
        OptToggle { title: "Battery percentage"; path: "bar.batteryPercent" }
        OptToggle { title: "Temperature"; desc: "A third gauge next to CPU and memory"; path: "bar.resourceTemp" }
        OptSlide { title: "Refresh CPU and memory every"; path: "bar.resourceInterval"; from: 1; to: 30; unit: " s" }
        OptToggle { title: "Always show the keyboard layout"; desc: "Otherwise only with two or more layouts"; path: "bar.layoutAlways" }
        OptSlide { title: "Longest window title"; path: "bar.titleWidth"; from: 80; to: 600; step: 10; unit: " px" }
        OptSlide { title: "Longest song title"; path: "bar.mediaWidth"; from: 60; to: 400; step: 10; unit: " px" }
        OptToggle { title: "Tooltips"; path: "bar.tooltips" }
    }
}

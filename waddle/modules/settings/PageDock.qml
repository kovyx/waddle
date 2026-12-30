import QtQuick
import qs.config
import qs.services
import qs.widgets
Column {
    id: pg
    width: parent?.width ?? 0
    readonly property var d: Config.o.dock
    Group {
        title: "Dock"
        OptToggle { title: "Show the dock"; desc: pg.d.enabled ? "Turn off to remove it completely" : "Removed. Turn on to bring it back"; path: "dock.enabled"; words: "remove hide disable delete" }
        OptPick { title: "Position"; path: "dock.position"; on: pg.d.enabled; options: [{ v: "auto", t: "Opposite the bar" }, { v: "bottom", t: "Bottom" }, { v: "top", t: "Top" }] }
        OptPick { title: "Screens"; path: "dock.screens"; words: "monitor"; on: pg.d.enabled; options: [{ v: "all", t: "All" }, { v: "first", t: "First only" }] }
        OptToggle { title: "Hide behind windows"; desc: "Shows on an empty desktop, or when you touch the edge"; path: "dock.autohide"; words: "autohide"; on: pg.d.enabled }
        OptSlide { title: "Wait before hiding"; path: "dock.hideDelay"; to: 3000; step: 50; unit: " ms"; words: "autohide delay"; on: pg.d.enabled && pg.d.autohide }
    }
    Group {
        title: "Dock look"
        OptSlide { title: "Icon size"; path: "dock.iconSize"; from: 28; to: 72; unit: " px"; on: pg.d.enabled }
        OptSlide { title: "Space between icons"; path: "dock.spacing"; to: 24; unit: " px"; on: pg.d.enabled }
        OptSlide { title: "Distance from the edge"; path: "dock.edgeGap"; words: "gap margin"; to: 40; unit: " px"; on: pg.d.enabled }
        OptToggle { title: "Magnify under the pointer"; path: "dock.magnify"; on: pg.d.enabled }
        OptSlide { title: "Magnify by"; path: "dock.magnifyScale"; from: 1.05; to: 1.8; step: 0.05; shows: 100; unit: "%"; on: pg.d.enabled && pg.d.magnify }
        OptToggle { title: "Dots under open apps"; path: "dock.dots"; words: "indicator running"; on: pg.d.enabled }
        OptCorner { key: "dock"; title: "Dock corners"; big: true; on: pg.d.enabled }
        OptCorner { key: "dockMenu"; title: "Dock menu corners"; on: pg.d.enabled }
        OptCorner { key: "dockDot"; title: "Dot corners"; on: pg.d.enabled && pg.d.dots }
    }
    Group {
        title: "Apps in the dock"
        OptToggle { title: "Launcher button"; path: "dock.launcherButton"; words: "tux"; on: pg.d.enabled }
        OptToggle { title: "Show running apps"; desc: "Not only pinned ones"; path: "dock.showRunning"; on: pg.d.enabled }
        Opt { title: "Pinned apps"; path: "dock.pinned"; words: "order add remove favourites"; on: pg.d.enabled; below: Pins { width: parent.width; enabled: pg.d.enabled; opacity: enabled ? 1 : 0.45 } }
    }
}

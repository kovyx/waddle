import QtQuick
import qs.config
import qs.widgets
// Hyprland's own windows: how they open, their borders and their shadow
Column {
    id: pg
    width: parent?.width ?? 0
    readonly property var s: Config.o.system
    readonly property var w: Config.o.windows
    Group {
        title: "Windows"
        OptToggle { title: "Match windows to Waddle"; desc: "Off: Waddle leaves Hyprland's gaps, rounding, blur and animations alone"; path: "system.manageHyprland"; words: "hyprland" }
    }
    Group {
        title: "Animations"
        OptPick { title: "Opening and closing"; path: "windows.open"; on: pg.s.manageHyprland; words: "animation popin bounce"; options: [{ v: "jelly", t: "Jelly" }, { v: "glide", t: "Glide" }, { v: "slide", t: "Slide" }, { v: "zoom", t: "Zoom" }, { v: "fade", t: "Fade" }, { v: "none", t: "None" }, { v: "keep", t: "My config" }] }
        OptPick { title: "Switching workspace"; path: "windows.workspaces"; on: pg.s.manageHyprland; words: "animation desktop"; options: [{ v: "slide", t: "Slide" }, { v: "slidevert", t: "Up and down" }, { v: "slidefade", t: "Slide and fade" }, { v: "fade", t: "Fade" }, { v: "none", t: "None" }, { v: "keep", t: "My config" }] }
        OptSlide { title: "Speed"; path: "windows.speed"; from: 0.4; to: 3; step: 0.1; unit: "x"; on: pg.s.manageHyprland }
    }
    Group {
        title: "Borders"
        OptToggle { title: "Coloured borders"; path: "system.hyprBorders"; on: pg.s.manageHyprland }
        OptPick { title: "Style"; path: "windows.border"; on: pg.s.manageHyprland && pg.s.hyprBorders; words: "gradient rainbow rotate"; options: [{ v: "solid", t: "One colour" }, { v: "blend", t: "Two colours" }, { v: "spin", t: "Spinning" }] }
        OptSlide { title: "One turn takes"; desc: "Spinning redraws all the time, so it costs some battery"; path: "windows.spinTime"; from: 2; to: 30; unit: " s"; on: pg.s.manageHyprland && pg.s.hyprBorders && pg.w.border === "spin" }
        OptSlide { title: "Width"; path: "system.hyprBorder"; to: 6; unit: " px"; on: pg.s.manageHyprland && pg.s.hyprBorders }
    }
    Group {
        title: "Depth"
        OptPick { title: "Shadow"; path: "windows.shadow"; on: pg.s.manageHyprland; words: "glow neon"; options: [{ v: "off", t: "Off" }, { v: "soft", t: "Soft" }, { v: "glow", t: "Glow" }] }
        OptToggle { title: "Dim windows you are not using"; path: "windows.dim"; on: pg.s.manageHyprland; words: "inactive focus" }
        OptSlide { title: "How much"; path: "windows.dimAmount"; from: 0.05; to: 0.6; step: 0.05; on: pg.s.manageHyprland && pg.w.dim }
        OptSlide { title: "See-through when not in use"; desc: "1 is solid"; path: "windows.seeThrough"; from: 0.5; to: 1; step: 0.05; on: pg.s.manageHyprland; words: "inactive opacity transparent" }
    }
}

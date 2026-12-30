import QtQuick
import qs.config
import qs.services
import qs.widgets
Column {
    id: pg
    width: parent?.width ?? 0
    Group {
        title: "Wallpaper"
        Opt { title: "Pick a wallpaper"; desc: Wall.nameOf(Wall.main); words: "background picture"; Btn { text: "Open picker"; icon: "wallpaper"; primary: true; onClicked: Panels.open("wallpaper") } }
        OptText { title: "Folder"; path: "wallpaper.folder" }
        OptPick { title: "Picker"; path: "wallpaper.picker"; words: "carousel grid choose"; options: [{ v: "carousel", t: "Big cards" }, { v: "grid", t: "Grid" }] }
        OptPick { title: "Transition"; path: "wallpaper.transition"; options: [{ v: "splash", t: "Splash" }, { v: "slide", t: "Slide" }, { v: "fade", t: "Fade" }, { v: "none", t: "None" }] }
        OptSlide { title: "Transition length"; path: "wallpaper.duration"; from: 200; to: 3000; step: 100; unit: " ms" }
        OptSlide { title: "Change it by itself"; desc: "A random one from the folder"; path: "wallpaper.slideshow"; words: "slideshow random"; to: 120; step: 5; unit: " min"; zero: "never" }
        OptToggle { title: "Slide with workspaces"; path: "wallpaper.parallax"; words: "parallax move" }
        OptToggle { title: "Slow zoom"; desc: "The picture breathes a little"; path: "wallpaper.drift"; words: "ken burns" }
        OptToggle { title: "Let Waddle draw the wallpaper"; desc: "Turn off if you use hyprpaper, swww or awww"; path: "wallpaper.manage" }
    }
}

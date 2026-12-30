import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.services
import qs.widgets
Column {
    id: pg
    width: parent?.width ?? 0
    readonly property var l: Config.o.login
    property bool installed: false
    Process { running: true; command: ["test", "-x", "/usr/share/waddle-login/login/greeter"]; onExited: code => pg.installed = code === 0 }
    Group {
        title: "Login screen"
        Opt { title: "Look at it now"; desc: "Opens over everything. Esc or Close ends it"; words: "preview test greeter"; Btn { text: "Preview"; icon: "play_arrow"; primary: true; onClicked: Quickshell.execDetached([Quickshell.shellPath("bin/waddle"), "login", "preview"]) } }
        Opt { title: pg.installed ? "Installed" : "Not installed yet"; desc: pg.installed ? "Changes here are copied over by themselves. To undo it, run: waddle login remove" : "Run this in a terminal: waddle login install"; words: "boot grub plymouth greetd ly" }
        OptPick { title: "Style"; path: "login.layout"; words: "layout"; options: [{ v: "poster", t: "Poster" }, { v: "centre", t: "Centre" }, { v: "side", t: "Side" }] }
        OptPick { title: "Colours"; path: "login.mode"; words: "dark light"; options: [{ v: "follow", t: "Same as desktop" }, { v: "dark", t: "Dark" }, { v: "light", t: "Light" }] }
        OptPick { title: "Weather"; path: "login.effect"; words: "snow rain stars effect"; options: [{ v: "auto", t: "Season" }, { v: "rain", t: "Rain" }, { v: "snow", t: "Snow" }, { v: "stars", t: "Stars" }, { v: "off", t: "Off" }] }
        OptText { title: "Greeting"; desc: "Empty follows the time of day"; path: "login.greeting" }
        OptText { title: "Your picture"; desc: "A square image works best. Empty uses ~/.face, or Tux"; path: "login.avatar"; words: "avatar face photo"; placeholder: "~/Pictures/me.png" }
    }
    Group {
        title: "Background"
        OptSlide { title: "Darken"; path: "login.dim"; to: 80; unit: "%" }
        OptSlide { title: "Blur behind the cards"; path: "login.blur"; to: 100; unit: "%" }
        OptToggle { title: "Slowly moving wallpaper"; path: "login.drift" }
        OptToggle { title: "Depth"; desc: "Layers follow the pointer a little"; path: "login.parallax"; words: "parallax" }
    }
    Group {
        title: "Logging in"
        OptToggle { title: "The boot logo flies into place"; path: "login.intro"; words: "arch animation" }
        OptToggle { title: "Only the clock until you type"; path: "login.cover" }
        OptToggle { title: "Shapes for the password"; desc: "Off shows plain dots"; path: "login.shapes" }
        OptText { title: "Keyboard layouts"; desc: "Like us or us,de. The first one is used at the start"; path: "login.layouts"; ok: t => /^[a-z]{2,}([,][a-z]{2,})*$/.test(t) }
        OptSlide { title: "Screen off after"; path: "login.screenOff"; to: 30; unit: " min"; zero: "never" }
    }
    Group {
        title: "Buttons"
        OptToggle { title: "Wi-Fi"; path: "login.showWifi" }
        OptToggle { title: "Battery"; path: "login.showBattery" }
        OptToggle { title: "Brightness"; path: "login.showBrightness" }
        OptToggle { title: "On-screen keyboard"; path: "login.showKeyboard"; words: "osk touch" }
        OptToggle { title: "Sleep, restart and shut down"; path: "login.showPower"; words: "power" }
    }
}

import QtQuick
import qs.config
import qs.services
import qs.widgets
Column {
    id: pg
    width: parent?.width ?? 0
    readonly property var i: Config.o.idle
    Group {
        title: "When you walk away"
        OptToggle { title: "Do something when idle"; path: "idle.enabled"; words: "timeout" }
        OptSlide { title: "Lock after"; path: "idle.lockMinutes"; to: 60; unit: " min"; zero: "never"; on: pg.i.enabled }
        OptSlide { title: "Screen off after"; path: "idle.screenOffMinutes"; to: 60; unit: " min"; zero: "never"; on: pg.i.enabled; words: "dpms" }
        OptSlide { title: "Suspend after"; path: "idle.suspendMinutes"; to: 120; step: 5; unit: " min"; zero: "never"; on: pg.i.enabled; words: "sleep" }
        OptToggle { title: "Only on battery"; path: "idle.onlyOnBattery"; on: pg.i.enabled }
        OptToggle { title: "Lock before sleep"; desc: "Also when you close the lid"; path: "idle.lockOnSleep"; words: "suspend" }
        Opt { title: "Keep awake for now"; words: "caffeine"; Toggle { checked: Idle.caffeine; onToggled: Idle.toggleCaffeine() } }
    }
    Group {
        title: "Lock screen"
        OptPick { title: "Style"; path: "lock.style"; options: [{ v: "poster", t: "Poster" }, { v: "centre", t: "Centre" }, { v: "plain", t: "Plain" }] }
        OptPick { title: "Weather"; path: "lock.effect"; words: "snow rain stars effect"; options: [{ v: "auto", t: "Season" }, { v: "rain", t: "Rain" }, { v: "snow", t: "Snow" }, { v: "stars", t: "Stars" }, { v: "off", t: "Off" }] }
        OptToggle { title: "Temperature"; path: "lock.showWeather" }
        OptText { title: "Greeting"; path: "lock.greeting" }
        OptToggle { title: "Blur the wallpaper"; path: "lock.blur" }
        OptToggle { title: "Media controls"; path: "lock.showMedia" }
        OptToggle { title: "Battery"; path: "lock.showBattery" }
        OptToggle { title: "Who called"; desc: "App icons and how many, never what they say"; path: "lock.showNotifications" }
        Opt { title: "Lock now"; desc: "Stuck? Ctrl+Alt+F3, log in, run: waddle unlock"; words: "test escape"; Btn { text: "Lock"; icon: "lock"; onClicked: Lock.lock() } }
    }
    Group {
        title: "Power"
        OptToggle { title: "Ask before shutting down"; desc: "Click twice for shutdown, restart and log out"; path: "system.confirmPower"; words: "confirm" }
        OptSlide { title: "Battery warning at"; path: "system.lowBattery"; from: 5; to: 40; unit: "%" }
    }
}

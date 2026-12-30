import QtQuick
import qs.config
import qs.services
import qs.widgets
Column {
    id: pg
    width: parent?.width ?? 0
    readonly property var n: Config.o.night
    readonly property var hhmm: t => /^([01]?\d|2[0-3]):[0-5]\d$/.test(t)
    Group {
        title: "Clock"
        OptToggle { title: "24-hour time"; path: "clock.use24h"; words: "am pm" }
        OptToggle { title: "Seconds"; desc: "Redraws the bar every second"; path: "clock.seconds" }
        OptToggle { title: "Date in the bar"; path: "clock.showDate" }
        OptText { title: "Date format"; desc: "Now: " + Clock.date; path: "clock.dateFormat"; wide: 160 }
        OptPick { title: "Week starts on"; path: "clock.firstDay"; options: [{ v: 1, t: "Monday" }, { v: 0, t: "Sunday" }, { v: 6, t: "Saturday" }] }
        OptToggle { title: "Week numbers"; path: "clock.weekNumbers" }
    }
    Group {
        title: "Night light"
        Opt { title: "On now"; desc: Night.available ? "" : "Needs hyprsunset"; words: "blue light"; on: Night.available; Toggle { checked: Night.on; onToggled: Night.toggle() } }
        OptSlide { title: "Warmth"; path: "night.temperature"; from: 2500; to: 6000; step: 100; unit: " K" }
        OptToggle { title: "On a schedule"; path: "night.schedule" }
        OptText { title: "From"; path: "night.from"; wide: 90; on: pg.n.schedule; ok: pg.hhmm }
        OptText { title: "To"; path: "night.to"; wide: 90; on: pg.n.schedule; ok: pg.hhmm }
    }
    Group {
        title: "Sound"
        OptSlide { title: "Volume step"; path: "audio.step"; from: 1; to: 20; unit: "%" }
        OptToggle { title: "Allow over 100%"; desc: "Up to 150%. Can distort"; path: "audio.overdrive"; words: "volume boost" }
        OptToggle { title: "Visualizer"; desc: "Dancing bars in the media panel, only while it is open"; path: "audio.visualizer"; words: "cava" }
    }
}

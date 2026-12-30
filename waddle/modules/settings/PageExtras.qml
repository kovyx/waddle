import QtQuick
import qs.config
import qs.services
import qs.widgets
Column {
    id: pg
    width: parent?.width ?? 0
    readonly property var pie: Config.list(Config.o.extras.radial)
    Group {
        title: "Focus timer"
        OptSlide { title: "Work"; path: "timers.work"; words: "pomodoro"; from: 5; to: 120; step: 5; unit: " min" }
        OptSlide { title: "Break"; path: "timers.rest"; from: 1; to: 45; unit: " min" }
        OptSlide { title: "Long break"; path: "timers.longRest"; from: 5; to: 90; step: 5; unit: " min" }
        OptSlide { title: "Rounds before a long break"; path: "timers.rounds"; from: 2; to: 10 }
        OptToggle { title: "Start the next part by itself"; path: "timers.autoNext" }
        OptToggle { title: "Do not disturb while working"; path: "timers.focusMode" }
        OptToggle { title: "Alarm sound"; path: "timers.sound" }
    }
    Group {
        title: "Radial menu"
        Opt { title: "What is on it"; desc: "Super+R. Click to add or remove, up to 10"; words: "pie menu"
            below: Flow { width: parent.width; spacing: th.px(6); bottomPadding: th.px(8); Repeater { model: Actions.all; Btn { required property var modelData; height: th.px(30); icon: modelData.icon; text: modelData.short ?? modelData.name; primary: pg.pie.includes(modelData.id); onClicked: { if (pg.pie.includes(modelData.id)) Config.set("extras.radial", pg.pie.filter(x => x !== modelData.id)); else if (pg.pie.length < 10) Config.set("extras.radial", [...pg.pie, modelData.id]); } } } } }
    }
    Group {
        title: "World clock"
        Repeater { model: Config.list(Config.o.extras.cities); Opt { required property string modelData; title: modelData.split("/").pop().replace(/_/g, " "); desc: modelData; words: "city zone"; IconBtn { icon: "delete"; onClicked: Config.set("extras.cities", Config.list(Config.o.extras.cities).filter(z => z !== modelData)) } } }
        Opt { title: "Add a city"; desc: "Like Europe/Paris or Asia/Seoul"; words: "time zone"; Field { width: th.px(230); icon: "public"; placeholder: "Europe/Paris"; onAccepted: t => { if (/^[A-Z][\w+-]*(\/[\w+-]+)+$/.test(t.trim())) { Config.set("extras.cities", [...Config.list(Config.o.extras.cities), t.trim()]); text = ""; } } } }
    }
    Group {
        title: "Other"
        OptToggle { title: "Interface sounds"; path: "extras.sounds"; words: "audio click" }
        OptSlide { title: "Their volume"; path: "extras.soundVolume"; to: 100; step: 5; unit: "%"; on: Config.o.extras.sounds }
        OptToggle { title: "Count screen time"; desc: "Which app has the focus and for how long. Stays on this computer"; path: "extras.screenTime"; words: "usage privacy" }
        OptToggle { title: "Trophies"; path: "extras.trophies"; words: "achievements" }
        Opt { title: "Start trophies and high scores over"; words: "reset"; Btn { text: "Start over"; onClicked: Trophies.wipe() } }
    }
}

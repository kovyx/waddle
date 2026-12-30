import QtQuick
import qs.config
import qs.services
import qs.widgets
Column {
    width: parent?.width ?? 0
    Group {
        title: "Weather"
        OptText { title: "City"; desc: Weather.ready ? Weather.place + ": " + Weather.temp + ", " + Weather.text : Weather.on ? Weather.text : "Looked up on open-meteo.com. Empty means nothing is sent"; path: "weather.city"; words: "forecast temperature location"; placeholder: "Oslo" }
        OptPick { title: "Degrees"; path: "weather.fahrenheit"; options: [{ v: false, t: "Celsius" }, { v: true, t: "Fahrenheit" }] }
    }
    Group {
        title: "Lyrics"
        OptToggle { title: "Lyrics that follow the song"; desc: "Asks lrclib.net and sends it the title, artist and length of what you play"; path: "lyrics.online"; words: "karaoke spotify words sing" }
        OptSlide { title: "Text size"; path: "lyrics.size"; from: 16; to: 60; step: 2; unit: " px" }
        OptSlide { title: "Shift"; desc: "If the words come too early or late"; path: "lyrics.offset"; from: -5; to: 5; step: 0.25; unit: " s" }
        Opt { title: "Full-screen lyrics"; desc: "Super+Y, or click the lyrics on the bar"; words: "open"; Btn { text: "Open"; icon: "lyrics"; onClicked: { Panels.settingsOpen = false; Panels.open("lyrics"); } } }
    }
}

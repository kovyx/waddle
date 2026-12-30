import QtQuick
import qs.config
// Snow, rain or stars over the wallpaper
Item {
    id: k
    property string kind: "off"
    readonly property int month: new Date().getMonth()
    readonly property string now: kind !== "auto" ? kind : month === 11 || month < 2 ? "snow" : month > 4 && month < 8 ? "stars" : "rain"
    clip: true
    Repeater {
        model: !Motion.moves ? 0 : k.now === "snow" ? 60 : k.now === "rain" ? 70 : k.now === "stars" ? 50 : 0
        Rectangle {
            id: p
            readonly property real r: Math.random()
            readonly property real r2: Math.random()
            readonly property bool star: k.now === "stars"
            readonly property bool rain: k.now === "rain"
            readonly property real start: Math.random()
            property real a: 0
            readonly property real t: (a + start) % 1
            width: rain ? 1.4 : star ? 1.5 + r * 2 : 2 + r * r * 6; height: rain ? 16 + r * 22 : width; radius: width / 2
            color: "#ffffff"; opacity: rain ? 0.12 + r * 0.22 : star ? 0.15 + 0.75 * Math.abs(Math.sin(t * Math.PI)) : 0.35 + r * 0.5
            rotation: rain ? 9 : 0
            x: rain ? r2 * k.width * 1.15 - t * k.height * 0.158 : star ? r2 * k.width : r2 * k.width + Math.sin((t + r) * Math.PI * 4) * 26
            y: star ? r * k.height * 0.6 : -40 + t * (k.height + 80)
            NumberAnimation on a { from: 0; to: 1; loops: Animation.Infinite; running: k.visible; duration: p.rain ? 600 + p.r2 * 500 : p.star ? 2600 + p.r2 * 4000 : 9000 + (1 - p.r) * 11000 }
        }
    }
}

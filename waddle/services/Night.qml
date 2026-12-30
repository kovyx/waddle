pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Night light through hyprsunset
Singleton {
    id: root
    readonly property var o: Config.o.night
    property bool available: false
    readonly property bool scheduled: {
        if (!o.schedule) return false;
        const m = s => { const [h, x] = s.split(":").map(Number); return (h || 0) * 60 + (x || 0); };
        const n = Clock.now.getHours() * 60 + Clock.now.getMinutes(), a = m(o.from), b = m(o.to);
        return a <= b ? n >= a && n < b : n >= a || n < b;
    }
    readonly property bool on: available && (Store.s.night || scheduled)
    function toggle(): void {
        if (on && scheduled) { Config.set("night.schedule", false); Store.s.night = false; }
        else Store.s.night = !Store.s.night;
    }
    Process { running: Hypr.present; command: ["sh", "-c", "command -v hyprsunset"]; onExited: c => root.available = c === 0 }
    Process {
        id: sun
        running: root.on
        command: ["hyprsunset", "-t", "" + root.o.temperature]
    }
    readonly property int temperature: o.temperature
    onTemperatureChanged: if (sun.running) live.restart()
    Timer { id: live; interval: 120; onTriggered: Quickshell.execDetached(["hyprctl", "-q", "hyprsunset", "temperature", "" + root.temperature]) }
}

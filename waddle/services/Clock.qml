pragma Singleton
import QtQuick
import Quickshell
import qs.config

Singleton {
    id: root
    readonly property date now: clock.date
    readonly property string time: Qt.formatDateTime(now, (Config.o.clock.use24h ? "HH:mm" : "h:mm") + (Config.o.clock.seconds ? ":ss" : ""))
    readonly property string suffix: Config.o.clock.use24h ? "" : Qt.formatDateTime(now, "AP")
    readonly property string date: Qt.formatDateTime(now, Config.o.clock.dateFormat)
    SystemClock { id: clock; precision: Config.o.clock.seconds ? SystemClock.Seconds : SystemClock.Minutes }
    function ago(t: double): string {
        const s = (now.getTime() - t) / 1000;
        return s < 60 ? "now" : s < 3600 ? Math.floor(s / 60) + " min" : s < 86400 ? Math.floor(s / 3600) + " h" : Math.floor(s / 86400) + " d";
    }
}

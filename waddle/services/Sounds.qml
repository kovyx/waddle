pragma Singleton
import QtQuick
import Quickshell
import qs.config
// Little interface sounds (Settings > Extras)
Singleton {
    id: root
    readonly property bool on: Config.o.extras.sounds && !Notifs.dnd
    function play(name: string): void { if (on) Quickshell.execDetached(["pw-play", "--volume=" + Config.o.extras.soundVolume / 100, "/usr/share/sounds/freedesktop/stereo/" + name + ".oga"]); }
    Connections { target: Panels; function onCurrentChanged() { if (Panels.current) root.play("audio-volume-change"); } }
    Connections { target: Notes; function onFinished() { root.play("complete"); } }
    Connections { target: Power; function onPluggedChanged() { root.play(Power.plugged ? "power-plug" : "power-unplug"); } }
    readonly property bool awake: true
}

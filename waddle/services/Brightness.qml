pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

Singleton {
    id: root
    property string device: ""
    property int max: 1
    property real value: 1
    readonly property bool available: device !== ""
    property bool _ready: false
    property real _pending: -1
    readonly property string icon: value < 0.34 ? "brightness_low" : value < 0.67 ? "brightness_medium" : "brightness_high"
    signal changed()

    function set(v: real): void {
        if (!available) return;
        value = Math.max(0.01, Math.min(1, v));
        _pending = value;
        if (!setter.running) flush();
    }
    function step(d: int): void { set(value + d * 0.05); changed(); }
    function flush(): void {
        if (_pending < 0) return;
        setter.command = ["brightnessctl", "-q", "-d", device, "set", Math.round(_pending * 100) + "%"];
        _pending = -1;
        setter.running = true;
    }
    Process { id: setter; onExited: root.flush() }
    Process {
        running: true
        command: ["sh", "-c", "command -v brightnessctl >/dev/null && brightnessctl -m -c backlight 2>/dev/null | head -n1"]
        stdout: StdioCollector {
            onStreamFinished: {
                const f = text.trim().split(",");
                if (f.length < 5) return;
                root.max = Math.max(1, Number(f[4]));
                root.value = Number(f[2]) / root.max;
                root.device = f[0];
            }
        }
    }
    // The kernel file says when anything else (another tool, a key) changes it: no polling.
    FileView {
        path: root.available ? "/sys/class/backlight/" + root.device + "/brightness" : ""
        watchChanges: true
        printErrors: false
        onFileChanged: reload()
        onLoaded: {
            const v = Number(text()) / root.max;
            const moved = Math.abs(v - root.value) > 0.004;
            if (setter.running || root._pending >= 0) return;
            root.value = v;
            if (root._ready && moved) root.changed();
            root._ready = true;
        }
    }
}

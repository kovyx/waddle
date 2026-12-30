pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
// One cava for everything that dances to the music
Singleton {
    id: root
    property int watchers: 0
    readonly property int count: 48
    property var bars: []
    property real bass: 0
    property real level: 0
    readonly property bool active: bars.length > 0
    Process {
        running: root.watchers > 0 && Media.playing && Motion.on
        command: ["sh", "-c", 'command -v cava >/dev/null || exit 0; printf "[general]\\nbars=48\\nframerate=60\\nsleep_timer=2\\n[output]\\nmethod=raw\\nraw_target=/dev/stdout\\ndata_format=ascii\\nascii_max_range=1000\\nchannels=mono\\n[smoothing]\\nnoise_reduction=70\\n" | cava -p /dev/stdin']
        stdout: SplitParser {
            onRead: l => {
                const b = l.split(";").slice(0, 48).map(x => Number(x) / 1000);
                root.bars = b; root.bass = (b[0] + b[1] + b[2] + b[3]) / 4 || 0; root.level = b.reduce((x, y) => x + y, 0) / b.length;
            }
        }
        onExited: { root.bars = []; root.bass = 0; root.level = 0; }
    }
}

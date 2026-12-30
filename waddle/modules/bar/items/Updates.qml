import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.services
import qs.modules.bar
// Counts pacman updates once an hour (needs pacman-contrib). Off by default because it goes online.
Simple {
    id: it
    property int count: 0
    icon: "deployed_code_update"; label: "" + count; showLabel: true
    shownInBar: count > 0
    tip: count + " updates. You use Arch, btw."
    onClicked: Quickshell.execDetached([Config.o.launcher.terminal, "-e", "sh", "-c", "sudo pacman -Syu; echo; read -rp 'Done. Press Enter '"])
    onRightClicked: check.running = true
    Process { id: check; running: true; command: ["sh", "-c", "command -v checkupdates >/dev/null && checkupdates 2>/dev/null | wc -l || echo 0"]; stdout: StdioCollector { onStreamFinished: it.count = parseInt(text) || 0 } }
    Timer { interval: 3600000; running: true; repeat: true; onTriggered: check.running = true }
}

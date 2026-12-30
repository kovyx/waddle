import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
import qs.services
import qs.modules.bar
// Counts package updates once an hour (on Arch best with pacman-contrib). Off by default because it goes online.
Simple {
    id: it
    property int count: 0
    property bool arch: false
    Process { running: true; command: ["sh", "-c", "command -v pacman"]; onExited: code => it.arch = code === 0 }
    icon: "deployed_code_update"; label: "" + count; showLabel: true
    shownInBar: count > 0
    tip: count + " updates" + (it.arch ? ". You use Arch, btw." : "")
    onClicked: Quickshell.execDetached([Config.o.launcher.terminal, "-e", Quickshell.shellPath("bin/waddle"), "update"])
    onRightClicked: check.running = true
    Process { id: check; running: true; command: [Quickshell.shellPath("bin/waddle"), "updates"]; stdout: StdioCollector { onStreamFinished: it.count = parseInt(text) || 0 } }
    Timer { interval: 3600000; running: true; repeat: true; onTriggered: check.running = true }
}

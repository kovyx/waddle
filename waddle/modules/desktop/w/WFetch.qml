import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
DW {
    id: w
    property var rows: []
    Component.onCompleted: Stats.refreshUptime()
    Process { running: true; command: ["sh", "-c", '. /etc/os-release; echo "OS|$PRETTY_NAME"; echo "Kernel|$(uname -r)"; echo "Host|$(cat /sys/devices/virtual/dmi/id/product_name 2>/dev/null)"; echo "CPU|$(sed -n "s/^model name.*: //p" /proc/cpuinfo | head -1 | sed "s/(R)//g;s/(TM)//g;s/CPU //;s/ @.*//")"; echo "Packages|$(ls /var/lib/pacman/local 2>/dev/null | grep -vc ALPM)"; echo "Disk|$(df -h / | awk "NR==2{print \\$3 \\" of \\" \\$2}")"; echo "Installed|$(( ($(date +%s) - $(stat -c %W / 2>/dev/null || echo 0)) / 86400 )) days ago"']; stdout: StdioCollector { onStreamFinished: w.rows = text.trim().split("\n").map(l => l.split("|")).filter(r => r[1]) } }
    Row {
        spacing: th.px(20)
        Tux { visible: w.style === 0; size: 150; anchors.verticalCenter: parent.verticalCenter }
        Column {
            spacing: th.px(4)
            Txt { text: (Quickshell.env("USER") ?? "you") + "@waddle"; mono: true; size: 15; font.weight: Font.Bold; color: th.accent; bottomPadding: th.px(4) }
            Repeater { model: [...w.rows, ["Uptime", Stats.uptimeText], ["Shell", "Waddle, btw"]]; Row { required property var modelData; Txt { width: th.px(84); text: modelData[0]; mono: true; size: 12; color: th.accent2 } Txt { text: modelData[1]; mono: true; size: 12; width: Math.min(implicitWidth, th.px(230)) } } }
            Row { topPadding: th.px(8); spacing: th.px(5); Repeater { model: [th.accent, th.accent2, th.good, th.warn, th.bad, th.text, th.sub]; Rectangle { required property color modelData; width: th.px(18); height: width; radius: th.corner("swatch", width / 2, width); color: modelData } } }
        }
    }
}

import QtQuick
import Quickshell
import qs.config
import qs.services
// Loads a panel when it is asked for and drops it again after its closing animation
Scope {
    id: host
    required property string name
    property bool keep: Config.o.system.keepWarm
    default property Component panel
    readonly property bool wanted: Panels.current === name
    property bool mounted: false
    onWantedChanged: { if (wanted) { off.stop(); mounted = true; } else off.restart(); }
    onKeepChanged: if (!keep && !wanted) off.restart()
    Timer { id: off; interval: Motion.exit + 80; onTriggered: if (!host.keep) host.mounted = false }
    LazyLoader { active: host.mounted; component: host.panel }
}

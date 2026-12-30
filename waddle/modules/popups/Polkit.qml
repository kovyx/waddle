import QtQuick
import Quickshell
import Quickshell.Services.Polkit
Scope {
    PolkitAgent { id: agent }
    property bool hold: false
    LazyLoader { active: agent.isActive || off.running; PolkitDialog { flow: agent.flow } }
    Timer { id: off; interval: 500 }
    Connections { target: agent; function onIsActiveChanged() { if (!agent.isActive) off.restart(); } }
}

pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config

Singleton {
    id: root
    readonly property var o: Config.o.idle
    readonly property bool caffeine: Store.s.caffeine
    readonly property bool armed: Hypr.present && o.enabled && !caffeine && (!o.onlyOnBattery || !Power.plugged)
    function toggleCaffeine(): void { Store.s.caffeine = !Store.s.caffeine; }
    IdleMonitor {
        enabled: root.armed && root.o.lockMinutes > 0
        timeout: Math.max(1, root.o.lockMinutes) * 60
        onIsIdleChanged: if (isIdle) Lock.lock()
    }
    IdleMonitor {
        enabled: root.armed && root.o.screenOffMinutes > 0
        timeout: Math.max(1, root.o.screenOffMinutes) * 60
        onIsIdleChanged: Hypr.dpms(!isIdle)
    }
    // Once locked, the screen goes dark sooner
    IdleMonitor {
        enabled: Hypr.present && Lock.locked
        timeout: 60
        onIsIdleChanged: Hypr.dpms(!isIdle)
    }
    IdleMonitor {
        enabled: root.armed && root.o.suspendMinutes > 0
        timeout: Math.max(1, root.o.suspendMinutes) * 60
        onIsIdleChanged: if (isIdle) Power.suspend()
    }
}

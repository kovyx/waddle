import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
Scope {
    WlSessionLock {
        id: lock
        locked: Lock.locked
        onSecureChanged: Lock.secure = secure
        WlSessionLockSurface { id: s; color: th.bg; LockFace { anchors.fill: parent; screen: s.screen } }
    }
}

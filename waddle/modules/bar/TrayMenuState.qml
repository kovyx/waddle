pragma Singleton
import QtQuick
import Quickshell
import qs.services
Singleton {
    id: root
    property var item: null
    property ShellScreen screen
    property real x: 0
    property bool open: false
    function toggle(trayItem: var, from: Item, bar: var): void {
        if (open && item === trayItem) { open = false; return; }
        Panels.close();
        item = trayItem; screen = bar.screen; x = from.mapToItem(null, from.width / 2, 0).x; open = true;
    }
}

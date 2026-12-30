pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io

// Things the shell remembers by itself (not settings): do not disturb, app usage, notification history
Singleton {
    id: root
    readonly property alias s: data
    property bool ready: false
    function save(): void { later.restart(); }
    FileView {
        id: view
        path: Quickshell.statePath("state.json")
        blockLoading: true
        printErrors: false
        onLoaded: root.ready = true
        onLoadFailed: root.ready = true
        onAdapterUpdated: later.restart()
        JsonAdapter {
            id: data
            property bool dnd: false
            property bool night: false
            property bool caffeine: false
            property var usage: ({})
            property var history: []
            property var recentEmoji: []
            property bool welcomed: false
        }
    }
    Timer { id: later; interval: 600; onTriggered: view.writeAdapter() }
    Component.onDestruction: if (later.running) view.writeAdapter()
}

pragma Singleton
import QtQuick
import Quickshell
import qs.config

// Keeps the login screen looking like the desktop: copies wallpaper, colours and settings after they change.
Singleton {
    readonly property string key: Config.ready && Theme.ready ? Config.exportText() + Wall.main + JSON.stringify(Theme.pal) : ""
    onKeyChanged: if (key) later.restart()
    Timer { id: later; interval: 3000; onTriggered: Quickshell.execDetached([Quickshell.shellPath("login/sync")]) }      // does nothing if it is not installed
}

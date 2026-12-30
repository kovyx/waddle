import QtQuick
import qs.config
// Picks the lock screen. The plain one is the way in if the pretty one is broken.
Loader {
    id: ld
    readonly property QtObject th: Skins.of("lock")
    property var screen
    property bool broken: false
    focus: true
    source: Qt.resolvedUrl(broken || Config.o.lock.style === "plain" ? "LockPlain.qml" : "LockView.qml")
    onStatusChanged: if (status === Loader.Error && !broken) Qt.callLater(() => broken = true)
    onLoaded: item.screen = Qt.binding(() => ld.screen)
}

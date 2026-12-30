import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
// Full-screen layer with the keyboard. `t` runs 0 to 1 while it opens.
PanelWindow {
    id: win
    required property string name
    readonly property QtObject th: Skins.of(name)
    property bool wanted: Panels.current === name
    property bool shown: false
    property real dim: 0.45
    property bool clickCloses: true
    property alias root: focusRoot
    default property alias inner: focusRoot.data
    signal opened()
    signal dismissed()
    onDismissed: Panels.close()
    screen: Panels.screen
    color: Qt.alpha(th.bg, dim * Math.max(0, Math.min(1, t)))
    WlrLayershell.namespace: "waddle-" + name
    WlrLayershell.layer: Custom.on ? WlrLayer.Top : WlrLayer.Overlay
    WlrLayershell.keyboardFocus: wanted && !Custom.on ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    exclusionMode: ExclusionMode.Ignore
    anchors { left: true; right: true; top: true; bottom: true }
    visible: wanted || t > 0.001
    onBackingWindowVisibleChanged: if (backingWindowVisible) Qt.callLater(() => { shown = Qt.binding(() => win.wanted); focusRoot.forceActiveFocus(); win.opened(); })
    property real t: shown ? 1 : 0
    Behavior on t { NumberAnimation { duration: Math.max(1, win.shown ? Motion.enter : Motion.exit); easing.type: win.shown ? Easing.OutCubic : Easing.InQuad } }
    MouseArea { anchors.fill: parent; enabled: win.clickCloses; onClicked: win.dismissed() }
    FocusScope { id: focusRoot; anchors { fill: parent; leftMargin: Custom.right ? 0 : aside; rightMargin: Custom.right ? aside : 0 } readonly property real aside: Custom.on ? Custom.room : 0; focus: true; Keys.onEscapePressed: win.dismissed(); readonly property string skinId: win.name }
    Picker { search: focusRoot }
}

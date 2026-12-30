//@ pragma ShellId waddle-login
//@ pragma StateDir $BASE/waddle
//@ pragma CacheDir $BASE/waddle
//@ pragma DefaultEnv QSG_RENDER_LOOP = threaded
// The login screen (greetd starts it through login/greeter). `waddle login preview` shows it inside a running session.
import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.modules.login

ShellRoot {
    id: shell
    readonly property QtObject th: Theme
    readonly property bool ready: Config.ready && Theme.ready && Greeter.ready
    readonly property string wall: Wall.main      // also gives Theme the picture to take colours from
    onReadyChanged: if (ready && Config.o.login.mode !== "follow") Config.o.appearance.mode = Config.o.login.mode      // this is a private copy of the settings
    FontLoader { source: Quickshell.shellPath("login/fonts/BebasNeue.ttf") }
    Variants {
        model: shell.ready ? Quickshell.screens : []
        PanelWindow {
            id: win
            required property var modelData
            readonly property bool primary: modelData === Quickshell.screens[0]
            screen: modelData; color: "black"
            anchors { left: true; right: true; top: true; bottom: true }
            exclusionMode: ExclusionMode.Ignore
            WlrLayershell.layer: WlrLayer.Overlay
            WlrLayershell.namespace: "waddle-login"
            WlrLayershell.keyboardFocus: primary ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
            LoginView { anchors.fill: parent; screen: win.modelData; primary: win.primary; dpr: win.devicePixelRatio; focus: win.primary }
        }
    }
    IdleMonitor {
        enabled: Hypr.present && !Greeter.demo && Config.o.login.screenOff > 0
        timeout: Math.max(1, Config.o.login.screenOff) * 60
        onIsIdleChanged: Hypr.dpms(!isIdle)
    }
}

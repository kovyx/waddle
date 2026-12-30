//@ pragma ShellId waddle
//@ pragma StateDir $BASE/waddle
//@ pragma CacheDir $BASE/waddle
//@ pragma DefaultEnv QSG_RENDER_LOOP = threaded
import QtQuick
import Quickshell
import qs.config
import qs.services
import qs.widgets
import qs.modules
import qs.modules.bar
import qs.modules.launcher
import qs.modules.notifications
import qs.modules.controls
import qs.modules.popups
import qs.modules.dock
import qs.modules.settings
import qs.modules.overview
import qs.modules.lock
import qs.modules.desktop
import qs.modules.dash
import qs.modules.fun
import qs.modules.custom

ShellRoot {
    id: shell
    readonly property QtObject th: Theme         // what anything uses that isn't part of a styled surface
    readonly property bool ready: Config.ready && Theme.ready && Store.ready
    onReadyChanged: if (ready) Config.migrate()
    Component.onCompleted: if (ready) Config.migrate()
    // QML starts a service only when something uses it. These have to run from the first second.
    readonly property var awake: ready ? [Idle.armed, Night.on, Lock.locked, Osd.visible, Notifs.count, Power.low, Clip.available, Hypr.present, LoginSync.key, Sounds.awake, Trophies.won, Usage.on, Timers.any, Notes.open, Modes.focus, Weather.on] : []
    readonly property var screens: ready ? Quickshell.screens : []
    Variants { model: Config.o.wallpaper.manage ? shell.screens : []; Wallpaper {} }
    Variants { model: Config.o.widgets.enabled || Config.o.widgets.menu || Modes.editDesk ? shell.screens : []; Desk {} }
    Variants { model: Config.o.effects.glow || Config.o.effects.roundScreen ? shell.screens : []; Edges {} }
    Variants { model: shell.ready && Hypr.present ? [{ k: "hotTL", l: true, t: true }, { k: "hotTR", l: false, t: true }, { k: "hotBL", l: true, t: false }, { k: "hotBR", l: false, t: false }] : []; HotCorner {} }
    LazyLoader { active: shell.ready && Config.o.pet.enabled; Pet {} }
    LazyLoader { active: shell.ready; Saver {} }
    LazyLoader { active: shell.ready; Alerts {} }
    Variants { model: Config.o.bar.screens === "first" ? shell.screens.slice(0, 1) : shell.screens; Bar {} }
    Variants { model: !Config.o.dock.enabled ? [] : Config.o.dock.screens === "first" ? shell.screens.slice(0, 1) : shell.screens; Dock {} }
    TrayMenu {}
    OsdWindow {}
    LazyLoader { active: Panels.settingsOpen; SettingsWindow {} }
    Popups {}
    LazyLoader { active: Custom.on; Editor {} }
    LazyLoader { active: Custom.on && !!Custom.surfaces.find(s => s.id === Custom.surface)?.sample; Sample {} }
    Ipc {}
    PanelHost { name: "launcher"; Launcher {} }
    PanelHost { name: "notifications"; Centre {} }
    PanelHost { name: "controls"; Controls {} }
    PanelHost { name: "calendar"; Calendar {} }
    PanelHost { name: "media"; MediaPanel {} }
    PanelHost { name: "overview"; Overview {} }
    PanelHost { name: Config.o.wallpaper.picker === "grid" ? "wallpaper" : "-grid"; WallPicker {} }
    PanelHost { name: Config.o.wallpaper.picker === "grid" ? "-carousel" : "wallpaper"; Carousel {} }
    PanelHost { name: "screenshot"; ShotOverlay {} }
    PanelHost { name: "session"; Session {} }
    PanelHost { name: "keys"; Keys_ {} }
    PanelHost { name: "welcome"; Welcome {} }
    PanelHost { name: "dash"; Dash {} }
    PanelHost { name: "lyrics"; LyricsView {} }
    PanelHost { name: "arcade"; Arcade {} }
    PanelHost { name: "radial"; Radial {} }
    PanelHost { name: "switcher"; Switcher {} }
    PanelHost { name: "draw"; Draw {} }
    LazyLoader { active: shell.ready && Hypr.present && Config.o.system.polkit; Polkit {} }
    LockScreen {}
    Timer { running: shell.ready && Hypr.present && !Store.s.welcomed; interval: 900; onTriggered: { Store.s.welcomed = true; Panels.open("welcome"); } }
}

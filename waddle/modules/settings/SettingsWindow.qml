import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.widgets
FloatingWindow {
    id: win
    title: "Waddle Settings"
    readonly property QtObject th: Skins.of("settings")
    color: "transparent"
    implicitWidth: Math.min(th.px(920), (screen?.width ?? 1920) - 60); implicitHeight: Math.min(th.px(640), (screen?.height ?? 1080) - 120)
    minimumSize: Qt.size(560, 380)
    onVisibleChanged: if (!visible) Panels.settingsOpen = false
    Component.onDestruction: Find.text = ""
    readonly property var pages: [
        { id: "looks", file: "PageLooks", name: "Looks", icon: "styler" },
        { id: "custom", file: "PageCustom", name: "Customise", icon: "brush" },
        { id: "look", file: "PageLook", name: "Colours and glass", icon: "palette" },
        { id: "corners", file: "PageCorners", name: "Corners", icon: "rounded_corner" },
        { id: "motion", file: "PageMotion", name: "Motion", icon: "animation" },
        { id: "bar", file: "PageBar", name: "Bar", icon: "toolbar" },
        { id: "desktop", file: "PageDesk", name: "Wallpaper", icon: "wallpaper" },
        { id: "widgets", file: "PageWidgets", name: "Desktop widgets", icon: "widgets" },
        { id: "effects", file: "PageEffects", name: "Effects", icon: "auto_awesome" },
        { id: "tux", file: "PageTux", name: "Tux", icon: "pets" },
        { id: "dock", file: "PageDock", name: "Dock", icon: "dock_to_bottom" },
        { id: "launcher", file: "PageLauncher", name: "Launcher", icon: "search" },
        { id: "notifications", file: "PageNotifs", name: "Notifications", icon: "notifications" },
        { id: "time", file: "PageTime", name: "Clock and sound", icon: "schedule" },
        { id: "weather", file: "PageOnline", name: "Weather and lyrics", icon: "partly_cloudy_day" },
        { id: "extras", file: "PageExtras", name: "Timers and extras", icon: "extension" },
        { id: "windows", file: "PageWindows", name: "Windows", icon: "select_window" },
        { id: "lock", file: "PageLock", name: "Lock and power", icon: "lock" },
        { id: "login", file: "PageLogin", name: "Login screen", icon: "login" },
        { id: "system", file: "PageSystem", name: "System", icon: "settings" }
    ]
    readonly property var page: pages.find(p => p.id === Panels.settingsPage) ?? pages[1]
    readonly property bool narrow: width < th.px(700)
    Rectangle {
        anchors.fill: parent; color: Qt.alpha(th.bg, Math.max(0.5, Math.min(1, (th.s.opacity ?? Theme.a.opacity) + 0.2)))
        focus: true
        Keys.onEscapePressed: if (Find.text) search.text = Find.text = ""; else Panels.settingsOpen = false
        Rectangle {
            id: side
            width: th.px(win.narrow ? 60 : 216); height: parent.height; color: th.card
            Behavior on width { enabled: Motion.moves; Anim { easing.type: Easing.OutCubic } }
            Field { id: search; visible: !win.narrow; x: th.px(12); y: th.px(14); width: parent.width - th.px(24); icon: "search"; placeholder: "Search settings"; onEdited: t => Find.text = t.trim() }
            Flickable {
            id: nav
            y: th.px(64); width: parent.width; height: parent.height - y; contentHeight: tabs.height + th.px(14); clip: true; boundsBehavior: Flickable.StopAtBounds
            WheelScroll { flick: nav }
            readonly property int cur: win.pages.findIndex(p => p.id === win.page.id)
            onCurChanged: show()
            onHeightChanged: show()
            function show(): void { const a = cur * (th.px(40) + tabs.spacing), top = Math.max(0, contentHeight - height); if (a < contentY) contentY = a; else if (a + th.px(48) > contentY + height) contentY = Math.min(top, a + th.px(54) - height); }
            Behavior on contentY { enabled: Motion.moves; Anim { easing.type: Easing.OutCubic } }
            Rectangle {
                readonly property int i: win.pages.findIndex(p => p.id === win.page.id)
                visible: !Find.text
                x: th.px(10); width: parent.width - th.px(20); height: th.px(40); radius: th.corner("row", th.radiusM, height); color: th.accent
                y: tabs.y + i * (th.px(40) + tabs.spacing); Behavior on y { enabled: Motion.moves; Anim {} }
            }
            Column {
                id: tabs
                x: th.px(10); width: parent.width - th.px(20); spacing: th.px(3)
                Repeater {
                    model: win.pages
                    Tap {
                        id: tb
                        required property var modelData
                        readonly property bool cur: win.page.id === modelData.id && !Find.text
                        width: tabs.width; height: th.px(40); flat: true
                        onClicked: { search.text = ""; Find.text = ""; Panels.settingsPage = modelData.id; }
                        Icon { icon: tb.modelData.icon; size: 20; fill: tb.cur; x: th.px(11); anchors.verticalCenter: parent.verticalCenter; color: tb.cur ? th.accentInk : th.text; Behavior on color { CFade {} } }
                        Txt { visible: !win.narrow; x: th.px(42); width: parent.width - x - 4; height: parent.height; text: tb.modelData.name; size: 13; font.weight: Font.Medium; color: tb.cur ? th.accentInk : th.text; Behavior on color { CFade {} } }
                    }
                }
            }
            }
        }
        Txt { id: head; x: side.width + th.px(24); y: th.px(16); text: Find.text ? "Results" : win.page.name; display: true; size: 30 }
        IconBtn { anchors { right: parent.right; rightMargin: th.px(16) } y: th.px(16); icon: "close"; label: "Close"; onClicked: Panels.settingsOpen = false }
        Scroll {
            id: sc
            x: side.width + th.px(20); y: th.px(64); width: parent.width - x - th.px(16); height: parent.height - y - th.px(10)
            Connections { target: win; function onPageChanged() { sc.contentY = 0; } }
            Repeater {
                model: Find.text ? win.pages : [win.page]
                Loader {
                    id: ld
                    required property var modelData
                    width: sc.width - th.px(8); source: modelData.file + ".qml"
                    opacity: 0; transform: Translate { id: tr; y: Motion.moves ? th.px(18) : 0 }
                    onLoaded: { go.start(); }
                    ParallelAnimation { id: go; Fade { target: ld; property: "opacity"; to: 1; duration: Motion.normal } Anim { target: tr; property: "y"; to: 0; duration: Motion.enter; easing.type: Easing.OutCubic } }
                }
            }
        }
    }
}

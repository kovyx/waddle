import QtQuick
import Quickshell
import qs.config
import qs.services
import qs.widgets
Column {
    id: pg
    width: parent?.width ?? 0
    readonly property var spots: [{ v: "top-left", icon: "north_west" }, { v: "top-center", icon: "north" }, { v: "top-right", icon: "north_east" }, { v: "bottom-left", icon: "south_west" }, { v: "bottom-center", icon: "south" }, { v: "bottom-right", icon: "south_east" }]
    Group {
        title: "Popups"
        Opt { title: "Do not disturb"; words: "dnd silence"; Toggle { checked: Notifs.dnd; onToggled: v => Notifs.setDnd(v) } }
        OptPick { title: "Position"; path: "notifications.position"; words: "corner"; options: pg.spots }
        OptSlide { title: "Stay for"; path: "notifications.timeout"; from: 2; to: 30; unit: " s"; words: "timeout duration" }
        OptSlide { title: "At most"; path: "notifications.maxPopups"; from: 1; to: 8 }
        OptSlide { title: "Width"; path: "notifications.width"; from: 280; to: 560; step: 10; unit: " px" }
        OptToggle { title: "Time left line"; path: "notifications.progress" }
        OptToggle { title: "Urgent ones stay until dismissed"; path: "notifications.criticalStay"; words: "critical" }
        OptToggle { title: "Urgent ones ignore do not disturb"; path: "notifications.criticalBypass"; words: "critical" }
        OptToggle { title: "Quiet in fullscreen"; path: "notifications.hideInFullscreen"; words: "game video" }
        Opt { title: "Try it"; words: "test"; Btn { text: "Send a test"; icon: "send"; onClicked: Quickshell.execDetached(["notify-send", "-a", "Waddle", "Honk", "Penguins do make that sound. Look it up.", "-A", "ok=Nice"]) } }
    }
    Group {
        title: "Notification centre"
        OptToggle { title: "Group by app"; path: "notifications.group" }
        OptToggle { title: "Keep after a restart"; path: "notifications.keepHistory"; words: "history" }
        OptSlide { title: "Remember"; path: "notifications.historySize"; from: 10; to: 200; step: 10 }
        Opt {
            title: "Muted apps"; desc: Config.list(Config.o.notifications.muted).length ? "Click one to unmute it" : "None. Mute an app from the notification centre"; words: "block silence"
            below: Flow { width: parent.width; spacing: th.px(6); bottomPadding: th.px(6); Repeater { model: Config.list(Config.o.notifications.muted); Btn { required property string modelData; height: th.px(30); text: modelData; icon: "volume_off"; onClicked: Config.set("notifications.muted", Config.list(Config.o.notifications.muted).filter(x => x !== modelData)) } } }
        }
    }
    Group {
        title: "On-screen display"
        OptToggle { title: "Show it"; path: "osd.enabled"; words: "osd volume overlay" }
        OptPick { title: "Position"; path: "osd.position"; words: "osd"; options: [{ v: "bottom", t: "Bottom" }, { v: "top", t: "Top" }, { v: "left", t: "Left" }, { v: "right", t: "Right" }] }
        OptSlide { title: "Stay for"; path: "osd.timeout"; from: 0.5; to: 5; step: 0.1; unit: " s"; words: "osd" }
        OptToggle { title: "Volume and mic"; path: "osd.volume" }
        OptToggle { title: "Brightness"; path: "osd.brightness" }
        OptToggle { title: "Caps Lock and Num Lock"; path: "osd.locks" }
        OptToggle { title: "Keyboard layout"; path: "osd.layout" }
    }
}

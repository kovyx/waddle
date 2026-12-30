import QtQuick
import Quickshell
import qs.config
import qs.services
import qs.widgets
Panel {
    id: win
    name: "notifications"
    align: "right"; grabKeys: false
    boxWidth: th.px(410)
    maxHeight: th.px(720)
    boxHeight: Notifs.count ? Math.min(maxHeight, head.height + body.contentHeight + th.px(34)) : th.px(300)
    onOpened: Notifs.unread = 0
    Component.onCompleted: Notifs.hideAll()
    property var openGroups: ({})

    Item {
        id: head
        x: th.px(18); y: th.px(12); width: parent.width - th.px(32); height: th.px(40)
        Txt { text: "Notifications"; display: true; size: 25; height: parent.height }
        Row {
            anchors { right: parent.right; verticalCenter: parent.verticalCenter } spacing: th.px(6)
            IconBtn { icon: Notifs.dnd ? "notifications_off" : "notifications_active"; label: "Do not disturb"; active: Notifs.dnd; onClicked: Notifs.toggleDnd() }
            IconBtn { icon: "settings"; label: "Settings"; onClicked: Panels.settings("notifications") }
            IconBtn { icon: "clear_all"; label: "Clear all"; enabledTap: Notifs.count > 0; onClicked: Notifs.clear() }
        }
    }
    Empty { visible: !Notifs.count; anchors.centerIn: parent; anchors.verticalCenterOffset: th.px(18); width: parent.width - th.px(40); title: Notifs.dnd ? "Shh. Do not disturb is on" : "All quiet"; body: "Tux is taking a nap." }
    ListView {
        id: body
        anchors { fill: parent; topMargin: th.px(58); leftMargin: th.px(12); rightMargin: th.px(12); bottomMargin: th.px(12) }
        clip: true; spacing: th.px(8)
        boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel { values: Config.o.notifications.group ? Notifs.groups : Notifs.entries.map(e => ({ app: e.app, items: [e] })); objectProp: Config.o.notifications.group ? "app" : "" }
        displaced: Transition { Anim { property: "y"; easing.type: Easing.OutCubic } }
        delegate: Column {
            id: g
            required property var modelData
            readonly property var items: modelData?.items ?? []
            readonly property bool multi: items.length > 1
            readonly property bool open: !!win.openGroups[modelData.app]
            width: ListView.view.width; spacing: th.px(5)
            Item {
                visible: g.multi; width: parent.width; height: th.px(28)
                Txt { x: th.px(8); text: g.modelData.app; font.weight: Font.DemiBold; size: 12.5; height: parent.height; width: parent.width * 0.5 }
                Row {
                    anchors.right: parent.right; height: parent.height; spacing: th.px(4)
                    IconBtn { size: 26; iconSize: 16; icon: "volume_off"; label: "Mute this app"; onClicked: { Notifs.mute(g.modelData.app); Notifs.removeApp(g.modelData.app); } }
                    IconBtn { size: 26; iconSize: 16; icon: "delete_sweep"; label: "Clear this app"; onClicked: Notifs.removeApp(g.modelData.app) }
                    Tap {
                        height: th.px(26); width: more.implicitWidth + th.px(30); radius: th.corner("chip", height / 2, height)
                        onClicked: { const m = Object.assign({}, win.openGroups); m[g.modelData.app] = !g.open; win.openGroups = m; }
                        Txt { id: more; x: th.px(10); text: g.items.length; size: 12; font.weight: Font.Bold; height: parent.height }
                        Icon { icon: "expand_more"; size: 16; anchors { right: parent.right; rightMargin: th.px(5); verticalCenter: parent.verticalCenter } rotation: g.open ? 180 : 0; Behavior on rotation { enabled: Motion.moves; Anim {} } }
                    }
                }
            }
            Repeater {
                model: ScriptModel { values: g.open || !g.multi ? [...g.items] : g.items.slice(0, 1) }
                Card { required property var modelData; entry: modelData; width: g.width; onGone: Notifs.remove(modelData) }
            }
            // edge of a stacked pile
            Rectangle { visible: g.multi && !g.open; width: parent.width - th.px(28); height: th.px(7); radius: th.corner("notifCard", th.px(4), height); color: th.card; anchors.horizontalCenter: parent.horizontalCenter }
        }
        ScrollMark { flick: body }
    }
}

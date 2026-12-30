import QtQuick
import qs.config
import qs.services
import qs.modules.bar
import qs.widgets
Simple {
    id: it
    panel: "notifications"
    icon: Notifs.dnd ? "notifications_off" : Notifs.unread ? "notifications_unread" : "notifications"
    fill: Notifs.unread > 0
    tone: Notifs.dnd ? th.faint : Notifs.unread ? th.accent : th.text
    label: Notifs.unread ? "" + Notifs.unread : ""; showLabel: true
    tip: Notifs.dnd ? "Do not disturb is on" : Notifs.count ? Notifs.count + (Notifs.count === 1 ? " notification" : " notifications") : "No notifications"
    onRightClicked: Notifs.toggleDnd()
    Connections { target: Notifs; function onArrived() { if (Motion.moves) ring.restart(); } }
    SequentialAnimation {
        id: ring
        NumberAnimation { target: it.glyph; property: "rotation"; to: 22; duration: 80 }
        NumberAnimation { target: it.glyph; property: "rotation"; to: -18; duration: 120 }
        NumberAnimation { target: it.glyph; property: "rotation"; to: 11; duration: 110 }
        NumberAnimation { target: it.glyph; property: "rotation"; to: 0; duration: 240; easing.type: Easing.OutBack }
    }
}

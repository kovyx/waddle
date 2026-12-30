import QtQuick
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
// A notification. Click opens it, right click throws it away.
Item {
    id: s
    property var isl
    property var e: null                       // keeps the last one while it fades out
    readonly property var live: isl?.note ?? null
    onLiveChanged: if (live) e = live
    readonly property int more: Math.max(0, Notifs.popups.length - 1)
    readonly property real life: { if (!live || live.critical && Config.o.notifications.criticalStay) return 0; const t = live.n?.expireTimeout ?? -1; return t > 0 ? Math.max(2, Math.min(30, t > 200 ? t / 1000 : t)) : Config.o.notifications.timeout; }
    implicitWidth: th.px(440); implicitHeight: Math.max(th.px(72), col.implicitHeight + th.px(28))
    Item {
        id: pic
        x: th.px(16); y: th.px(14); width: th.px(44); height: width
        ClippingRectangle { anchors.fill: parent; radius: th.corner("notifPicture", th.px(12), width); color: "transparent"; visible: !!s.e?.image && im.status !== Image.Error; Image { id: im; anchors.fill: parent; source: s.e?.image ?? ""; fillMode: Image.PreserveAspectCrop; sourceSize: Qt.size(128, 128); asynchronous: true } }
        AppIcon { visible: !s.e?.image || im.status === Image.Error; size: 42; icon: s.e?.appIcon ?? ""; name: s.e?.app ?? "" }
        AppIcon { visible: !!s.e?.image && !!s.e?.appIcon; size: 18; icon: s.e?.appIcon ?? ""; name: s.e?.app ?? ""; x: parent.width - width * 0.7; y: parent.height - height * 0.7 }
        SequentialAnimation on rotation { running: Motion.moves; loops: 1; NumberAnimation { to: 12; duration: 90 } NumberAnimation { to: -9; duration: 120 } NumberAnimation { to: 5; duration: 110 } NumberAnimation { to: 0; duration: 110 } }
    }
    Column {
        id: col
        x: th.px(74); y: th.px(13); width: parent.width - x - th.px(20); spacing: th.px(2)
        Item {
            width: parent.width; height: th.px(19)
            Txt { height: parent.height; width: parent.width - ap.width - th.px(8); text: s.e?.summary || s.e?.app || ""; size: 14.5; font.weight: Font.Bold; color: s.isl?.ink ?? "white" }
            Txt { id: ap; anchors.right: parent.right; height: parent.height; width: Math.min(implicitWidth, th.px(130)); text: (s.more ? "+" + s.more + "  " : "") + (s.e?.app ?? ""); size: 11.5; color: s.isl?.soft ?? "white" }
        }
        Text { width: parent.width; visible: text !== ""; text: Notifs.clean(s.e?.body ?? ""); textFormat: Text.StyledText; wrapMode: Text.Wrap; maximumLineCount: hh.hovered ? 7 : 2; elide: Text.ElideRight; font.family: th.fontUi; font.pixelSize: th.px(13); lineHeight: 1.08; color: s.isl?.soft ?? "white"; linkColor: s.isl?.tone ?? "white" }
        Flow {
            width: parent.width; spacing: th.px(6); topPadding: th.px(8); visible: (s.e?.actions.length ?? 0) > 0
            Repeater { model: s.e?.actions ?? []; Rectangle { id: ab; required property var modelData; width: at.implicitWidth + th.px(26); height: th.px(30); radius: th.corner("button", height / 2, height); color: am.containsMouse ? s.isl?.tone ?? "white" : Qt.alpha(s.isl?.ink ?? "white", 0.14); Behavior on color { CFade {} } Txt { id: at; anchors.centerIn: parent; text: ab.modelData.text; size: 12.5; font.weight: Font.DemiBold; color: am.containsMouse ? "#101014" : s.isl?.ink ?? "white" } MouseArea { id: am; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: Notifs.act(s.e, ab.modelData) } } }
        }
    }
    HoverHandler { id: hh }
    property real left_: 1
    onLifeChanged: again()
    Connections { target: s; function onLiveChanged() { s.again(); } }
    Component.onCompleted: again()
    function again(): void { run.stop(); left_ = 1; if (live && life > 0) run.start(); }
    NumberAnimation { id: run; target: s; property: "left_"; from: 1; to: 0; duration: Math.max(1, s.life * 1000); paused: running && hh.hovered; onFinished: { const l = s.live; if (!l) return; if (l.n?.transient) Notifs.remove(l); else Notifs.hide(l); } }
    Rectangle { visible: Config.o.notifications.progress && s.life > 0; anchors.horizontalCenter: parent.horizontalCenter; y: parent.height - th.px(5); height: th.px(2); radius: 1; width: (parent.width - th.px(56)) * Math.round(s.left_ * 80) / 80; color: s.e?.critical ? th.bad : s.isl?.tone ?? "white" }
}

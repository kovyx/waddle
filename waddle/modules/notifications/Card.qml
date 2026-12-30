import QtQuick
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
// One notification. Used for popups and in the notification centre. Swipe sideways to dismiss.
Item {
    id: card
    required property var entry
    property bool popup: false
    property bool glass: popup
    property bool wide: true
    signal gone()
    implicitHeight: col.implicitHeight + th.px(24)
    property bool open: false
    readonly property bool long: body.implicitHeight > th.px(50)

    function fling(dir: int): void { if (!Motion.moves) { gone(); return; } out.to = dir * (width + 60); out.restart(); }
    NumberAnimation { id: out; target: slab; property: "x"; duration: Math.max(1, Motion.normal); easing.type: Easing.InQuad; onFinished: card.gone() }
    Anim { id: back; target: slab; property: "x"; to: 0 }

    Item {
        id: slab
        width: parent.width; height: parent.height
        opacity: 1 - Math.min(0.9, Math.abs(x) / Math.max(1, width))
        Glass { anchors.fill: parent; visible: card.glass; radius: th.corner("popup", th.radius, height); edgeColor: card.entry.critical ? th.bad : th.outline }
        Rectangle { anchors.fill: parent; visible: !card.glass; radius: th.corner("notifCard", th.radiusM, height); color: hov.hovered ? th.cardHover : th.card; Behavior on color { CFade {} } }
        Rectangle { visible: card.entry.critical; width: th.px(4); height: parent.height * 0.5; radius: th.corner("marks", 2, width); color: th.bad; x: th.px(5); anchors.verticalCenter: parent.verticalCenter }
        HoverHandler { id: hov }
        MouseArea {
            anchors.fill: parent
            acceptedButtons: Qt.LeftButton | Qt.MiddleButton | Qt.RightButton
            cursorShape: Qt.PointingHandCursor
            property real sx: 0
            property bool moved: false
            onPressed: m => { sx = mapToItem(card, m.x, 0).x; moved = false; }
            onPositionChanged: m => { const d = mapToItem(card, m.x, 0).x - sx; if (Math.abs(d) > 8) moved = true; if (moved) slab.x = d; }
            onReleased: m => { if (!moved) return; if (Math.abs(slab.x) > card.width * 0.3) card.fling(slab.x > 0 ? 1 : -1); else back.restart(); }
            onCanceled: back.restart()
            onClicked: m => { if (moved) return; if (m.button === Qt.LeftButton) Notifs.activate(card.entry); else card.fling(1); }
        }
        Column {
            id: col
            x: th.px(14); y: th.px(12); width: parent.width - th.px(28); spacing: th.px(8)
            Row {
                width: parent.width; spacing: th.px(12)
                Item {
                    id: pic
                    width: th.px(40); height: width
                    ClippingRectangle { anchors.fill: parent; radius: th.corner("notifPicture", th.radiusS, width); color: "transparent"; visible: card.entry.image !== "" && im.status !== Image.Error; Image { id: im; anchors.fill: parent; source: card.entry.image; sourceSize: Qt.size(96, 96); fillMode: Image.PreserveAspectCrop; asynchronous: true } }
                    AppIcon { visible: card.entry.image === "" || im.status === Image.Error; size: 38; icon: card.entry.appIcon; name: card.entry.app }
                    AppIcon { visible: card.entry.image !== "" && card.entry.appIcon !== ""; size: 17; icon: card.entry.appIcon; name: card.entry.app; x: parent.width - width * 0.7; y: parent.height - height * 0.7 }
                }
                Column {
                    width: parent.width - pic.width - parent.spacing; spacing: th.px(2)
                    Item {
                        width: parent.width; height: th.px(17)
                        Txt { text: card.entry.app; size: 11.5; color: th.sub; font.weight: Font.Medium; width: parent.width - when.width - th.px(30); height: parent.height }
                        Txt { id: when; text: Clock.ago(card.entry.time); size: 11.5; color: th.faint; anchors.right: parent.right; anchors.rightMargin: th.px(22); height: parent.height }
                        Icon {
                            icon: "close"; size: 16; color: xh.hovered ? th.text : th.faint; anchors { right: parent.right; verticalCenter: parent.verticalCenter }
                            HoverHandler { id: xh; margin: 6; cursorShape: Qt.PointingHandCursor }
                            TapHandler { margin: 6; onTapped: card.fling(1) }
                        }
                    }
                    Txt { text: card.entry.summary; size: 14; font.weight: Font.DemiBold; width: parent.width; visible: text !== ""; wrapMode: Text.Wrap; maximumLineCount: card.open ? 6 : 2 }
                    Item {
                        width: parent.width; height: Math.min(body.implicitHeight, card.open ? th.px(400) : th.px(50)); clip: true; visible: card.entry.body !== ""
                        Behavior on height { enabled: Motion.moves; Anim { easing.type: Easing.OutCubic } }
                        Text {
                            id: body
                            width: parent.width; wrapMode: Text.Wrap; textFormat: Text.StyledText; text: Notifs.clean(card.entry.body); linkColor: th.accent
                            color: th.sub; font.family: th.fontUi; font.pixelSize: th.px(12.5); lineHeight: 1.1
                            onLinkActivated: l => { if (/^https?:/.test(l)) Qt.openUrlExternally(l); }
                        }
                    }
                    Txt { visible: card.long; text: card.open ? "Show less" : "Show more"; size: 11.5; color: th.accent; font.weight: Font.DemiBold; TapHandler { onTapped: card.open = !card.open } HoverHandler { cursorShape: Qt.PointingHandCursor } }
                }
            }
            Flow {
                width: parent.width; spacing: th.px(6); visible: card.entry.actions.length > 0
                Repeater {
                    model: card.entry.actions
                    Btn { required property var modelData; text: modelData.text; height: th.px(30); onClicked: Notifs.act(card.entry, modelData) }
                }
            }
            Field { visible: card.entry.canReply; width: parent.width; icon: "reply"; placeholder: card.entry.n?.inlineReplyPlaceholder || "Reply"; onAccepted: t => Notifs.reply(card.entry, t) }
        }
    }
}

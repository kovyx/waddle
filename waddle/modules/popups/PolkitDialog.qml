import QtQuick
import qs.config
import qs.services
import qs.widgets
// Password prompt for apps that need admin rights. `flow` is a polkit AuthFlow.
Overlay {
    id: win
    name: "polkit"
    property var flow: null
    property var last: null              // kept for the closing animation
    onFlowChanged: { field.text = ""; if (flow) last = flow; }
    Component.onCompleted: if (flow) last = flow
    wanted: !!flow
    screen: Hypr.focusedScreen
    clickCloses: false; dim: 0.5
    onDismissed: if (flow) flow.cancelAuthenticationRequest()
    onOpened: field.input.forceActiveFocus()
    Item {
        id: card
        anchors.centerIn: parent; width: th.px(440); height: col.implicitHeight + th.px(48)
        opacity: win.t; scale: Motion.moves ? 0.85 + 0.15 * win.t : 1
        transform: Translate { id: sh }
        Rectangle { anchors.fill: parent; radius: th.corner("dialog", th.radius, height); color: Qt.alpha(th.surface, 0.94); border.width: 1; border.color: th.outline }
        SequentialAnimation { id: nope; loops: 3; NumberAnimation { target: sh; property: "x"; to: 9; duration: 45 } NumberAnimation { target: sh; property: "x"; to: -9; duration: 80 } NumberAnimation { target: sh; property: "x"; to: 0; duration: 45 } }
        Connections { target: win.flow; ignoreUnknownSignals: true; function onAuthenticationFailed() { field.text = ""; if (Motion.moves) nope.restart(); field.input.forceActiveFocus(); } }
        Column {
            id: col
            x: th.px(24); y: th.px(24); width: parent.width - x * 2; spacing: th.px(12)
            Row {
                spacing: th.px(14)
                Rectangle { width: th.px(52); height: width; radius: th.corner("dialogIcon", th.radiusM, height); color: th.accent; Icon { anchors.centerIn: parent; icon: "shield_lock"; fill: true; size: 30; color: th.accentInk } }
                Column { anchors.verticalCenter: parent.verticalCenter; Txt { text: "Password needed"; display: true; size: 28 } Txt { text: win.last?.selectedIdentity?.displayName || win.last?.selectedIdentity?.string || ""; visible: text !== ""; size: 12.5; color: th.sub } }
            }
            Txt { width: parent.width; text: win.last?.message ?? ""; wrapMode: Text.Wrap; maximumLineCount: 6; size: 13.5 }
            Txt { width: parent.width; text: win.last?.actionId ?? ""; mono: true; size: 10.5; color: th.faint; elide: Text.ElideMiddle }
            Field {
                id: field
                width: parent.width; height: th.px(44); icon: "key"; secret: !(win.flow?.responseVisible ?? false); enabled: win.flow?.isResponseRequired ?? false
                placeholder: (win.flow?.inputPrompt ?? "Password").replace(/:\s*$/, "")
                onEnabledChanged: if (enabled) input.forceActiveFocus()
                onAccepted: win.send()
            }
            Txt { width: parent.width; visible: text !== ""; wrapMode: Text.Wrap; size: 12.5; color: (win.flow?.supplementaryIsError || win.flow?.failed) ? th.bad : th.sub; text: win.flow?.supplementaryMessage || (win.flow?.failed ? "That didn't work, try again" : "") }
            Row { anchors.right: parent.right; spacing: th.px(8); Btn { text: "Cancel"; onClicked: win.dismissed() } Btn { text: "Allow"; primary: true; enabledTap: field.enabled && field.text !== ""; onClicked: win.send() } }
        }
    }
    function send(): void { if (!flow || !flow.isResponseRequired || !field.text) return; const p = field.text; field.text = ""; flow.submit(p); }
}

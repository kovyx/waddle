import QtQuick
import Quickshell
import qs.config
import qs.services
import qs.widgets
Item {
    id: pg
    implicitHeight: Net.wifiOn && Net.wifi ? Math.min(th.px(560), Math.max(th.px(220), list.contentHeight + (wired.visible ? wired.height + 6 : 0))) : th.px(220)
    property var asking: null       // network waiting for a password
    property string error: ""
    property string errorFor: ""
    Component.onCompleted: Net.scan(true)
    Component.onDestruction: Net.scan(false)
    Connections { target: Net; function onWifiOnChanged() { Net.scan(true); } }
    Row2 { id: wired; visible: !!Net.wired; icon: "lan"; title: "Wired"; sub: "Connected"; on: true; squish: false }
    Empty { visible: !Net.wifi || !Net.wifiOn; anchors.centerIn: parent; width: parent.width; title: !Net.wifi ? "No Wi-Fi card found" : "Wi-Fi is off"; body: Net.wifi ? "Flip the switch to look for networks." : "" }
    ListView {
        id: list
        visible: Net.wifiOn && !!Net.wifi
        y: wired.visible ? wired.height + 6 : 0; width: parent.width; height: parent.height - y
        clip: true; spacing: th.px(2); boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel { values: Net.networks }
        displaced: Transition { Anim { property: "y"; easing.type: Easing.OutCubic } }
        move: Transition { Anim { property: "y"; easing.type: Easing.OutCubic } }
        delegate: Column {
            id: d
            required property var modelData
            readonly property bool ask: pg.asking === modelData
            width: list.width; spacing: th.px(4)
            Connections {
                target: d.modelData
                function onConnectionFailed(reason) { pg.error = Net.failText(reason); pg.errorFor = d.modelData.name; if (Net.secured(d.modelData) && !Net.enterprise(d.modelData)) pg.asking = d.modelData; }
                function onConnectedChanged() { if (d.modelData.connected && d.ask) pg.asking = null; }
            }
            Row2 {
                icon: Net.bars(d.modelData.signalStrength); title: d.modelData.name; on: d.modelData.connected
                sub: d.modelData.stateChanging ? "Connecting" : pg.error && pg.errorFor === d.modelData.name ? pg.error : d.modelData.connected ? (Net.limited ? "Connected, no internet" : "Connected") : d.modelData.known ? "Saved" : ""
                onClicked: {
                    pg.error = "";
                    const n = d.modelData;
                    if (n.connected) return;
                    if (Net.enterprise(n)) { pg.errorFor = n.name; pg.error = "Company network: set it up with nmtui once"; }
                    else if (Net.needsPassword(n)) pg.asking = d.ask ? null : n;
                    else n.connect();
                }
                side: [
                    Icon { visible: Net.secured(d.modelData); icon: "lock"; size: 15; color: th.faint; anchors.verticalCenter: parent.verticalCenter },
                    IconBtn { visible: d.modelData.connected; size: 30; iconSize: 17; icon: "link_off"; label: "Disconnect"; onClicked: d.modelData.disconnect() },
                    IconBtn { visible: d.modelData.known; size: 30; iconSize: 17; icon: "delete"; label: "Forget"; onClicked: d.modelData.forget() }
                ]
            }
            Row {
                visible: d.ask; width: parent.width; spacing: th.px(6)
                onVisibleChanged: if (visible) pw.input.forceActiveFocus()
                Field { id: pw; width: parent.width - go.width - eye.width - parent.spacing * 2; icon: "key"; placeholder: "Password"; secret: !eye.active; onAccepted: go.join() }
                IconBtn { id: eye; icon: active ? "visibility" : "visibility_off"; label: "Show password"; onClicked: active = !active }
                Btn { id: go; text: "Join"; primary: true; function join(): void { if (pw.text.length < 5) return; pg.error = ""; d.modelData.connectWithPsk(pw.text); pw.text = ""; } onClicked: join() }
            }
        }
        ScrollMark { flick: list }
    }
}

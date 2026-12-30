import QtQuick
import Quickshell
import Quickshell.Bluetooth
import qs.config
import qs.services
import qs.widgets
Item {
    id: pg
    implicitHeight: Bt.on && Bt.devices.length ? Math.min(th.px(520), Math.max(th.px(220), list.contentHeight + th.px(48))) : th.px(220)
    Component.onDestruction: Bt.scan(false)
    Empty { visible: !Bt.on || !Bt.devices.length; anchors.centerIn: parent; anchors.verticalCenterOffset: -th.px(10); width: parent.width; title: !Bt.available ? "No Bluetooth adapter" : !Bt.on ? "Bluetooth is off" : "No devices yet"; body: Bt.on ? "Put your device in pairing mode, then search." : "" }
    ListView {
        id: list
        visible: Bt.on
        width: parent.width; height: parent.height - th.px(46); clip: true; spacing: th.px(2); boundsBehavior: Flickable.StopAtBounds
        model: ScriptModel { values: Bt.devices }
        delegate: Row2 {
            id: d
            required property var modelData
            width: list.width; icon: Bt.iconFor(modelData); title: modelData.name; on: modelData.connected
            sub: modelData.pairing ? "Pairing" : modelData.state === BluetoothDeviceState.Connecting ? "Connecting" : modelData.connected ? "Connected" + (modelData.batteryAvailable ? " · " + Math.round(modelData.battery * 100) + "%" : "") : modelData.paired ? "Paired" : "New"
            onClicked: Bt.use(modelData)
            side: IconBtn { visible: d.modelData.paired; size: 30; iconSize: 17; icon: "delete"; label: "Forget"; onClicked: d.modelData.forget() }
        }
        ScrollMark { flick: list }
    }
    Btn { anchors { bottom: parent.bottom; horizontalCenter: parent.horizontalCenter } enabledTap: Bt.on; icon: "bluetooth_searching"; text: Bt.adapter?.discovering ? "Stop searching" : "Search for devices"; onClicked: Bt.scan(!Bt.adapter.discovering) }
}

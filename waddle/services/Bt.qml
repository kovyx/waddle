pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Bluetooth

Singleton {
    id: root
    readonly property var adapter: Bluetooth.defaultAdapter
    readonly property bool available: !!adapter
    readonly property bool on: adapter?.enabled ?? false
    readonly property var devices: adapter ? [...adapter.devices.values].filter(d => d.paired || d.bonded || d.deviceName).sort((a, b) => (b.connected - a.connected) || (b.paired - a.paired) || a.name.localeCompare(b.name)) : []
    readonly property var connected: devices.filter(d => d.connected)
    readonly property string icon: !on ? "bluetooth_disabled" : connected.length ? "bluetooth_connected" : "bluetooth"
    readonly property string label: !available ? "No adapter" : !on ? "Off" : connected.length === 1 ? connected[0].name : connected.length ? connected.length + " connected" : "On"

    function toggle(): void { if (adapter) adapter.enabled = !adapter.enabled; }
    function scan(on: bool): void { if (adapter && adapter.enabled && adapter.discovering !== on) adapter.discovering = on; }
    function use(d: var): void { if (d.connected) d.disconnect(); else if (d.paired || d.bonded) d.connect(); else { d.trusted = true; d.pair(); } }
    function iconFor(d: var): string {
        const i = d.icon ?? "";
        return i.includes("headset") || i.includes("headphone") ? "headphones" : i.includes("audio") ? "speaker" : i.includes("mouse") ? "mouse" : i.includes("keyboard") ? "keyboard" : i.includes("phone") ? "smartphone" : i.includes("gaming") ? "sports_esports" : i.includes("computer") ? "computer" : "bluetooth";
    }
}

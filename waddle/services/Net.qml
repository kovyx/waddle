pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Networking

Singleton {
    id: root
    readonly property bool available: Networking.backend !== NetworkBackendType.None
    readonly property var devices: Networking.devices.values
    readonly property var wifi: devices.find(d => d.type === DeviceType.Wifi) ?? null
    readonly property var wired: devices.find(d => d.type === DeviceType.Wired && d.connected) ?? null
    readonly property bool wifiOn: Networking.wifiEnabled
    readonly property var active: wifi?.networks.values.find(n => n.connected) ?? null
    readonly property bool online: !!wired || !!active
    readonly property bool limited: online && (Networking.connectivity === NetworkConnectivity.Portal || Networking.connectivity === NetworkConnectivity.Limited)
    readonly property var networks: wifi ? [...wifi.networks.values].filter(n => n.name).sort((a, b) => (b.connected - a.connected) || (b.known - a.known) || (b.signalStrength - a.signalStrength)) : []
    readonly property string icon: wired ? "lan" : !wifi ? "signal_wifi_off" : !wifiOn ? "wifi_off" : !active ? "signal_wifi_statusbar_null" : bars(active.signalStrength)
    readonly property string label: wired ? "Wired" : active ? active.name : !wifi ? "No Wi-Fi card" : !wifiOn ? "Off" : "Not connected"

    function bars(s: real): string { return s > 0.75 ? "signal_wifi_4_bar" : s > 0.5 ? "network_wifi_3_bar" : s > 0.25 ? "network_wifi_2_bar" : "network_wifi_1_bar"; }
    function secured(n: var): bool { return n.security !== WifiSecurityType.Open && n.security !== WifiSecurityType.Owe && n.security !== WifiSecurityType.Unknown; }
    function needsPassword(n: var): bool { return !n.known && [WifiSecurityType.Wpa2Psk, WifiSecurityType.WpaPsk, WifiSecurityType.Sae, WifiSecurityType.StaticWep].includes(n.security); }
    function enterprise(n: var): bool { return !n.known && [WifiSecurityType.Wpa2Eap, WifiSecurityType.WpaEap, WifiSecurityType.Wpa3SuiteB192, WifiSecurityType.DynamicWep, WifiSecurityType.Leap].includes(n.security); }
    function setWifi(on: bool): void { Networking.wifiEnabled = on; }
    function scan(on: bool): void { if (wifi) wifi.scannerEnabled = on && wifiOn; }
    function failText(r: int): string {
        return r === ConnectionFailReason.NoSecrets || r === ConnectionFailReason.WifiAuthTimeout ? "Wrong password" : r === ConnectionFailReason.WifiNetworkLost ? "Out of range" : "Could not connect";
    }
}

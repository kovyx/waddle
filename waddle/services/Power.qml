pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.UPower
import qs.config

Singleton {
    id: root
    readonly property var bat: UPower.displayDevice
    readonly property bool hasBattery: !!(bat?.ready && bat.isLaptopBattery && bat.isPresent)
    readonly property real level: hasBattery ? bat.percentage : 1
    readonly property bool charging: hasBattery && (bat.state === UPowerDeviceState.Charging || bat.state === UPowerDeviceState.PendingCharge)
    readonly property bool full: hasBattery && bat.state === UPowerDeviceState.FullyCharged
    readonly property bool plugged: !UPower.onBattery
    readonly property bool low: hasBattery && !plugged && level * 100 <= Config.o.system.lowBattery
    readonly property string icon: !hasBattery ? "power" : charging || (plugged && !full) ? "battery_charging_full" : level > 0.94 ? "battery_full" : level < 0.08 ? "battery_alert" : "battery_" + Math.max(1, Math.min(6, Math.round(level * 6.5))) + "_bar"
    readonly property string time: {
        if (!hasBattery) return "";
        const s = charging ? bat.timeToFull : bat.timeToEmpty;
        if (!s || s > 172800) return "";
        const h = Math.floor(s / 3600), m = Math.round(s % 3600 / 60);
        return (h ? h + " h " : "") + m + " min " + (charging ? "to full" : "left");
    }
    readonly property string state: full ? "Full" : charging ? "Charging" : plugged ? "Plugged in" : "On battery"

    property bool profilesAvailable: false
    readonly property int profile: profilesAvailable ? PowerProfiles.profile : PowerProfile.Balanced
    readonly property bool hasPerformance: profilesAvailable && PowerProfiles.hasPerformanceProfile
    readonly property var profiles: [
        { v: PowerProfile.PowerSaver, t: "Saver", icon: "eco" },
        { v: PowerProfile.Balanced, t: "Balanced", icon: "balance" }
    ].concat(hasPerformance ? [{ v: PowerProfile.Performance, t: "Turbo", icon: "bolt" }] : [])
    function setProfile(p: int): void { if (profilesAvailable) PowerProfiles.profile = p; }
    Process {
        running: true
        command: ["sh", "-c", "busctl --system --timeout=3 get-property net.hadess.PowerProfiles /net/hadess/PowerProfiles net.hadess.PowerProfiles ActiveProfile"]
        onExited: code => root.profilesAvailable = code === 0
    }

    onLowChanged: if (low) Quickshell.execDetached(["notify-send", "-a", "Waddle", "-u", "critical", "-i", "battery-caution", "Battery low", Math.round(level * 100) + "% left. Even penguins need to eat, plug me in."])

    // --- session actions --------------------------------------------------------------------
    function act(id: string): void {
        Panels.close();
        switch (id) {
        case "lock": Lock.lock(); break;
        case "suspend": suspend(); break;
        case "hibernate": if (Config.o.idle.lockOnSleep) Lock.lock(); hib.restart(); break;
        case "logout": Hypr.exit(); break;
        case "reboot": Quickshell.execDetached(["systemctl", "reboot"]); break;
        case "shutdown": Quickshell.execDetached(["systemctl", "poweroff"]); break;
        }
    }
    function suspend(): void { if (Config.o.idle.lockOnSleep) Lock.lock(); sus.restart(); }
    Timer { id: sus; interval: 700; onTriggered: Quickshell.execDetached(["systemctl", "suspend"]) }
    Timer { id: hib; interval: 700; onTriggered: Quickshell.execDetached(["systemctl", "hibernate"]) }
}

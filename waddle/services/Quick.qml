pragma Singleton
import QtQuick
import Quickshell
import qs.config
// Tiles of the control centre
Singleton {
    readonly property var all: [
        { id: "wifi", icon: Net.icon, name: "Wi-Fi", state: Net.label, on: Net.wifiOn && !!Net.wifi, page: "wifi", show: Net.available, act: () => Net.setWifi(!Net.wifiOn) },
        { id: "bluetooth", icon: Bt.icon, name: "Bluetooth", state: Bt.label, on: Bt.on, page: "bluetooth", show: Bt.available, act: () => Bt.toggle() },
        { id: "power", icon: Power.profile === 0 ? "eco" : Power.profile === 2 ? "bolt" : "balance", name: "Power", state: Power.profiles.find(p => p.v === Power.profile)?.t ?? "Balanced", on: Power.profile !== 1, page: "power", show: Power.profilesAvailable || Power.hasBattery, act: () => { const l = Power.profiles, i = l.findIndex(p => p.v === Power.profile); Power.setProfile(l[(i + 1) % l.length].v); } },
        { id: "dnd", icon: Notifs.dnd ? "do_not_disturb_on" : "do_not_disturb_off", name: "Do not disturb", state: Notifs.dnd ? "On" : "Off", on: Notifs.dnd, show: true, act: () => Notifs.toggleDnd() },
        { id: "night", icon: "nightlight", name: "Night light", state: Night.on ? (Night.scheduled ? "Scheduled" : "On") : "Off", on: Night.on, show: Night.available, act: () => Night.toggle() },
        { id: "dark", icon: Theme.dark ? "dark_mode" : "light_mode", name: "Dark mode", state: Theme.dark ? "On" : "Off", on: Theme.dark, show: true, act: () => Config.set("appearance.mode", Theme.dark ? "light" : "dark") },
        { id: "caffeine", icon: "coffee", name: "Stay awake", state: Idle.caffeine ? "On" : "Off", on: Idle.caffeine, show: true, act: () => Idle.toggleCaffeine() },
        { id: "mic", icon: Audio.micMuted ? "mic_off" : "mic", name: "Microphone", state: Audio.micMuted ? "Muted" : "On", on: !Audio.micMuted, show: Audio.micReady, act: () => Audio.toggleMic() }
    ]
    // "a:arcade" makes a tile out of any action
    readonly property var lit: ({ focus: Modes.focus, game: Modes.game, party: Modes.party, dnd: Notifs.dnd, night: Night.on, caffeine: Idle.caffeine, record: Shot.recording, dark: Theme.dark, tux: Config.o.pet.enabled, dock: Config.o.dock.enabled })
    function get(id: string): var {
        if (!id.startsWith("a:")) return all.find(t => t.id === id) ?? null;
        const a = Actions.get(id.slice(2)); if (!a) return null;
        const s = lit[a.id];
        return { id, icon: a.icon, name: a.short ?? a.name, state: s === undefined ? "" : s ? "On" : "Off", on: !!s, show: true, act: () => run(a.id) };
    }
    function run(id: string): void { if (lit[id] === undefined) Panels.close(); Actions.get(id)?.run(); }
}

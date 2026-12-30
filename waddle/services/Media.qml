pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Mpris

Singleton {
    id: root
    property string preferred: ""
    // Browsers with plasma-integration show up twice; keep the real players
    readonly property var players: Mpris.players.values.filter(p => p.canControl && !p.dbusName.includes("playerctld"))
    readonly property var player: players.find(p => p.dbusName === preferred) ?? players.find(p => p.isPlaying) ?? players[0] ?? null
    readonly property bool active: !!player && (!!player.trackTitle || player.isPlaying)
    readonly property bool playing: player?.isPlaying ?? false
    readonly property string title: player?.trackTitle || "Nothing playing"
    readonly property string artist: player?.trackArtist || player?.identity || ""
    readonly property string art: player?.trackArtUrl ?? ""
    readonly property real progress: player && player.lengthSupported && player.length > 0 ? Math.min(1, player.position / player.length) : 0
    function toggle(): void { if (player?.canTogglePlaying) player.togglePlaying(); }
    function next(): void { if (player?.canGoNext) player.next(); }
    function prev(): void { if (player?.canGoPrevious) player.previous(); }
    function cycle(): void { if (players.length > 1) preferred = players[(players.indexOf(player) + 1) % players.length].dbusName; }
    function time(s: real): string { s = Math.max(0, Math.floor(s || 0)); const m = Math.floor(s / 60), h = Math.floor(m / 60); return (h ? h + ":" + String(m % 60).padStart(2, "0") : m) + ":" + String(s % 60).padStart(2, "0"); }
}

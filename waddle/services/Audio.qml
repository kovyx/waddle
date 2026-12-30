pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Pipewire
import qs.config

Singleton {
    id: root
    readonly property PwNode sink: Pipewire.defaultAudioSink
    readonly property PwNode source: Pipewire.defaultAudioSource
    readonly property bool ready: !!(sink?.ready && sink.audio)
    readonly property bool micReady: !!(source?.ready && source.audio)
    readonly property real volume: ready ? sink.audio.volume : 0
    readonly property bool muted: ready ? sink.audio.muted : false
    readonly property real micVolume: micReady ? source.audio.volume : 0
    readonly property bool micMuted: micReady ? source.audio.muted : false
    readonly property real top: Config.o.audio.overdrive ? 1.5 : 1

    readonly property var nodes: Pipewire.nodes.values
    readonly property var sinks: nodes.filter(n => n.audio && n.isSink && !n.isStream)
    readonly property var sources: nodes.filter(n => n.audio && !n.isSink && !n.isStream)
    readonly property var streams: nodes.filter(n => n.audio && n.isSink && n.isStream)
    // Something is listening to a microphone, or watching a camera/screen
    readonly property var recorders: nodes.filter(n => n.isStream && !n.isSink && n.audio && (n.properties["stream.monitor"] ?? "") !== "true" && !("" + (n.name ?? "")).includes("cava") && (n.properties["media.class"] ?? "Stream/Input/Audio") === "Stream/Input/Audio")

    readonly property string icon: iconFor(volume, muted || !ready)
    function iconFor(v: real, m: bool): string { return m || v < 0.005 ? "volume_off" : v < 0.34 ? "volume_mute" : v < 0.67 ? "volume_down" : "volume_up"; }
    function nameOf(n: var): string { return n ? n.properties["application.name"] || n.description || n.nickname || n.name || "Unknown" : ""; }

    signal changed()
    signal micChanged()

    function setVolume(v: real): void { if (!ready) return; if (sink.audio.muted && v > 0) sink.audio.muted = false; sink.audio.volume = Math.max(0, Math.min(top, v)); }
    function step(d: int): void { setVolume(Math.round((volume + d * Config.o.audio.step / 100) * 100) / 100); }
    function toggleMute(): void { if (ready) sink.audio.muted = !sink.audio.muted; }
    function setMic(v: real): void { if (micReady) source.audio.volume = Math.max(0, Math.min(1, v)); }
    function toggleMic(): void { if (micReady) source.audio.muted = !source.audio.muted; }
    function useSink(n: var): void { Pipewire.preferredDefaultAudioSink = n; }
    function useSource(n: var): void { Pipewire.preferredDefaultAudioSource = n; }

    // A device that just appeared reports its volume too; that is not a change worth an OSD.
    onSinkChanged: settle.restart()
    onReadyChanged: settle.restart()
    onSourceChanged: settle.restart()
    onVolumeChanged: if (!settle.running) changed()
    onMutedChanged: if (!settle.running) changed()
    onMicMutedChanged: if (!settle.running) micChanged()
    Timer { id: settle; interval: 1200; running: true }

    PwObjectTracker { objects: [root.sink, root.source].filter(n => n) }
}

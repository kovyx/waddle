pragma Singleton
import QtQuick
import Quickshell
import qs.config

// What the on-screen display should show right now
Singleton {
    id: root
    readonly property var o: Config.o.osd
    property string kind: ""
    property string icon: ""
    property string label: ""
    property real value: -1         // below 0: no bar
    property int stamp: 0
    property bool visible: false
    function show(k: string, i: string, l: string, v: real): void {
        if (!o.enabled || Lock.locked) return;
        kind = k; icon = i; label = l; value = v; stamp++; visible = true;
        hide.restart();
    }
    Timer { id: hide; interval: Math.max(0.4, root.o.timeout) * 1000; onTriggered: root.visible = false }
    readonly property bool busy: Panels.current === "controls"     // its sliders already show it
    Connections {
        target: Audio
        function onChanged() { if (root.o.volume && !root.busy) root.show("volume", Audio.icon, Audio.muted ? "Muted" : Math.round(Audio.volume * 100) + "%", Audio.muted ? 0 : Audio.volume); }
        function onMicChanged() { if (root.o.volume && !root.busy) root.show("mic", Audio.micMuted ? "mic_off" : "mic", Audio.micMuted ? "Mic muted" : "Mic on", -1); }
    }
    Connections {
        target: Brightness
        function onChanged() { if (root.o.brightness && !root.busy) root.show("brightness", Brightness.icon, Math.round(Brightness.value * 100) + "%", Brightness.value); }
    }
    Connections {
        target: Hypr
        function onLockKey(which, on) { if (root.o.locks) root.show(which, which === "caps" ? "keyboard_capslock" : "dialpad", (which === "caps" ? "CAPS LOCK " : "Num lock ") + (on ? "ON" : "off"), -1); }
        function onLayoutSwitched() { if (root.o.layout) root.show("layout", "keyboard", Hypr.layoutName || Hypr.layoutCode, -1); }
    }
}

import QtQuick
import qs.config
import qs.services
import qs.modules.bar
Simple {
    icon: Audio.icon; label: Audio.muted ? "Muted" : Math.round(Audio.volume * 100) + "%"; fill: true
    tone: Audio.muted ? th.faint : th.text
    shownInBar: Audio.ready
    tip: Audio.nameOf(Audio.sink) + " · " + label
    lit: Panels.current === "controls" && Panels.arg === "audio" && Panels.screen === bar?.screen
    onClicked: Panels.toggle("controls", centerX(), bar.screen, "audio")
    onMiddleClicked: Audio.toggleMute()
    onRightClicked: Audio.toggleMute()
    onScrolled: d => Audio.step(d)
}

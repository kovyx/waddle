import QtQuick
import qs.config
import qs.services
import qs.modules.bar
Simple {
    icon: Bt.icon; label: Bt.connected.length ? Bt.label : ""; tone: Bt.on ? th.text : th.faint
    shownInBar: Bt.available
    tip: "Bluetooth: " + Bt.label
    lit: Panels.current === "controls" && Panels.arg === "bluetooth" && Panels.screen === bar?.screen
    onClicked: Panels.toggle("controls", centerX(), bar.screen, "bluetooth")
    onRightClicked: Bt.toggle()
}

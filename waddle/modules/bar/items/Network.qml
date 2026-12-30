import QtQuick
import qs.config
import qs.services
import qs.modules.bar
Simple {
    icon: Net.icon; label: Net.label; tone: Net.limited ? th.warn : Net.online ? th.text : th.faint
    shownInBar: Net.available
    tip: Net.label + (Net.active ? ` · ${Math.round(Net.active.signalStrength * 100)}%` : "") + (Net.limited ? " · no internet" : "")
    lit: Panels.current === "controls" && Panels.arg === "wifi" && Panels.screen === bar?.screen
    onClicked: Panels.toggle("controls", centerX(), bar.screen, "wifi")
    onRightClicked: Net.setWifi(!Net.wifiOn)
}

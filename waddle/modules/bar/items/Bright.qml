import QtQuick
import qs.config
import qs.services
import qs.modules.bar
Simple {
    icon: Brightness.icon; label: Math.round(Brightness.value * 100) + "%"; fill: true
    shownInBar: Brightness.available
    tip: "Brightness " + label
    onClicked: Panels.toggle("controls", centerX(), bar.screen, "")
    onScrolled: d => Brightness.step(d)
}

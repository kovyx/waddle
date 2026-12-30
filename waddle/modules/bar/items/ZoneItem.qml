import QtQuick
import qs.config
import qs.services
import qs.modules.bar
import qs.modules.desktop
Simple { id: it; World { id: w; visible: false } readonly property string town: w.zones[0] ?? ""; shownInBar: town !== ""; icon: "public"; showLabel: true; label: town ? Qt.formatTime(w.at(town), "HH:mm") : ""; tip: w.zones.map(x => w.city(x) + " " + Qt.formatTime(w.at(x), "HH:mm")).join("  ·  "); onClicked: Panels.toggle("dash", -1, bar.screen, "time") }

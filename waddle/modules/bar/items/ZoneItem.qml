import QtQuick
import qs.config
import qs.services
import qs.modules.bar
import qs.modules.desktop
Simple { id: it; World { id: w; visible: false } readonly property string z: w.zones[0] ?? ""; shownInBar: z !== ""; icon: "public"; showLabel: true; label: z ? Qt.formatTime(w.at(z), "HH:mm") : ""; tip: w.zones.map(x => w.city(x) + " " + Qt.formatTime(w.at(x), "HH:mm")).join("  ·  "); onClicked: Panels.toggle("dash", -1, bar.screen, "time") }

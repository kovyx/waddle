import QtQuick
import qs.services
import qs.modules.bar
Simple { shownInBar: Weather.on; icon: Weather.icon; fill: true; label: Weather.temp; showLabel: true; tip: Weather.ready ? Weather.place + ": " + Weather.text + ", " + Weather.deg(Weather.days[0]?.lo ?? 0) + " to " + Weather.deg(Weather.days[0]?.hi ?? 0) : Weather.text; onClicked: Panels.toggle("dash", -1, bar.screen, "weather") }

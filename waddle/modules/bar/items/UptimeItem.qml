import QtQuick
import qs.services
import qs.modules.bar
Simple { id: it; icon: "avg_pace"; showLabel: true; label: Stats.uptimeText; tip: "Up " + Stats.uptimeText; readonly property date n: Clock.now; onNChanged: Stats.refreshUptime(); Component.onCompleted: Stats.refreshUptime() }

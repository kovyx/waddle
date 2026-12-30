import QtQuick
import qs.config
import qs.services
import qs.widgets
import qs.modules.bar
BarItem {
    id: it
    panel: "calendar"; spacing: th.px(8)
    tip: Qt.formatDateTime(Clock.now, "dddd d MMMM yyyy")
    readonly property color ink: lit ? th.accentInk : th.text
    Roll { text: Clock.time; size: Math.min(26, Config.o.bar.height * 0.54); color: it.ink; anchors.verticalCenter: parent.verticalCenter; anchors.verticalCenterOffset: 1 }
    Txt { visible: text !== ""; text: Clock.suffix; display: true; size: 14; color: it.ink; anchors.verticalCenter: parent.verticalCenter }
    Txt { visible: Config.o.clock.showDate; text: Clock.date; size: 12; color: it.lit ? th.accentInk : th.sub; font.weight: Font.Medium; height: parent.height }
}

import QtQuick
import qs.config
import qs.widgets
import qs.modules.bar
// Icon with an optional label
BarItem {
    id: it
    property string icon: ""
    property string label: ""
    property bool fill: false
    property bool showLabel: Config.o.bar.labels
    property color tone: th.text
    readonly property color ink: lit ? th.accentInk : tone
    property alias glyph: ic
    Icon { id: ic; icon: it.icon; fill: it.fill || it.lit; size: 19; color: it.ink; anchors.verticalCenter: parent.verticalCenter; Behavior on color { CFade {} } }
    Txt { visible: it.showLabel && it.label !== ""; text: it.label; size: 12; font.weight: Font.Medium; color: it.ink; height: parent.height; width: Math.min(implicitWidth, th.px(130)) }
}

import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
DW {
    id: w
    readonly property var apps: Usage.sorted(Usage.today).slice(0, 5)
    readonly property real most: Math.max(1, apps[0]?.s ?? 1)
    readonly property real peak: Math.max(1, ...Usage.week.map(d => d.s))
    Column {
        width: th.px(250); spacing: th.px(8)
        Txt { text: Usage.nice(Usage.sum(Usage.today)); display: true; size: 34; height: th.px(34) }
        Txt { text: "in front of the screen today"; size: 12; color: th.sub }
        Repeater { model: w.style === 0 ? w.apps : []; Item { id: u; required property var modelData; width: parent.width; height: th.px(30); AppIcon { id: ai; size: 24; anchors.verticalCenter: parent.verticalCenter; icon: Apps.iconFor(u.modelData.id); name: u.modelData.id } Rectangle { x: th.px(34); y: th.px(20); width: (parent.width - x) * u.modelData.s / w.most; height: th.px(5); radius: height / 2; color: th.accent } Txt { x: th.px(34); height: th.px(18); width: th.px(140); text: Apps.find(u.modelData.id)?.name ?? u.modelData.id; size: 12 } Txt { anchors.right: parent.right; height: th.px(18); text: Usage.nice(u.modelData.s); size: 11.5; color: th.sub } } }
        Row { visible: w.style === 1; height: th.px(110); spacing: th.px(8); Repeater { model: w.style === 1 ? Usage.week : []; Item { required property var modelData; required property int index; width: th.px(28); height: parent.height; Rectangle { width: parent.width; height: Math.max(3, (parent.height - th.px(20)) * modelData.s / w.peak); y: parent.height - th.px(20) - height; radius: th.corner("marks", th.px(6), width); color: index === 6 ? th.accent : th.cardPress } Txt { anchors.bottom: parent.bottom; width: parent.width; horizontalAlignment: Text.AlignHCenter; text: Qt.formatDate(modelData.date, "ddd").slice(0, 2); size: 11; color: th.sub } } } }
    }
}

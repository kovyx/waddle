import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
Scroll {
    id: t
    spacing: th.px(12)
    Item { width: parent.width; height: th.px(56); Txt { text: Trophies.won + " of " + Trophies.all.length; display: true; size: 48; height: parent.height } Rectangle { x: th.px(190); width: parent.width - x; height: th.px(12); radius: 6; color: th.card; anchors.verticalCenter: parent.verticalCenter; Rectangle { width: Math.max(height, parent.width * Trophies.won / Trophies.all.length); height: parent.height; radius: 6; color: th.warn } } }
    Grid {
        columns: 3; spacing: th.px(10)
        Repeater { model: Trophies.all; DCard { id: a; required property var modelData; required property int index; readonly property bool won: Trophies.has(modelData); order: index % 9; width: (t.width - th.px(20)) / 3; height: th.px(96); color: won ? Qt.alpha(th.warn, 0.16) : th.card
            Icon { icon: a.modelData.icon; size: 36; fill: a.won; color: a.won ? th.warn : th.faint; height: parent.height } Column { x: th.px(50); width: parent.width - x; anchors.verticalCenter: parent.verticalCenter; spacing: th.px(2); Txt { width: parent.width; text: a.modelData.name; size: 13.5; font.weight: Font.Bold; opacity: a.won ? 1 : 0.8 } Txt { width: parent.width; text: a.modelData.text; size: 11.5; color: th.sub; wrapMode: Text.Wrap; maximumLineCount: 2 } Item { width: parent.width; height: th.px(8); visible: !a.won && a.modelData.n > 1; Rectangle { y: th.px(3); width: parent.width; height: th.px(4); radius: 2; color: th.card; Rectangle { width: parent.width * Trophies.value(a.modelData.id) / a.modelData.n; height: parent.height; radius: 2; color: th.accent } } } } } }
    }
}

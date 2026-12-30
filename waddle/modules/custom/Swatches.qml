import QtQuick
import qs.config
import qs.services
import qs.widgets
// Round colours with their names; a click opens the colour box under them
Column {
    id: sw
    property var keys: []               // [["colors.bg", "Background", fallback], …]
    property int columns: Math.min(5, Math.max(4, keys.length))
    property string open: ""
    width: parent?.width ?? 0
    Connections { target: Custom; function onTargetChanged() { sw.open = ""; } }
    Flow {
        width: parent.width; spacing: 0
        Repeater {
            model: sw.keys
            Item {
                id: it
                required property var modelData
                readonly property color c: Custom.seen(modelData[0], modelData[2] ?? Theme.accent)
                readonly property bool mine: Custom.own(modelData[0]) !== undefined
                width: sw.width / sw.columns - 0.1; height: th.px(58)
                Rectangle {
                    width: th.px(34); height: width; radius: width / 2; anchors.horizontalCenter: parent.horizontalCenter; y: th.px(3); color: it.c
                    border.width: sw.open === it.modelData[0] ? 3 : 1; border.color: sw.open === it.modelData[0] ? th.accent : Qt.alpha(th.text, 0.35)
                    scale: im.containsMouse && Motion.moves ? 1.1 : 1; Behavior on scale { Anim {} }
                    Rectangle { visible: it.mine; width: th.px(10); height: width; radius: width / 2; color: th.accent; border.width: 2; border.color: th.bg; anchors { right: parent.right; top: parent.top } }
                }
                Txt { y: th.px(39); width: parent.width; horizontalAlignment: Text.AlignHCenter; text: it.modelData[1]; size: 10.5; color: it.mine ? th.accent : th.sub }
                MouseArea { id: im; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: sw.open = sw.open === it.modelData[0] ? "" : it.modelData[0] }
            }
        }
    }
    Loader {
        width: parent.width; active: sw.open !== ""; visible: active
        sourceComponent: ColorBox {
            value: Custom.seen(sw.open, sw.keys.find(k => k[0] === sw.open)?.[2] ?? Theme.accent); mine: Custom.own(sw.open) !== undefined
            onPicked: h => Custom.put(sw.open, h); onCleared: Custom.put(sw.open, undefined)
        }
    }
}

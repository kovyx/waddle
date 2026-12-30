import QtQuick
import Quickshell
import Quickshell.Widgets
import qs.config
// App icon by theme name, file path or image URL; falls back to a tinted letter instead of a broken image
Item {
    id: ai
    property string icon: ""
    property string name: ""
    property real size: 32
    implicitWidth: th.px(size); implicitHeight: implicitWidth
    readonly property string path: !icon ? "" : icon.startsWith("/") ? "file://" + icon : icon.includes("://") ? icon : Quickshell.iconPath(icon, true)
    IconImage { id: img; anchors.fill: parent; source: ai.path; asynchronous: true; visible: ai.path !== "" && status !== Image.Error; mipmap: true }
    Rectangle {
        anchors.fill: parent; visible: !img.visible; radius: th.corner("letterIcon", width * 0.28, width); color: th.accentDim
        Txt { anchors.centerIn: parent; text: (ai.name || ai.icon || "?").charAt(0).toUpperCase(); display: true; size: ai.size * 0.62; color: th.dark ? th.text : th.accent }
    }
}

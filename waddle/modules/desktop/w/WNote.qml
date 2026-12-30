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
    glass: false
    readonly property var n: Notes.notes[style] ?? null
    Rectangle {
        width: th.px(210); height: Math.max(width * 0.9, t.implicitHeight + th.px(36)); radius: th.corner("widget", th.px(5), height); rotation: -1.6 + w.style * 1.7
        color: [th.pal.accent, th.pal.accent2, "#f3d27a", "#e9e4da"][w.n?.tone ?? 0]
        Rectangle { anchors { horizontalCenter: parent.horizontalCenter; top: parent.top; topMargin: -th.px(9) } width: th.px(66); height: th.px(20); color: "#66ffffff"; rotation: 1.5 }
        Text { id: t; x: th.px(16); y: th.px(20); width: parent.width - x * 2; text: w.n?.text || "Write one in the dashboard"; wrapMode: Text.Wrap; font.family: th.fontUi; font.pixelSize: th.px(14); font.weight: Font.Medium; color: "#1b1720" }
        TapHandler { enabled: !w.preview; onTapped: Panels.open("dash", -1, null, "notes") }
    }
}

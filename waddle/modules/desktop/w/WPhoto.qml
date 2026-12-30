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
    readonly property string file: cfg.file ? Config.expand(cfg.file) : Wall.mainStill
    readonly property real side: th.px(230)
    Rectangle {
        readonly property bool paper: w.style === 1
        width: w.side + (paper ? th.px(24) : 0); height: (w.style === 2 ? w.side : w.side * 0.8) + (paper ? th.px(58) : 0); color: paper ? "#f7f5f0" : "transparent"; rotation: paper ? -2.5 : 0; radius: 3; antialiasing: true; layer.enabled: paper; layer.smooth: true; layer.samples: 4
        ClippingRectangle {
            anchors { fill: parent; margins: parent.paper ? th.px(12) : 0; bottomMargin: parent.paper ? th.px(46) : 0 }
            color: th.card; radius: w.style === 2 ? width / 2 : parent.paper ? 1 : th.corner("widget", th.radius, height)
            Image { anchors.fill: parent; source: w.file ? "file://" + w.file : ""; sourceSize.width: 700; fillMode: Image.PreserveAspectCrop; asynchronous: true }
        }
        Text { visible: parent.paper; anchors { horizontalCenter: parent.horizontalCenter; bottom: parent.bottom; bottomMargin: th.px(14) } text: w.cfg.name ?? Qt.formatDate(Clock.now, "MMMM yyyy"); font.family: th.fontUi; font.italic: true; font.pixelSize: th.px(14); color: "#3a3640" }
    }
}

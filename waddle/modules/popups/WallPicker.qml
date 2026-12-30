import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
Panel {
    id: win
    name: "wallpaper"
    floating: true
    boxWidth: Math.min(th.px(900), (screen?.width ?? 1366) - th.px(60)); boxHeight: Math.min(th.px(620), room)
    property var files: []
    property bool loaded: false
    property string target: ""           // one screen, or "" for all
    readonly property string current: target ? Wall.pathFor(target) : Wall.main
    readonly property var hits: { const q = find.text.trim().toLowerCase(); return q ? files.filter(f => (Wall.nameOf(f) + (Wall.isLive(f) || Wall.isVideo(f) ? " live moving" : "")).toLowerCase().includes(q)) : files; }
    onOpened: find.input.forceActiveFocus()
    Process {
        running: true
        command: ["sh", "-c", 'find -L "$1" -maxdepth 3 -type f \\( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" -o -iname "*.mp4" -o -iname "*.webm" -o -iname "*.mkv" -o -iname "*.mov" -o -iname "*.gif" \\) 2>/dev/null | sort | head -600', "waddle", Config.expand(Config.o.wallpaper.folder)]
        stdout: StdioCollector { onStreamFinished: { win.files = [Wall.builtin, ...Wall.extra, ...Wall.lives.map(l => l.id), ...text.split("\n").filter(l => l)]; win.loaded = true; gv.currentIndex = Math.max(0, win.files.indexOf(win.current)); gv.positionViewAtIndex(gv.currentIndex, GridView.Contain); } }
    }
    Txt { x: th.px(24); y: th.px(16); text: "Wallpaper"; display: true; size: 34 }
    Row {
        anchors { right: parent.right; rightMargin: th.px(18) } y: th.px(18); spacing: th.px(8)
        Row { anchors.verticalCenter: parent.verticalCenter; spacing: th.px(5); Repeater { model: [th.accent, th.accent2, th.raised]; Rectangle { required property color modelData; width: th.px(18); height: width; radius: th.corner("swatch", width / 2, width); color: modelData; border.width: 1; border.color: th.outline } } }
        Segments { visible: Quickshell.screens.length > 1; options: [{ v: "", t: "All" }, ...Quickshell.screens.map(s => ({ v: s.name, t: s.name }))]; value: win.target; onPicked: v => win.target = v }
        IconBtn { icon: "view_carousel"; label: "Big pictures"; onClicked: { Panels.close(); Config.set("wallpaper.picker", "carousel"); Qt.callLater(() => Panels.open("wallpaper")); } }
        IconBtn { icon: "shuffle"; label: "Random"; onClicked: Wall.random() }
        IconBtn { icon: th.dark ? "dark_mode" : "light_mode"; label: "Light or dark"; onClicked: Config.set("appearance.mode", th.dark ? "light" : "dark") }
        Field { id: find; width: th.px(220); icon: "search"; placeholder: "Find a picture"
            onAccepted: if (win.hits[gv.currentIndex]) Wall.set(win.hits[gv.currentIndex], win.target)
            Keys.onPressed: e => {
                if (e.key === Qt.Key_Down) gv.moveCurrentIndexDown(); else if (e.key === Qt.Key_Up) gv.moveCurrentIndexUp();
                else if (e.key === Qt.Key_Right && input.cursorPosition === text.length) gv.moveCurrentIndexRight(); else if (e.key === Qt.Key_Left && !text) gv.moveCurrentIndexLeft(); else return;
                e.accepted = true;
            } }
    }
    GridView {
        id: gv
        x: th.px(16); y: th.px(72); width: parent.width - th.px(32); height: parent.height - y - th.px(14)
        clip: true; boundsBehavior: Flickable.StopAtBounds; cacheBuffer: 0
        readonly property int cols: Math.max(2, Math.round(width / th.px(212)))
        cellWidth: Math.floor(width / cols); cellHeight: Math.round(cellWidth * 0.6)
        model: win.hits
        highlightMoveDuration: Motion.fast
        delegate: Item {
            id: it
            required property string modelData
            required property int index
            readonly property bool on: modelData === win.current
            readonly property bool moving: Wall.isLive(modelData) || Wall.isVideo(modelData)
            readonly property string still: Wall.still(modelData)
            width: gv.cellWidth; height: gv.cellHeight
            ClippingRectangle {
                anchors { fill: parent; margins: th.px(6) }
                radius: th.corner("wallThumb", th.radiusM, height); color: th.card
                border.width: it.on ? 3 : GridView.isCurrentItem || it.GridView.isCurrentItem ? 2 : 0; border.color: it.on ? th.accent : th.sub
                scale: mm.pressed && Motion.moves ? 0.95 : 1; Behavior on scale { enabled: Motion.moves; Anim {} }
                Image {
                    anchors.fill: parent; source: it.still ? "file://" + it.still : ""; fillMode: Image.PreserveAspectCrop; asynchronous: true; cache: false; smooth: true
                    sourceSize.width: Math.round(gv.cellWidth * win.devicePixelRatio)
                    opacity: status === Image.Ready ? 1 : 0; Behavior on opacity { Fade { duration: Motion.normal } }
                    scale: mm.containsMouse && Motion.moves ? 1.07 : 1; Behavior on scale { enabled: Motion.moves; Fade { duration: Motion.slow } }
                }
                Rectangle { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: th.px(28); color: "#99000000"; opacity: mm.containsMouse ? 1 : 0; Behavior on opacity { Fade {} } Txt { x: th.px(10); width: parent.width - x * 2; height: parent.height; color: "white"; size: 11.5; text: it.modelData === Wall.builtin ? "Waddle default" : Wall.nameOf(it.modelData) } }
                Loader { anchors.fill: parent; active: Wall.isLive(it.modelData) && mm.containsMouse; sourceComponent: Component { Fx { kind: "live-" + it.modelData.slice(5) } } }
                Rectangle { visible: it.moving; x: th.px(8); y: th.px(8); width: mv.width + th.px(14); height: th.px(22); radius: th.corner("chip", height / 2, height); color: "#99000000"; Txt { id: mv; anchors.centerIn: parent; text: Wall.isLive(it.modelData) ? "Live" : "Video"; size: 10.5; font.weight: Font.Bold; color: "#ffffff" } }
                Icon { visible: Wall.isVideo(it.modelData) && !it.still; anchors.centerIn: parent; icon: "movie"; size: 40; color: th.sub }
                Rectangle { visible: it.on; x: parent.width - width - th.px(8); y: th.px(8); width: th.px(24); height: width; radius: th.corner("wallThumb", width / 2, width); color: th.accent; Icon { anchors.centerIn: parent; icon: "check"; size: 17; color: th.accentInk } }
            }
            MouseArea { id: mm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { gv.currentIndex = it.index; Wall.set(it.modelData, win.target); } }
        }
        WheelScroll { flick: gv }
        ScrollMark { flick: gv }
    }
    Empty { visible: win.loaded && win.hits.length === 0; width: parent.width; anchors.centerIn: parent; title: "No pictures"; body: "Looked in " + Config.o.wallpaper.folder }
}

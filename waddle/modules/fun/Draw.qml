import QtQuick
import QtQuick.Shapes
import Quickshell
import Quickshell.Io
import Quickshell.Wayland
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
// Scribble over the screen
Overlay {
    id: win
    name: "draw"
    dim: 0; clickCloses: false; color: "transparent"
    property var strokes: []
    property var gone: []
    property var now: null
    property string tool: "pen"         // pen | marker | line | box | circle | arrow
    property color ink: "#ff3b5c"
    property real thick: 5
    function push(s: var): void { strokes = [...strokes, s]; gone = []; }
    function undo(): void { if (!strokes.length) return; gone = [...gone, strokes[strokes.length - 1]]; strokes = strokes.slice(0, -1); cv.requestPaint(); }
    function redo(): void { if (!gone.length) return; strokes = [...strokes, gone[gone.length - 1]]; gone = gone.slice(0, -1); cv.requestPaint(); }
    Canvas {
        id: cv
        anchors.fill: parent; renderStrategy: Canvas.Cooperative
        function one(c: var, s: var): void {
            c.strokeStyle = s.c; c.lineWidth = s.w; c.lineCap = "round"; c.lineJoin = "round"; c.globalAlpha = s.t === "marker" ? 0.4 : 1; c.beginPath();
            const p = s.p, a = p[0], b = p[p.length - 1];
            if (s.t === "pen" || s.t === "marker") { c.moveTo(a[0], a[1]); for (let i = 1; i < p.length - 1; i++) c.quadraticCurveTo(p[i][0], p[i][1], (p[i][0] + p[i + 1][0]) / 2, (p[i][1] + p[i + 1][1]) / 2); c.lineTo(b[0] + 0.1, b[1]); }
            else if (s.t === "box") c.rect(Math.min(a[0], b[0]), Math.min(a[1], b[1]), Math.abs(b[0] - a[0]), Math.abs(b[1] - a[1]));
            else if (s.t === "circle") c.ellipse(Math.min(a[0], b[0]), Math.min(a[1], b[1]), Math.abs(b[0] - a[0]), Math.abs(b[1] - a[1]));
            else { c.moveTo(a[0], a[1]); c.lineTo(b[0], b[1]); if (s.t === "arrow") { const g = Math.atan2(b[1] - a[1], b[0] - a[0]), l = 12 + s.w * 2.4; for (const d of [2.6, -2.6]) { c.moveTo(b[0], b[1]); c.lineTo(b[0] + Math.cos(g + d) * l, b[1] + Math.sin(g + d) * l); } } }
            c.stroke(); c.globalAlpha = 1;
        }
        onPaint: { const c = getContext("2d"); c.reset(); for (const s of win.strokes) one(c, s); if (win.now) one(c, win.now); }
    }
    MouseArea { anchors.fill: parent; cursorShape: Qt.CrossCursor; onPressed: m => win.now = { t: win.tool, c: "" + win.ink, w: win.tool === "marker" ? win.thick * 4 : win.thick, p: [[m.x, m.y]] }; onPositionChanged: m => { if (win.now) { if (win.now.t === "pen" || win.now.t === "marker") win.now.p.push([m.x, m.y]); else win.now.p[1] = [m.x, m.y]; cv.requestPaint(); } } onReleased: { if (win.now) win.push(win.now); win.now = null; cv.requestPaint(); } }
    Rectangle {
        anchors.horizontalCenter: parent.horizontalCenter; y: parent.height - (height + th.px(24)) * win.t; width: bar.width + th.px(20); height: th.px(56); radius: th.corner("shotBar", th.radius, height); color: th.surface; border.width: 1; border.color: th.outline
        MouseArea { anchors.fill: parent }
        Row {
            id: bar
            anchors.centerIn: parent; spacing: th.px(5)
            Repeater { model: [["pen", "edit", "Pen"], ["marker", "ink_highlighter", "Marker"], ["line", "horizontal_rule", "Line"], ["arrow", "north_east", "Arrow"], ["box", "crop_square", "Box"], ["circle", "circle", "Circle"]]; IconBtn { required property var modelData; size: 38; icon: modelData[1]; label: modelData[2]; active: win.tool === modelData[0]; fill: false; onClicked: win.tool = modelData[0] } }
            Item { width: th.px(8); height: 1 }
            Repeater { model: ["#ff3b5c", "#ffb020", "#37d67a", "#3aa0ff", "#b06bff", "#ffffff", "#111111"]; Rectangle { required property string modelData; readonly property bool on: "" + win.ink === modelData; width: th.px(26); height: width; radius: width / 2; color: modelData; border.width: on ? 3 : 1; border.color: on ? th.accent : th.outline; anchors.verticalCenter: parent.verticalCenter; scale: on ? 1.2 : 1; Behavior on scale { Anim {} } TapHandler { onTapped: win.ink = modelData } } }
            Item { width: th.px(8); height: 1 }
            Slide { width: th.px(110); from: 2; to: 24; value: win.thick; onMoved: v => win.thick = v; anchors.verticalCenter: parent.verticalCenter }
            IconBtn { size: 38; icon: "undo"; label: "Undo"; onClicked: win.undo() } IconBtn { size: 38; icon: "redo"; label: "Redo"; onClicked: win.redo() } IconBtn { size: 38; icon: "delete"; label: "Clear"; onClicked: { win.strokes = []; cv.requestPaint(); } } IconBtn { size: 38; icon: "photo_camera"; label: "Save a picture"; onClicked: Shot.take("", win.screen?.name ?? "", false) } IconBtn { size: 38; icon: "close"; label: "Close"; onClicked: Panels.close() }
        }
    }
    root.Keys.onPressed: e => { if (e.modifiers & Qt.ControlModifier) { if (e.key === Qt.Key_Z) win.undo(); else if (e.key === Qt.Key_Y) win.redo(); } }
}

import QtQuick
import Quickshell.Wayland
import qs.config
import qs.services
import qs.widgets
// Freezes the screen, then: drag an area, click a window, or press Enter for everything.
Overlay {
    id: win
    name: "screenshot"
    dim: 0; clickCloses: false
    property bool snapping: false        // everything but the frozen picture is hidden while grim runs
    property bool edit: false
    property bool video: false
    property point from: Qt.point(0, 0)
    property rect sel: Qt.rect(0, 0, 0, 0)
    property bool dragging: false
    readonly property var mon: Hypr.monitorFor(screen)
    readonly property var wins: Hypr.toplevels.filter(t => t.workspace && t.workspace === mon?.activeWorkspace && t.lastIpcObject?.size).map(t => t.lastIpcObject).filter(o => !o.hidden).sort((a, b) => (a.floating ? 0 : 1) - (b.floating ? 0 : 1) || a.focusHistoryID - b.focusHistoryID)
        .map(o => Qt.rect(o.at[0] - screen.x, o.at[1] - screen.y, o.size[0], o.size[1]))
    readonly property rect hoverRect: { const p = ma.containsMouse ? Qt.point(ma.mouseX, ma.mouseY) : Qt.point(-1, -1); return wins.find(r => p.x >= r.x && p.y >= r.y && p.x < r.x + r.width && p.y < r.y + r.height) ?? Qt.rect(0, 0, width, height); }
    readonly property rect hole: dragging || sel.width > 0 ? sel : hoverRect
    Component.onCompleted: Hypr.refreshWindows()

    function take(r: rect): void {
        if (snapping) return;
        const x = Math.max(0, Math.round(r.x)), y = Math.max(0, Math.round(r.y)), w = Math.min(width - x, Math.round(r.width)), h = Math.min(height - y, Math.round(r.height));
        if (w < 2 || h < 2) return;
        const all = w >= width && h >= height, geo = `${x + screen.x},${y + screen.y} ${w}x${h}`;
        if (video) { const n = screen.name; Panels.close(); later.run = () => Shot.record(all ? "" : geo, all ? n : ""); later.restart(); return; }
        sel = Qt.rect(x, y, w, h); snapping = true;
        snap.run = () => { Shot.frozen = true; Shot.take(all ? "" : geo, all ? screen.name : "", edit); Shot.frozen = false; };
        snap.restart();
    }
    Timer { id: snap; property var run; interval: 90; onTriggered: { run(); done.restart(); } }
    Timer { id: done; interval: 420; onTriggered: { win.snapping = false; if (Motion.on) flash.restart(); else Panels.close(); } }
    Timer { id: later; property var run; interval: Motion.exit + 120; onTriggered: run() }

    ScreencopyView { id: still; anchors.fill: parent; captureSource: win.screen; live: false; paintCursor: Config.o.screenshot.cursor }
    Item {
        id: ui
        anchors.fill: parent; visible: !win.snapping && still.hasContent; opacity: win.t; focus: true
        Keys.onPressed: e => {
            if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_A) win.take(Qt.rect(0, 0, win.width, win.height));
            else if (e.key === Qt.Key_E) win.edit = !win.edit;
            else if (e.key === Qt.Key_V) win.video = !win.video;
            else return;
            e.accepted = true;
        }
        component Shade: Rectangle { color: "#80000000" }
        Shade { width: parent.width; height: Math.max(0, win.hole.y) }
        Shade { y: win.hole.y + win.hole.height; width: parent.width; height: Math.max(0, parent.height - y) }
        Shade { y: win.hole.y; width: Math.max(0, win.hole.x); height: win.hole.height }
        Shade { y: win.hole.y; x: win.hole.x + win.hole.width; width: Math.max(0, parent.width - x); height: win.hole.height }
        Rectangle { x: win.hole.x - 1; y: win.hole.y - 1; width: win.hole.width + 2; height: win.hole.height + 2; color: "transparent"; border.width: 2; border.color: win.video ? th.bad : th.accent }
        Rectangle {
            visible: win.dragging && win.sel.width > 4
            x: Math.max(4, Math.min(parent.width - width - 4, win.sel.x)); y: win.sel.y > height + 8 ? win.sel.y - height - 6 : win.sel.y + 6
            width: dim_.implicitWidth + th.px(16); height: th.px(24); radius: th.corner("tooltip", th.px(8), height); color: th.accent
            Txt { id: dim_; anchors.centerIn: parent; mono: true; size: 11.5; color: th.accentInk; text: Math.round(win.sel.width * win.devicePixelRatio) + " × " + Math.round(win.sel.height * win.devicePixelRatio) }
        }
        MouseArea {
            id: ma
            anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.CrossCursor; acceptedButtons: Qt.LeftButton | Qt.RightButton
            onPressed: m => { if (m.button === Qt.RightButton) return Panels.close(); win.from = Qt.point(m.x, m.y); win.sel = Qt.rect(m.x, m.y, 0, 0); }
            onPositionChanged: m => { if (!(pressedButtons & Qt.LeftButton)) return; if (Math.abs(m.x - win.from.x) + Math.abs(m.y - win.from.y) > 6) win.dragging = true; if (win.dragging) win.sel = Qt.rect(Math.min(m.x, win.from.x), Math.min(m.y, win.from.y), Math.abs(m.x - win.from.x), Math.abs(m.y - win.from.y)); }
            onReleased: m => { if (m.button !== Qt.LeftButton) return; const r = win.dragging ? win.sel : win.hoverRect; win.dragging = false; win.take(r); }
        }
        Rectangle {
            anchors.horizontalCenter: parent.horizontalCenter; y: parent.height - (height + th.px(28)) * win.t
            width: tools.implicitWidth + th.px(24); height: th.px(56); radius: th.corner("shotBar", th.radius, height); color: th.surface; border.width: 1; border.color: th.outline
            opacity: win.dragging ? 0.15 : 1; Behavior on opacity { Fade {} }
            MouseArea { anchors.fill: parent }
            Row {
                id: tools
                anchors.centerIn: parent; spacing: th.px(8)
                Segments { anchors.verticalCenter: parent.verticalCenter; options: [{ v: false, t: "Picture", icon: "photo_camera" }, { v: true, t: "Video", icon: "videocam" }]; value: win.video; onPicked: v => win.video = v }
                Txt { anchors.verticalCenter: parent.verticalCenter; text: "Drag an area or click a window"; color: th.sub; size: 12.5; leftPadding: th.px(6); rightPadding: th.px(6) }
                Btn { icon: "fullscreen"; text: "Whole screen"; onClicked: win.take(Qt.rect(0, 0, win.width, win.height)) }
                Btn { visible: !win.video; icon: "edit"; text: "Edit after"; primary: win.edit; onClicked: win.edit = !win.edit }
                IconBtn { icon: "close"; label: "Cancel"; onClicked: Panels.close() }
            }
        }
    }
    Rectangle { id: fl; x: win.sel.x; y: win.sel.y; width: win.sel.width; height: win.sel.height; color: "white"; opacity: 0; SequentialAnimation { id: flash; NumberAnimation { target: fl; property: "opacity"; from: 0.7; to: 0; duration: 220 } ScriptAction { script: Panels.close() } } }
}

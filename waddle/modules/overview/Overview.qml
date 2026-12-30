import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.widgets
// Every workspace with its windows. Drag a window to another one, click to go there, middle-click to close, or just type to search apps.
Overlay {
    id: win
    name: "overview"
    dim: 0.35
    readonly property var mon: Hypr.monitorFor(screen)
    readonly property int nowId: mon?.activeWorkspace?.id ?? 1
    readonly property int count: { const top = Math.max(nowId, ...Hypr.workspaces.filter(w => w.id > 0 && w.toplevels.values.length).map(w => w.id), 0); return Math.min(20, Math.max(Config.o.bar.workspaceCount, top + 1)); }
    readonly property int cols: Math.min(count, width > height ? 5 : 3) > 4 && count <= 6 ? 3 : Math.min(count, 5)
    readonly property int rows: Math.ceil(count / cols)
    readonly property real aspect: height / Math.max(1, width)
    readonly property real tileW: Math.min((width - th.px(80) - (cols - 1) * th.px(16)) / cols, ((height - th.px(190)) / rows - th.px(16)) / aspect, th.px(420))
    readonly property real tileH: tileW * aspect
    property int cur: 1
    property var dragged: null
    property int dropOn: -1
    onOpened: { cur = nowId; Hypr.refreshWindows(); }
    function go(id: int): void { Panels.close(); Hypr.goTo(id); }
    function at(x: real, y: real): int { const c = Math.floor((x - grid.x) / (tileW + grid.columnSpacing)), r = Math.floor((y - grid.y) / (tileH + grid.rowSpacing)); const i = r * cols + c; return c >= 0 && c < cols && r >= 0 && i < count ? i + 1 : -1; }

    Item {
        id: stage
        anchors.fill: parent; focus: true; opacity: win.t
        scale: Motion.moves ? 1.12 - 0.12 * win.t : 1
        Keys.onPressed: e => {
            const n = win.count, d = ({ [Qt.Key_Left]: -1, [Qt.Key_Right]: 1, [Qt.Key_Up]: -win.cols, [Qt.Key_Down]: win.cols, [Qt.Key_Tab]: 1, [Qt.Key_Backtab]: -1 })[e.key];
            if (d) win.cur = e.key === Qt.Key_Tab || e.key === Qt.Key_Backtab ? (win.cur - 1 + d + n) % n + 1 : Math.max(1, Math.min(n, win.cur + d));
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter) win.go(win.cur);
            else if (e.key >= Qt.Key_1 && e.key <= Qt.Key_9) win.go(e.key - Qt.Key_0);
            else if (e.text.trim() && !(e.modifiers & (Qt.ControlModifier | Qt.MetaModifier | Qt.AltModifier))) Panels.open("launcher", -1, win.screen, e.text);
            else return;
            e.accepted = true;
        }
        Tap {
            id: sb
            anchors.horizontalCenter: parent.horizontalCenter; y: grid.y - height - th.px(26); width: th.px(360); height: th.px(44); radius: th.corner("overviewSearch", th.radiusM, height); fillColor: th.glass; border.width: 1; border.color: th.outline
            onClicked: Panels.open("launcher", -1, win.screen)
            Icon { x: th.px(14); anchors.verticalCenter: parent.verticalCenter; icon: "search"; color: th.sub; size: 20 }
            Txt { x: th.px(44); height: parent.height; text: "Type to search"; color: th.sub }
        }
        Grid {
            id: grid
            anchors.horizontalCenter: parent.horizontalCenter; y: (parent.height - height) / 2 + th.px(28)
            columns: win.cols; columnSpacing: th.px(16); rowSpacing: th.px(16)
            Repeater {
                model: win.count
                Rectangle {
                    id: tile
                    required property int index
                    readonly property int wid: index + 1
                    readonly property bool hot: win.dropOn === wid && win.dragged
                    width: win.tileW; height: win.tileH; radius: th.corner("workspaceTile", th.radiusM, height)
                    color: hot ? th.accentDim : th.glass
                    Behavior on color { CFade {} }
                    border.width: win.cur === wid || hot ? 2 : 1; border.color: win.cur === wid || hot ? th.accent : th.outline
                    Txt { anchors.centerIn: parent; text: tile.wid; display: true; size: 60; color: Qt.alpha(th.text, 0.13) }
                    MouseArea { anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: win.go(tile.wid); onPositionChanged: win.cur = tile.wid }
                }
            }
        }
        Repeater {
            model: ScriptModel { values: Hypr.toplevels.filter(t => t.workspace?.id > 0 && t.workspace.id <= win.count && t.lastIpcObject?.size) }
            Item {
                id: w
                required property var modelData
                readonly property var ipc: modelData.lastIpcObject
                readonly property var m: modelData.monitor ?? win.mon
                readonly property real mw: (m?.width ?? win.width) / (m?.scale || 1)
                readonly property real k: win.tileW / Math.max(1, mw)
                readonly property int i: (modelData.workspace?.id ?? 1) - 1
                readonly property real homeX: grid.x + (i % win.cols) * (win.tileW + grid.columnSpacing) + (ipc.at[0] - (m?.x ?? 0)) * k
                readonly property real homeY: grid.y + Math.floor(i / win.cols) * (win.tileH + grid.rowSpacing) + (ipc.at[1] - (m?.y ?? 0)) * k
                width: Math.max(12, ipc.size[0] * k); height: Math.max(12, ipc.size[1] * k)
                x: homeX; y: homeY; z: grab.drag.active ? 100 : ipc.floating ? 2 : 1
                Behavior on x { enabled: Motion.moves && !grab.drag.active && win.t > 0.99; Anim {} }
                Behavior on y { enabled: Motion.moves && !grab.drag.active && win.t > 0.99; Anim {} }
                scale: grab.drag.active ? 1.06 : grab.containsMouse && Motion.moves ? 1.02 : 1; Behavior on scale { enabled: Motion.moves; Anim {} }
                opacity: grab.drag.active ? 0.85 : 1
                Rectangle { anchors.fill: parent; radius: th.corner("windowPreview", th.px(6), height); color: th.raised; border.width: 1; border.color: grab.containsMouse ? th.accent : th.outline }
                ScreencopyView { id: pic; anchors { fill: parent; margins: 1 } captureSource: w.modelData.wayland; live: false }
                // a still picture is enough; it is only refreshed while you point at it
                Timer { running: win.shown && grab.containsMouse && !grab.drag.active; interval: 500; repeat: true; triggeredOnStart: true; onTriggered: if (pic.hasContent) pic.captureFrame() }
                AppIcon {
                    size: Math.max(16, Math.min(44, w.height / th.scale * 0.32)); anchors.centerIn: parent
                    readonly property var e: Apps.find(w.modelData.wayland?.appId ?? w.ipc.class ?? "")
                    icon: e?.icon || w.ipc.class || ""; name: w.ipc.class ?? ""
                }
                MouseArea {
                    id: grab
                    anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; acceptedButtons: Qt.LeftButton | Qt.MiddleButton
                    drag.target: w; drag.threshold: 8
                    onPositionChanged: if (drag.active) { win.dragged = w.modelData; win.dropOn = win.at(w.x + w.width / 2, w.y + w.height / 2); }
                    onReleased: {
                        if (!win.dragged) return;
                        const to = win.dropOn, from = w.modelData.workspace?.id;
                        win.dragged = null; win.dropOn = -1;
                        w.x = Qt.binding(() => w.homeX); w.y = Qt.binding(() => w.homeY);
                        if (to > 0 && to !== from) { Hypr.moveWindow(w.modelData, to); again.restart(); }
                    }
                    onClicked: e => { if (e.button === Qt.MiddleButton) { Hypr.closeWindow(w.modelData); again.restart(); } else { Panels.close(); Hypr.focusWindow(w.modelData); } }
                }
            }
        }
        Txt {
            anchors.horizontalCenter: parent.horizontalCenter; y: grid.y + grid.height + th.px(18); color: th.sub; size: 12.5
            text: "Drag windows between workspaces. Middle-click closes one."
        }
    }
    Timer { id: again; interval: 180; onTriggered: Hypr.refreshWindows() }
}

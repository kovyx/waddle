import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.widgets
// The desktop: widgets you can drag around, and a right-click menu
PanelWindow {
    id: win
    required property var modelData
    screen: modelData
    readonly property var o: Config.o.widgets
    readonly property bool first: modelData === Quickshell.screens[0]
    readonly property var items: Config.list(o.items)
    readonly property bool edit: Modes.editDesk && first
    color: "transparent"
    WlrLayershell.namespace: "waddle-desk"
    WlrLayershell.layer: edit ? WlrLayer.Top : WlrLayer.Bottom
    WlrLayershell.keyboardFocus: edit ? WlrKeyboardFocus.Exclusive : WlrKeyboardFocus.None
    anchors { left: true; right: true; top: true; bottom: true }
    property int picked: -1
    function put(i: int, p: var): void { const l = items.slice(); l[i] = Object.assign({}, l[i], p); Config.set("widgets.items", l); }
    function add(t: string): void { Config.set("widgets.items", [...items, { t, s: 0, x: 0.5, y: 0.4, z: 1 }]); picked = items.length - 1; }
    function drop(i: int): void { const l = items.slice(); l.splice(i, 1); picked = -1; Config.set("widgets.items", l); }

    Rectangle { anchors.fill: parent; color: Qt.alpha("#000000", 0.45); opacity: win.edit ? 1 : 0; visible: opacity > 0; Behavior on opacity { Fade { duration: Motion.normal } } }
    MouseArea {
        anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton
        onClicked: m => {
            if (win.edit) { win.picked = -1; return; }
            if (menu.open) { menu.open = false; return; }
            if (m.button === Qt.RightButton && win.o.menu) { menu.px = m.x; menu.py = m.y; menu.open = true; }
        }
        onDoubleClicked: m => { if (m.button === Qt.LeftButton && !win.edit) Panels.open("launcher"); }
    }
    Repeater {
        model: win.o.enabled && win.first ? win.items.length : 0
        Item {
            id: cell
            required property int index
            readonly property var it: win.items[index] ?? ({ t: "", x: 0, y: 0 })
            readonly property var kind: Kinds.get(it.t)
            readonly property real k: Math.max(0.4, it.z ?? 1)
            readonly property bool sel: win.edit && win.picked === index
            width: Math.max(20, (ld.item?.implicitWidth ?? 0) * k); height: Math.max(20, (ld.item?.implicitHeight ?? 0) * k)
            readonly property real homeX: Math.round((win.width - width) * (it.x ?? 0.5))
            readonly property real homeY: Math.round((win.height - height) * (it.y ?? 0.5))
            x: dh.active ? x : homeX; y: dh.active ? y : homeY
            Behavior on x { enabled: Motion.moves && !dh.active && cell.up; Anim { duration: Motion.slow } }
            Behavior on y { enabled: Motion.moves && !dh.active && cell.up; Anim { duration: Motion.slow } }
            property bool up: false
            opacity: up ? 1 : 0; Behavior on opacity { Fade { duration: Motion.slow } }
            Timer { running: true; interval: 160 + cell.index * 90; onTriggered: cell.up = true }
            transform: Translate { y: cell.up || !Motion.moves ? 0 : th.px(26); Behavior on y { Anim { duration: Motion.slow * 1.4 } } }
            rotation: dh.active && Motion.moves ? 1.5 : 0; Behavior on rotation { Anim {} }
            Loader { id: ld; source: cell.kind ? "w/" + cell.kind.file + ".qml" : ""; scale: cell.k; transformOrigin: Item.TopLeft; onLoaded: item.cfg = Qt.binding(() => cell.it) }
            MouseArea { anchors.fill: parent; enabled: win.edit; visible: win.edit; cursorShape: Qt.SizeAllCursor; onPressed: { win.picked = cell.index; if (Custom.on) Custom.pick("widget/" + cell.it.t, ""); } onWheel: w => win.put(cell.index, { z: Math.max(0.5, Math.min(2.6, cell.k + (w.angleDelta.y > 0 ? 0.08 : -0.08))) }) }
            DragHandler {
                id: dh
                enabled: win.edit
                xAxis { minimum: 0; maximum: win.width - cell.width } yAxis { minimum: 0; maximum: win.height - cell.height }
                onActiveChanged: { if (active) win.picked = cell.index; else win.put(cell.index, { x: Math.max(0, Math.min(1, cell.x / Math.max(1, win.width - cell.width))), y: Math.max(0, Math.min(1, cell.y / Math.max(1, win.height - cell.height))) }); }
            }
            Rectangle { anchors { fill: parent; margins: -th.px(6) } visible: win.edit; color: "transparent"; radius: th.corner("widget", th.radius, height); border.width: cell.sel ? 2 : 1; border.color: cell.sel ? th.accent : "#66ffffff" }
            Row {
                visible: cell.sel && !dh.active; z: 5; spacing: th.px(4)
                x: Math.max(-cell.x + 4, Math.min(win.width - cell.x - width - 4, (parent.width - width) / 2)); y: cell.y > th.px(56) ? -th.px(50) : parent.height + th.px(12)
                component B: IconBtn { size: 38; fillColor: th.surface }
                B { visible: (cell.kind?.styles.length ?? 0) > 1; icon: "styler"; label: "Next style"; onClicked: win.put(cell.index, { s: ((cell.it.s ?? 0) + 1) % cell.kind.styles.length }) }
                B { icon: "remove"; label: "Smaller"; onClicked: win.put(cell.index, { z: Math.max(0.5, cell.k - 0.1) }) }
                B { icon: "add"; label: "Bigger"; onClicked: win.put(cell.index, { z: Math.min(2.6, cell.k + 0.1) }) }
                B { icon: "brush"; label: "Style"; onClicked: Custom.start("widget/" + cell.it.t) }
                B { icon: "delete"; label: "Remove"; iconColor: th.bad; onClicked: win.drop(cell.index) }
            }
        }
    }
    // --- edit bar
    Rectangle {
        id: tray
        visible: opacity > 0; opacity: win.edit ? 1 : 0; Behavior on opacity { Fade {} }
        readonly property real aside: Custom.on ? Custom.room : 0; width: Math.min(parent.width - aside - th.px(40), th.px(980)); height: fl.implicitHeight + th.px(68); radius: th.corner("panel", th.radius, height); color: Qt.alpha(th.bg, 0.94); border.width: 1; border.color: th.outline
        x: (Custom.right ? 0 : aside) + (parent.width - aside - width) / 2
        DragHandler {}
        y: win.edit ? parent.height - height - th.gap : parent.height; Behavior on y { enabled: Motion.moves; Anim { duration: Motion.enter } }
        Txt { x: th.px(18); y: th.px(10); height: th.px(34); text: "Desktop widgets"; display: true; size: 25 }
        Txt { x: th.px(176); y: th.px(10); height: th.px(34); text: "Drag to move, scroll to resize. This box moves too"; size: 12; color: th.sub }
        Btn { anchors { right: parent.right; rightMargin: th.px(12) } y: th.px(10); height: th.px(34); text: "Done"; icon: "check"; primary: true; onClicked: { if (Custom.on) Custom.stop(); Modes.editDesk = false; } }
        Flow {
            id: fl
            x: th.px(14); y: th.px(54); width: parent.width - x * 2; spacing: th.px(6)
            Repeater { model: Kinds.all; Btn { required property var modelData; height: th.px(32); icon: modelData.icon; text: modelData.name; onClicked: win.add(modelData.t) } }
        }
    }
    Item { focus: win.edit; Keys.onEscapePressed: Modes.editDesk = false; Keys.onReturnPressed: Modes.editDesk = false; Keys.onDeletePressed: if (win.picked >= 0) win.drop(win.picked); Keys.onPressed: e => { const i = win.picked, it = win.items[i], d = 0.01; if (!it) return; if (e.key === Qt.Key_Left) win.put(i, { x: Math.max(0, it.x - d) }); else if (e.key === Qt.Key_Right) win.put(i, { x: Math.min(1, it.x + d) }); else if (e.key === Qt.Key_Up) win.put(i, { y: Math.max(0, it.y - d) }); else if (e.key === Qt.Key_Down) win.put(i, { y: Math.min(1, it.y + d) }); } }
    // --- right-click menu
    Rectangle {
        id: menu
        readonly property QtObject th: Skins.of("menu")
        property bool open: false
        property real px: 0
        property real py: 0
        readonly property var rows: [{ i: "wallpaper", t: "Change wallpaper", r: () => Panels.open("wallpaper") }, { i: "shuffle", t: "Random wallpaper", r: () => Wall.random() }, { i: "brush", t: "Customise everything", r: () => Custom.start("all") }, { i: "widgets", t: "Edit widgets", r: () => { Config.set("widgets.enabled", true); Modes.editDesk = true; } }, { i: "styler", t: "Looks", r: () => Panels.settings("looks") }, null,
            { i: "terminal", t: "Terminal", r: () => Quickshell.execDetached([Config.o.launcher.terminal]) }, { i: "dashboard", t: "Dashboard", r: () => Panels.open("dash") }, { i: "sports_esports", t: "Arcade", r: () => Panels.open("arcade") }, { i: "pets", t: Config.o.pet.enabled ? "Send Tux away" : "Call Tux", r: () => Config.set("pet.enabled", !Config.o.pet.enabled) }, null, { i: "settings", t: "Settings", r: () => Panels.settings("") }]
        width: th.px(226); height: mc.implicitHeight + th.px(12); radius: th.corner("menu", th.radiusM, height); color: Qt.alpha(th.bg, Math.max(0.72, th.glassAlpha)); border.width: 1; border.color: th.outline
        x: Math.min(px, win.width - width - 8); y: Math.min(py, win.height - height - 8)
        transformOrigin: Item.TopLeft; scale: open || !Motion.moves ? 1 : 0.86; opacity: open ? 1 : 0; visible: opacity > 0
        Behavior on scale { Anim { duration: Motion.normal } } Behavior on opacity { Fade {} }
        Column {
            id: mc
            x: th.px(6); y: th.px(6); width: parent.width - x * 2
            Repeater {
                model: menu.rows
                Loader {
                    id: ml
                    required property var modelData
                    width: mc.width; height: modelData ? th.px(34) : th.px(9)
                    sourceComponent: modelData ? row : line
                    Component { id: line; Item { Rectangle { width: parent.width - th.px(16); height: 1; color: th.outline; anchors.centerIn: parent } } }
                    Component { id: row; Tap { flat: true; radius: th.corner("row", th.radiusS, height); onClicked: { menu.open = false; ml.modelData.r(); } Icon { x: th.px(10); height: parent.height; icon: ml.modelData.i; size: 18; color: th.sub } Txt { x: th.px(38); height: parent.height; text: ml.modelData.t; size: 13 } } }
                }
            }
        }
    }
    readonly property string busy: Panels.current
    onBusyChanged: menu.open = false
}

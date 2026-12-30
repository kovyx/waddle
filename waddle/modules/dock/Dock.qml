import QtQuick
import Quickshell
import Quickshell.Wayland
import qs.config
import qs.services
import qs.widgets
PanelWindow {
    id: win
    required property var modelData
    screen: modelData
    readonly property QtObject th: Skins.of("dock")
    readonly property var o: Config.o.dock
    readonly property int spill: Math.ceil(Math.min(26, th.px(th.look.glow ?? 0)))
    readonly property bool low: o.position === "bottom" || (o.position !== "top" && Config.o.bar.position !== "bottom")      // auto: opposite the bar
    readonly property int gap: th.px(o.edgeGap)
    readonly property var mon: Hypr.monitorFor(screen)
    readonly property bool emptyDesk: Hypr.present && !(mon?.activeWorkspace?.toplevels.values.length ?? 0)
    readonly property bool out: !o.autohide || Custom.on || emptyDesk || hov.hovered || linger.running || menu.visible
    readonly property int pad: th.px(20)
    readonly property int box: th.px(o.iconSize)
    readonly property int tall: box + th.px(20)
    color: "transparent"
    WlrLayershell.namespace: "waddle-dock"
    WlrLayershell.layer: WlrLayer.Top
    anchors { bottom: low; top: !low }
    exclusiveZone: o.autohide ? 0 : tall + win.gap
    implicitWidth: Math.max(200, row.implicitWidth + th.px(20) + pad * 2)
    implicitHeight: tall + win.gap + Math.max(th.px(o.magnify ? 24 : 6), spill)
    mask: Region { x: slab.x; width: slab.width; y: win.out ? (win.low ? slab.y : 0) : win.low ? win.height - 3 : 0; height: win.out ? win.height - (win.low ? slab.y : 0) : 3 }
    Timer { id: linger; interval: Math.max(1, win.o.hideDelay) }
    HoverHandler { id: hov; onHoveredChanged: if (!hovered) linger.restart() }
    readonly property real mx: hov.hovered && out ? hov.point.position.x : -9999

    readonly property var items: {
        const out = [], seen = new Map();
        for (const id of Config.list(o.pinned)) { const it = { id, pinned: true, tops: [] }; seen.set(id.toLowerCase(), it); out.push(it); }
        if (o.showRunning) for (const t of Hypr.toplevels) {
            const cls = t.wayland?.appId || t.lastIpcObject?.class || "";
            if (!cls) continue;
            const real = Apps.find(cls)?.id || cls, k = real.toLowerCase();
            let it = seen.get(k) ?? seen.get(cls.toLowerCase());
            if (!it) { it = { id: real, pinned: false, tops: [] }; seen.set(k, it); out.push(it); }
            it.tops.push(t);
        }
        return out;
    }
    function ask(it: var, at: Item): void { menu.item = it; menu.at = at; menu.visible = true; }
    function use(it: var): void {
        if (!it.tops.length) { const e = Apps.find(it.id); if (e) Apps.launch(e); return; }
        const at = it.tops.findIndex(t => t.activated);
        Hypr.focusWindow(it.tops[(at + 1) % it.tops.length]);
    }
    function pin(id: string, on: bool): void { const l = Config.list(o.pinned).filter(x => x !== id); Config.set("dock.pinned", on ? [...l, id] : l); }

    Item {
        id: slab
        readonly property string skinId: "dock"
        width: row.implicitWidth + th.px(20); height: win.tall
        Behavior on width { enabled: Motion.moves; Anim { duration: Motion.slow; easing.type: Easing.OutCubic } }
        x: (parent.width - width) / 2
        readonly property real home: win.low ? win.height - height - win.gap : win.gap
        property real shift: win.out ? 0 : (win.low ? 1 : -1) * (height + win.gap + 4)
        Behavior on shift { enabled: Motion.moves; Anim { duration: Motion.enter; easing.overshoot: 0.8 } }
        y: home + shift
        opacity: Motion.moves || win.out ? 1 : 0
        TapHandler { acceptedButtons: Qt.RightButton; onTapped: win.ask(null, slab) }
        Glass { anchors.fill: parent; radius: th.corner("dock", th.radius, height) }
        Picker { search: slab }
        Row {
            id: row
            anchors.centerIn: parent; spacing: th.px(win.o.spacing)
            Item {
                visible: win.o.launcherButton; width: win.box; height: win.box
                Tux { id: tux; visible: Theme.a.penguin; size: win.o.iconSize * 0.92; anchors.centerIn: parent; scale: 1 + (lh.hovered && Motion.moves ? 0.12 : 0); Behavior on scale { enabled: Motion.moves; Anim {} } }
                Icon { visible: !Theme.a.penguin; anchors.centerIn: parent; icon: "apps"; size: win.o.iconSize * 0.7 }
                HoverHandler { id: lh; cursorShape: Qt.PointingHandCursor }
                TapHandler { onTapped: { tux.hop(); Panels.toggle("launcher", -1, win.screen); } }
            }
            Rectangle { visible: win.o.launcherButton && win.items.length > 0; width: 1; height: win.box * 0.6; anchors.verticalCenter: parent.verticalCenter; color: th.outline }
            Repeater {
                model: ScriptModel { values: win.items; objectProp: "id" }
                Item {
                    id: di
                    readonly property var sort: modelData.pinned ? { path: "dock.pinned", id: modelData.id, group: "dock", across: true } : null
                    required property var modelData
                    readonly property var entry: Apps.find(modelData.id)
                    readonly property bool live: modelData.tops.length > 0
                    readonly property bool focus_: modelData.tops.some(t => t.activated)
                    width: win.box; height: win.box
                    readonly property real near: win.o.magnify && Motion.moves && win.mx > -999 ? Math.max(0, 1 - Math.abs(win.mx - (slab.x + row.x + x + width / 2)) / (win.box * 1.9)) : 0
                    AppIcon {
                        id: pic
                        anchors.centerIn: parent; size: win.o.iconSize * 0.92
                        icon: di.entry?.icon || di.modelData.id; name: di.entry?.name || di.modelData.id
                        transformOrigin: win.low ? Item.Bottom : Item.Top
                        scale: 1 + (win.o.magnifyScale - 1) * di.near * di.near
                        Behavior on scale { enabled: Motion.moves; Fade { duration: Motion.fast * 0.7 } }
                        transform: Translate { id: jump }
                    }
                    SequentialAnimation { id: bounce; loops: 2; NumberAnimation { target: jump; property: "y"; to: (win.low ? -1 : 1) * th.px(16); duration: 160 * Motion.k; easing.type: Easing.OutQuad } NumberAnimation { target: jump; property: "y"; to: 0; duration: 200 * Motion.k; easing.type: Easing.InQuad } }
                    Row {
                        visible: win.o.dots
                        anchors.horizontalCenter: parent.horizontalCenter; y: win.low ? parent.height + th.px(2) : -th.px(6); spacing: th.px(3)
                        Repeater { model: Math.min(3, di.modelData.tops.length); Rectangle { width: th.px(di.focus_ && di.modelData.tops.length === 1 ? 12 : 5); height: th.px(4); radius: th.corner("dockDot", height / 2, height); color: di.focus_ ? th.accent : th.sub; Behavior on width { enabled: Motion.moves; Anim {} } } }
                    }
                    MouseArea {
                        anchors.fill: parent; acceptedButtons: Qt.LeftButton | Qt.RightButton | Qt.MiddleButton; cursorShape: Qt.PointingHandCursor
                        onClicked: m => {
                            if (m.button === Qt.RightButton) win.ask(di.modelData, di);
                            else if (m.button === Qt.MiddleButton) { if (di.entry) Apps.launch(di.entry); }
                            else { if (!di.live && Motion.moves) bounce.restart(); win.use(di.modelData); }
                        }
                    }
                }
            }
        }
    }
    PopupWindow {
        id: menu
        property var item: null
        property Item at: null
        visible: false
        grabFocus: true
        color: "transparent"
        anchor { item: menu.at; edges: win.low ? Edges.Top : Edges.Bottom; gravity: win.low ? Edges.Top : Edges.Bottom; margins { top: -th.px(12); bottom: -th.px(12) } }
        implicitWidth: th.px(200); implicitHeight: mc.implicitHeight + th.px(12)
        component Line: Tap { property string t; property string i; width: parent?.width ?? 0; height: th.px(34); flat: true; radius: th.corner("row", th.radiusS, height); Icon { icon: parent.parent.i; size: 18; x: th.px(9); anchors.verticalCenter: parent.verticalCenter } Txt { x: th.px(36); height: parent.height; width: parent.width - x; text: parent.parent.t; size: 12.5 } }
        Rectangle {
            anchors.fill: parent; radius: th.corner("dockMenu", th.radiusM, 0); color: th.surface; border.width: 1; border.color: th.outline
            Column {
                id: mc
                x: th.px(6); y: th.px(6); width: parent.width - th.px(12)
                Line { visible: !!menu.item; i: "add"; t: "New window"; onClicked: { const e = Apps.find(menu.item.id); if (e) Apps.launch(e); menu.visible = false; } }
                Line { visible: !!menu.item; i: "keep"; t: menu.item?.pinned ? "Unpin" : "Pin to dock"; onClicked: { win.pin(menu.item.id, !menu.item.pinned); menu.visible = false; } }
                Line { i: "tune"; t: "Dock settings"; onClicked: { menu.visible = false; Panels.settings("dock"); } }
                Line { i: "visibility_off"; t: "Remove the dock"; onClicked: { menu.visible = false; Actions.get("dock").run(); } }
                Line { visible: (menu.item?.tops.length ?? 0) > 0; i: "close"; t: (menu.item?.tops.length ?? 0) > 1 ? "Close all windows" : "Close window"; onClicked: { for (const t of menu.item.tops) Hypr.closeWindow(t); menu.visible = false; } }
            }
        }
    }
}

import QtQuick
import Quickshell
import qs.config
import qs.services
import qs.widgets
import qs.modules.bar
BarItem {
    id: it
    clickable: false; sidePad: 4
    shownInBar: Hypr.present
    readonly property var o: Config.o.bar
    readonly property var mine: Hypr.workspaces.filter(w => w.id > 0 && (!w.monitor || !bar?.monitor || w.monitor.name === bar.monitor.name))
    readonly property int activeId: bar?.monitor?.activeWorkspace?.id ?? 1
    readonly property bool several: Quickshell.screens.length > 1
    // The first few always show (on one screen); used ones beyond that are added
    readonly property var ids: {
        const s = new Set(mine.map(w => w.id));
        if (!several) for (let i = 1; i <= o.workspaceCount; i++) s.add(i);
        s.add(activeId);
        return [...s].sort((a, b) => a - b);
    }
    readonly property int activeIndex: ids.indexOf(activeId)
    onScrolled: d => { if (o.workspaceScroll) Hypr.goTo(d > 0 ? "r-1" : "r+1"); }

    Item {
        height: parent.height
        width: cells.width
        // The blob: front edge rushes ahead, back edge catches up
        Rectangle {
            id: blob
            readonly property Item cell: rep.count > it.activeIndex && it.activeIndex >= 0 ? rep.itemAt(it.activeIndex) : null
            property real l: cell ? cell.x : 0
            property real r: cell ? cell.x + cell.width : 0
            property bool fwd: true
            property real prev: 0
            onCellChanged: if (cell) { fwd = cell.x >= prev; prev = cell.x; }
            Behavior on l { enabled: Motion.moves; NumberAnimation { duration: blob.fwd ? Motion.slow : Motion.normal * 0.8; easing.type: Easing.OutCubic } }
            Behavior on r { enabled: Motion.moves; NumberAnimation { duration: blob.fwd ? Motion.normal * 0.8 : Motion.slow; easing.type: Easing.OutCubic } }
            x: l; width: r - l
            height: it.o.workspaceStyle === "dots" ? th.px(10) : th.px(Math.min(26, it.o.height - 12))
            anchors.verticalCenter: parent.verticalCenter
            radius: th.corner("workspace", height / 2, height); color: th.accent
        }
        Row {
            id: cells
            height: parent.height
            spacing: th.px(it.o.workspaceStyle === "dots" ? 6 : 2)
            Repeater {
                id: rep
                model: it.ids
                Item {
                    id: c
                    required property int modelData
                    readonly property bool active: modelData === it.activeId
                    readonly property var ws: it.mine.find(w => w.id === modelData) ?? null
                    readonly property var tops: ws ? Array.from(ws.toplevels.values) : []
                    readonly property bool used: tops.length > 0
                    readonly property bool dots: it.o.workspaceStyle === "dots"
                    readonly property bool icons: it.o.workspaceStyle === "icons" && used
                    height: cells.height
                    width: dots ? th.px(active ? 26 : 10) : icons ? Math.max(th.px(28), ic.implicitWidth + th.px(12)) : th.px(active ? 34 : 26)
                    Behavior on width { enabled: Motion.moves; Anim {} }
                    Rectangle {
                        visible: c.dots && !c.active
                        anchors.centerIn: parent; width: th.px(c.used ? 10 : 7); height: width; radius: th.corner("workspaceDot", width / 2, width)
                        color: c.ws?.urgent ? th.bad : c.used ? th.sub : th.cardPress
                    }
                    Txt {
                        visible: !c.dots && !c.icons
                        anchors.centerIn: parent; anchors.verticalCenterOffset: 1
                        text: c.modelData; display: true; size: 17
                        color: c.active ? th.accentInk : c.ws?.urgent ? th.bad : c.used ? th.text : th.faint
                        Behavior on color { CFade {} }
                        scale: hov.hovered && !c.active && Motion.moves ? 1.25 : 1
                        Behavior on scale { enabled: Motion.moves; Anim {} }
                    }
                    Row {
                        id: ic; visible: c.icons; anchors.centerIn: parent; spacing: th.px(2)
                        Repeater { model: c.icons ? c.tops.slice(0, 3) : []; AppIcon { required property var modelData; size: 17; icon: Apps.iconFor(modelData.wayland?.appId ?? ""); name: modelData.title } }
                    }
                    HoverHandler { id: hov; cursorShape: Qt.PointingHandCursor }
                    TapHandler { onTapped: Hypr.goTo(c.modelData) }
                    TapHandler { acceptedButtons: Qt.RightButton; onTapped: Panels.toggle("overview", -1, it.bar.screen) }
                }
            }
        }
    }
    Rectangle {
        visible: Hypr.specialName !== ""
        anchors.verticalCenter: parent.verticalCenter
        width: th.px(24); height: width; radius: th.corner("special", width / 2, width); color: th.accent2
        Icon { anchors.centerIn: parent; icon: "star"; size: 15; fill: true; color: th.accent2Ink }
        TapHandler { onTapped: Hypr.special(Hypr.specialName) }
    }
}

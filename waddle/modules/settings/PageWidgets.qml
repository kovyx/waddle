import QtQuick
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
Column {
    id: pg
    width: parent?.width ?? 0
    readonly property var items: Config.list(Config.o.widgets.items)
    function put(i: int, p: var): void { const l = items.slice(); l[i] = Object.assign({}, l[i], p); Config.set("widgets.items", l); }
    Group {
        title: "Desktop widgets"
        OptToggle { title: "Show widgets"; path: "widgets.enabled"; words: "desktop" }
        Opt { title: "Place them"; desc: "Drag, resize and add widgets right on the desktop. Super+Shift+W"; words: "edit move widget"; Btn { text: "Edit desktop"; icon: "widgets"; primary: true; onClicked: { Config.set("widgets.enabled", true); Panels.settingsOpen = false; Modes.editDesk = true; } } }
        OptSlide { title: "Card opacity"; path: "widgets.opacity"; words: "transparent glass"; from: 0; to: 1; step: 0.05; shows: 100; unit: "%" }
        OptToggle { title: "Right-click menu on the desktop"; path: "widgets.menu" }
    }
    Group {
        title: "On the desktop"
        Repeater { model: pg.items.length; Opt { id: o; required property int index; readonly property var it: pg.items[index] ?? ({ t: "" }); readonly property var k: Kinds.get(it.t); title: k?.name ?? it.t; words: "widget"
            Row { spacing: th.px(8); Field { visible: o.it.t === "photo"; width: th.px(190); placeholder: "~/Pictures/me.jpg"; text: o.it.file ?? ""; onAccepted: t => pg.put(o.index, { file: t }) } Btn { visible: (o.k?.styles.length ?? 0) > 1; text: o.k?.styles[o.it.s ?? 0] ?? ""; icon: "styler"; onClicked: pg.put(o.index, { s: ((o.it.s ?? 0) + 1) % o.k.styles.length }) } IconBtn { icon: "delete"; label: "Remove"; onClicked: { const l = pg.items.slice(); l.splice(o.index, 1); Config.set("widgets.items", l); } } } } }
        Opt { title: "Add one"; words: "new widget " + Kinds.all.map(k => k.name).join(" "); below: Flow { width: parent.width; spacing: th.px(6); bottomPadding: th.px(8); Repeater { model: Kinds.all; Btn { required property var modelData; height: th.px(32); icon: modelData.icon; text: modelData.name; onClicked: Config.set("widgets.items", [...pg.items, { t: modelData.t, s: 0, x: 0.5, y: 0.4, z: 1 }]) } } } }
    }
}

import QtQuick
import qs.config
import qs.services
import qs.widgets
Column {
    id: pg
    width: parent?.width ?? 0
    readonly property var done: Object.keys(Skins.styles).sort()
    Group {
        title: "Click and change"
        Opt { title: "Customise mode"; desc: "Click anything on the screen to give it its own colours, shape, glow, pattern and font. Drag tiles, blocks and bar items around. Super+Shift+E, the brush in the control centre, or right-click the desktop"; words: "edit everything style theme layout design brush"; Btn { text: "Start"; icon: "brush"; primary: true; onClicked: { Panels.settingsOpen = false; Custom.start("controls"); } } }
    }
    Group {
        title: "Pick what to style"
        Opt {
            title: "Surfaces"; desc: "A dot marks the ones you have changed"; words: Custom.surfaces.map(s => s.name).join(" ")
            below: Flow {
                width: parent.width; spacing: th.px(6); bottomPadding: th.px(8)
                Repeater { model: Custom.surfaces; Btn { required property var modelData; height: th.px(32); icon: modelData.icon; text: modelData.name + (Skins.has(modelData.id) ? "  •" : ""); onClicked: { Panels.settingsOpen = false; Custom.start(modelData.id); } } }
            }
        }
    }
    Group {
        title: "What you have changed"
        Repeater {
            model: pg.done
            Opt { id: d; required property string modelData; title: Custom.title(modelData); desc: modelData.includes("/") ? "Part of " + Custom.title(modelData.split("/")[0]).toLowerCase() : ""; words: "customised style"
                Row { spacing: th.px(6); IconBtn { icon: "brush"; label: "Change"; onClicked: { Panels.settingsOpen = false; Custom.start(d.modelData); } } IconBtn { icon: "delete"; label: "Back to normal"; onClicked: { const m = Object.assign({}, Skins.styles); delete m[d.modelData]; Config.set("skins.styles", m); } } } }
        }
        Opt { title: pg.done.length ? "Everything back to normal" : "Nothing has a style of its own yet"; desc: pg.done.length ? "Removes every style above. Layouts stay" : ""; words: "reset customised"; Btn { visible: pg.done.length > 0; text: "Reset"; danger: true; onClicked: Config.set("skins.styles", {}) } }
        Opt { title: "Layouts back to normal"; desc: "Order and size of tiles, blocks, cards and buttons"; words: "reset order parts"; Btn { text: "Reset"; onClicked: Config.resetSection("parts") } }
    }
}

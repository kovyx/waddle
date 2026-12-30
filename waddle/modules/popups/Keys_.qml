import QtQuick
import Quickshell.Io
import qs.config
import qs.services
import qs.widgets
// Shortcut list, read live from Hyprland, so it also shows your own binds
Panel {
    id: win
    name: "keys"
    floating: true
    boxWidth: th.px(820); boxHeight: th.px(600)
    property var binds: []
    readonly property var shownBinds: { const q = find.text.trim().toLowerCase(); return binds.filter(b => !q || (b.name + " " + b.keys.join(" ")).toLowerCase().includes(q)); }
    function nice(k: string): string {
        const m = { return: "Enter", mouse_down: "Wheel down", mouse_up: "Wheel up", "mouse:272": "Left drag", "mouse:273": "Right drag", print: "Print", escape: "Esc", left: "←", right: "→", up: "↑", down: "↓", comma: ",", period: ".", slash: "/", semicolon: ";", space: "Space", tab: "Tab" };
        return m[k.toLowerCase()] ?? k.replace(/^XF86/, "").replace(/([a-z])([A-Z])/g, "$1 $2").replace(/^./, c => c.toUpperCase());
    }
    Process {
        running: Hypr.present
        command: ["hyprctl", "binds", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                let l; try { l = JSON.parse(text); } catch (e) { return; }
                const mods = [[64, "Super"], [4, "Ctrl"], [8, "Alt"], [1, "Shift"]];
                win.binds = l.filter(b => b.description || (b.dispatcher && b.dispatcher !== "__lua")).map(b => ({ name: b.description || (b.dispatcher + " " + b.arg), keys: [...mods.filter(m => b.modmask & m[0]).map(m => m[1]), win.nice(b.key || "code " + b.keycode)] }));
            }
        }
    }
    onOpened: find.input.forceActiveFocus()
    Txt { x: th.px(24); y: th.px(16); text: "Shortcuts"; display: true; size: 34 }
    Field { id: find; anchors { right: parent.right; rightMargin: th.px(18) } y: th.px(18); width: th.px(260); icon: "search"; placeholder: "Find one" }
    GridView {
        id: gv
        x: th.px(18); y: th.px(70); width: parent.width - th.px(36); height: parent.height - y - th.px(14)
        clip: true; boundsBehavior: Flickable.StopAtBounds
        cellWidth: width / 2; cellHeight: th.px(42)
        model: win.shownBinds
        delegate: Item {
            id: row
            required property var modelData
            width: gv.cellWidth; height: gv.cellHeight
            Row {
                id: caps
                anchors.verticalCenter: parent.verticalCenter; spacing: th.px(4); x: th.px(6)
                Repeater { model: row.modelData.keys; Rectangle { required property string modelData; width: Math.max(height, kt.implicitWidth + th.px(14)); height: th.px(26); radius: th.corner("keycap", th.px(7), height); color: th.cardHover; border.width: 1; border.color: th.outline; Txt { id: kt; anchors.centerIn: parent; text: parent.modelData; size: 11.5; mono: true } } }
            }
            Txt { anchors { left: caps.right; leftMargin: th.px(10); right: parent.right; rightMargin: th.px(10) } height: parent.height; text: row.modelData.name; size: 13 }
        }
        WheelScroll { flick: gv }
        ScrollMark { flick: gv }
    }
    Empty { visible: !win.shownBinds.length; anchors.centerIn: parent; title: win.binds.length ? "No match" : "No shortcuts found"; body: "" }
}

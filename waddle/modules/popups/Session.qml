import QtQuick
import Quickshell
import "../../config/colors.js" as C
import qs.config
import qs.services
import qs.widgets
Overlay {
    id: win
    name: "session"
    readonly property var acts: Config.list(Config.o.parts.session).map(i => every.find(a => a.id === i)).filter(a => a)
    readonly property var every: [
        { id: "lock", t: "Lock", icon: "lock", key: "L" },
        { id: "suspend", t: "Sleep", icon: "bedtime", key: "S" },
        { id: "logout", t: "Log out", icon: "logout", key: "O", ask: true },
        { id: "reboot", t: "Restart", icon: "restart_alt", key: "R", ask: true },
        { id: "shutdown", t: "Shut down", icon: "power_settings_new", key: "P", ask: true }
    ]
    property int cur: 0
    property string sure: ""
    function go(i: int): void {
        const a = acts[i]; cur = i;
        if (a.ask && Config.o.system.confirmPower && sure !== a.id) { sure = a.id; back.restart(); return; }
        Power.act(a.id);
    }
    Timer { id: back; interval: 4000; onTriggered: win.sure = "" }
    Item {
        anchors.fill: parent
        opacity: win.t; scale: Motion.moves ? 0.92 + 0.08 * win.t : 1
        focus: true
        Keys.onPressed: e => {
            const n = win.acts.length, i = win.acts.findIndex(a => a.key === e.text.toUpperCase());
            if (i >= 0) win.go(i);
            else if (e.key === Qt.Key_Left || e.key === Qt.Key_Backtab) { win.cur = (win.cur + n - 1) % n; win.sure = ""; }
            else if (e.key === Qt.Key_Right || e.key === Qt.Key_Tab) { win.cur = (win.cur + 1) % n; win.sure = ""; }
            else if (e.key === Qt.Key_Return || e.key === Qt.Key_Enter || e.key === Qt.Key_Space) win.go(win.cur);
            else return;
            e.accepted = true;
        }
        Column {
            anchors.centerIn: parent; spacing: th.px(28)
            Column {
                anchors.horizontalCenter: parent.horizontalCenter; spacing: th.px(6)
                Tux { visible: Theme.a.penguin; anchors.horizontalCenter: parent.horizontalCenter; size: 110; mood: win.sure ? "shy" : "awake" }
                Txt { anchors.horizontalCenter: parent.horizontalCenter; text: win.sure ? "Sure?" : "Leaving already?"; display: true; size: 44 }
                Txt { anchors.horizontalCenter: parent.horizontalCenter; text: "Up " + Stats.uptimeText; color: th.sub; visible: Stats.uptime > 0 }
            }
            Row {
                spacing: th.px(14)
                Repeater {
                    model: ScriptModel { values: win.acts; objectProp: "id" }
                    Pop {
                        id: cell
                        required property var modelData
                        required property int index
                        readonly property string skinId: "session/" + modelData.id
                        readonly property QtObject th: Skins.of(skinId)
                        readonly property var sort: ({ path: "parts.session", id: modelData.id, group: "session", across: true })
                        order: index; rise: 40; width: th.px(128); height: th.px(146)
                        Tap {
                            id: tile
                            kind: "tile"
                            readonly property bool cur: win.cur === cell.index
                            readonly property bool ask: win.sure === cell.modelData.id
                            width: cell.width; height: cell.height; radius: th.corner("sessionTile", th.radius, width)
                            fillColor: th.glass; active: cur; activeColor: ask ? th.bad : th.accent
                            border.width: 1; border.color: th.outline
                            onHoveredChanged: if (hovered && win.cur !== cell.index) { win.cur = cell.index; win.sure = ""; }
                            onClicked: win.go(cell.index)
                            ink: ask ? th.badInk : look.on && cur ? C.ink(Qt.color(look.on)) : look.off && !cur ? C.ink(Qt.color(look.off)) : cur ? th.accentInk : th.text
                            onColor: ask ? th.bad : look.on ?? activeColor
                            Icon { icon: cell.modelData.icon; size: 46; fill: tile.cur; color: tile.ink; anchors.horizontalCenter: parent.horizontalCenter; y: th.px(28); scale: tile.cur && Motion.moves ? 1.12 : 1; Behavior on scale { enabled: Motion.moves; Anim {} } }
                            Txt { text: tile.ask ? "Click again" : cell.modelData.t; size: 14; font.weight: Font.DemiBold; color: tile.ink; anchors.horizontalCenter: parent.horizontalCenter; y: th.px(90) }
                            Txt { text: cell.modelData.key; mono: true; size: 11; color: tile.ink; opacity: 0.6; anchors.horizontalCenter: parent.horizontalCenter; y: th.px(114) }
                        }
                    }
                }
            }
        }
    }
}

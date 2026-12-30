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
// Six small games
Panel {
    id: win
    name: "arcade"
    floating: true
    boxWidth: th.px(660); boxHeight: Math.min(th.px(590), room)
    readonly property var games: [{ id: "flap", file: "GFlap", name: "Flappy Tux", icon: "air", how: "Space or click to flap" }, { id: "snake", file: "GSnake", name: "Snake", icon: "gesture", how: "Arrows or WASD" }, { id: "tile", file: "G2048", name: "2048", icon: "grid_view", how: "Arrows slide every tile" }, { id: "bricks", file: "GBricks", name: "Ice breaker", icon: "ac_unit", how: "Mouse or arrows" }, { id: "mines", file: "GMines", name: "Minefield", icon: "bomb", how: "Right click plants a flag" }, { id: "type", file: "GType", name: "Fast fingers", icon: "keyboard", how: "Type what you see" }]
    property string game: ""
    readonly property var cur: games.find(g => g.id === game) ?? null
    onOpened: if (games.some(g => g.id === Panels.arg)) game = Panels.arg
    Item { x: th.px(20); y: th.px(12); width: parent.width - x * 2; height: th.px(48)
        IconBtn { id: bk; visible: !!win.cur; icon: "arrow_back"; label: "All games"; anchors.verticalCenter: parent.verticalCenter; onClicked: win.game = "" }
        Txt { x: win.cur ? th.px(50) : 0; height: parent.height; text: win.cur?.name ?? "Arcade"; display: true; size: 34 }
        Txt { anchors { right: parent.right } height: parent.height; text: win.cur ? win.cur.how + "   ·   Best " + (Trophies.scores[win.game] ?? 0) : "No quarters needed"; size: 12.5; color: th.sub } }
    Grid {
        visible: !win.cur; x: th.px(20); y: th.px(68); columns: 2; spacing: th.px(12)
        Repeater { model: win.cur ? [] : win.games; Pop { id: gp; required property var modelData; required property int index; order: index; width: (win.boxWidth - th.px(52)) / 2; height: (win.boxHeight - th.px(68) - th.px(44)) / 3; Tap { id: gt; width: gp.width; height: gp.height; radius: th.corner("card", th.radiusM, 0); onClicked: win.game = gp.modelData.id; Rectangle { width: th.px(74); height: width; x: th.px(18); radius: th.corner("glyph", th.radiusM, width); color: gt.hovered ? th.accent : th.accentDim; anchors.verticalCenter: parent.verticalCenter; Behavior on color { CFade {} } rotation: gt.hovered && Motion.moves ? -6 : 0; Behavior on rotation { Anim {} } Icon { anchors.centerIn: parent; icon: gp.modelData.icon; size: 42; fill: true; color: gt.hovered ? th.accentInk : th.text } } Column { x: th.px(110); anchors.verticalCenter: parent.verticalCenter; spacing: th.px(3); Txt { text: gp.modelData.name; display: true; size: 27; height: th.px(28) } Txt { text: gp.modelData.how; size: 12; color: th.sub } Txt { text: "Best " + (Trophies.scores[gp.modelData.id] ?? 0); size: 12; font.weight: Font.Bold; color: th.accent } } } } }
    }
    Loader { id: ld; active: !!win.cur; x: th.px(20); y: th.px(68); width: parent.width - x * 2; height: parent.height - y - th.px(18); source: win.cur ? win.cur.file + ".qml" : ""; focus: true; onLoaded: { item.id = win.game; item.forceActiveFocus(); Trophies.add("gamer", 1); } }
}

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
Game {
    id: g
    counts: false
    readonly property var words: "arch linux kernel penguin terminal package mirror update window tiling border shadow config script module driver socket thread buffer cursor screen editor syntax folder branch commit merge deploy rolling release daemon system service socket memory process signal kill sleep wake light dark theme colour wallpaper rain snow night coffee music guitar skate loud quiet orange purple river mountain harbour ticket window garden pocket silver planet rocket letter number button switch corner circle square simple little always never maybe around between through without after before under over again hello world waddle fish ice north south wind cloud storm".split(" ")
    property var text: []
    property string typed: ""
    property int done: 0
    property int good: 0
    property int bad: 0
    property real secs: 30
    readonly property string target: text.slice(done, done + 34).join(" ")
    onBegin: { const l = []; for (let i = 0; i < 260; i++) l.push(words[Math.floor(Math.random() * words.length)]); text = l; typed = ""; done = 0; good = 0; bad = 0; secs = 30; tick.t = 0; }
    Keys.onPressed: e => {
        if (e.key === Qt.Key_Escape) return; e.accepted = true; if (state_ !== "play") { if (e.key === Qt.Key_Space || e.key === Qt.Key_Return) kick(); return; }
        if (e.key === Qt.Key_Backspace) { typed = typed.slice(0, -1); return; }
        if (e.key === Qt.Key_Space) { if (!typed) return; if (typed === text[done]) good += typed.length + 1; else bad++; typed = ""; done++; if (!tick.t) tick.t = Date.now(); score = Math.round(good / 5 / Math.max(1, 30 - secs) * 60); return; }
        if (e.text) { if (!tick.t) tick.t = Date.now(); typed += e.text; }
    }
    Timer { id: tick; property double t: 0; interval: 100; repeat: true; running: g.playing; onTriggered: if (t) { g.secs = Math.max(0, 30 - (Date.now() - t) / 1000); if (g.secs <= 0) { g.score = Math.round(g.good / 5 * 2); g.over(g.score > 80 ? "Are you okay?" : g.score > 50 ? "Fast!" : "Nice"); } } }
    Column {
        anchors.centerIn: parent; width: parent.width * 0.86; spacing: th.px(24)
        Row { spacing: th.px(30); Txt { text: Math.ceil(g.secs) + " s"; display: true; size: 44; color: th.accent } Txt { text: g.score + " words a minute"; size: 15; height: th.px(56); color: th.sub } Txt { visible: g.bad > 0; text: g.bad + (g.bad === 1 ? " slip" : " slips"); size: 15; height: th.px(56); color: th.bad } }
        Flow { width: parent.width; spacing: th.px(10); Repeater { model: g.text.slice(g.done, g.done + 28); Txt { required property string modelData; required property int index; readonly property bool now: index === 0; readonly property bool ok: modelData.startsWith(g.typed); textFormat: now ? Text.StyledText : Text.PlainText; text: now ? `<font color="${ok ? th.good : th.bad}">${g.typed.replace(/[<&]/g, "")}</font>${ok ? modelData.slice(g.typed.length) : ""}` : modelData; mono: true; size: 22; font.weight: now ? Font.Bold : Font.Normal; color: now ? th.text : th.faint } } }
    }
}

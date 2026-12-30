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
// What every game shares: score, start and game-over cards
FocusScope {
    id: g
    property string id: ""
    property int score: 0
    property string state_: "ready"     // ready | play | over
    property string verdict: "Game over"
    property bool record: false
    property bool counts: true          // show the score while playing
    default property alias inner: field.data
    property alias field: field
    signal begin()
    function start(): void { score = 0; record = false; state_ = "play"; begin(); }
    function over(v: var): void { if (state_ !== "play") return; verdict = v ?? "Game over"; state_ = "over"; record = Trophies.score(id, score); Trophies.add(id, score); wait.restart(); }
    readonly property bool playing: state_ === "play"
    Timer { id: wait; interval: 450 }
    function kick(): bool { if (state_ === "play") return false; if (!wait.running) start(); return true; }
    Rectangle { id: field; anchors.fill: parent; radius: th.corner("card", th.radiusM, 0); color: Qt.alpha(th.bg, 0.55); clip: true }
    Txt { visible: g.playing && g.counts; anchors { right: parent.right; rightMargin: th.px(16) } y: th.px(6); text: g.score; display: true; size: 40; color: th.accent; opacity: 0.85 }
    Rectangle {
        anchors.fill: parent; radius: field.radius; color: Qt.alpha(th.bg, 0.62); opacity: g.playing ? 0 : 1; visible: opacity > 0; Behavior on opacity { Fade {} }
        MouseArea { anchors.fill: parent; onClicked: g.kick() }
        Column { anchors.centerIn: parent; spacing: th.px(10); Tux { anchors.horizontalCenter: parent.horizontalCenter; size: 96; mood: g.state_ === "over" ? g.record ? "happy" : "dizzy" : "awake" } Txt { anchors.horizontalCenter: parent.horizontalCenter; text: g.state_ === "over" ? g.verdict : "Ready?"; display: true; size: 44 } Txt { anchors.horizontalCenter: parent.horizontalCenter; visible: g.state_ === "over"; text: g.score + (g.record ? "  ·  new best!" : ""); size: 16; font.weight: Font.Bold; color: th.accent } Btn { anchors.horizontalCenter: parent.horizontalCenter; text: g.state_ === "over" ? "Again" : "Play"; icon: "play_arrow"; primary: true; onClicked: g.start() } }
    }
}

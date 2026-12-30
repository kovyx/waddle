import QtQuick
import Quickshell.Io
import Quickshell.Services.Mpris
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
Panel {
    id: win
    name: "media"
    align: "center"; grabKeys: false
    boxWidth: th.px(430); boxHeight: win.p ? all.implicitHeight + th.px(36) : th.px(226); maxHeight: th.px(620)
    readonly property var p: Media.player
    Timer { interval: 1000; repeat: true; running: win.shown && Media.playing; onTriggered: win.p.positionChanged() }

    // cava only runs while this panel is open and something plays
    property var bars: []
    Process {
        running: Config.o.audio.visualizer && Motion.on && win.shown && Media.playing
        command: ["sh", "-c", 'command -v cava >/dev/null || exit 0; printf "[general]\\nbars=32\\nframerate=30\\nsleep_timer=2\\n[output]\\nmethod=raw\\nraw_target=/dev/stdout\\ndata_format=ascii\\nascii_max_range=100\\nchannels=mono\\n" | cava -p /dev/stdin']
        stdout: SplitParser { onRead: l => win.bars = l.split(";").slice(0, 32).map(Number) }
        onExited: win.bars = []
    }
    ClippingRectangle {
        anchors.fill: parent; radius: Math.min(win.corner, height / 2); color: "transparent"
        Image { anchors.fill: parent; source: Media.art; sourceSize: Qt.size(64, 64); fillMode: Image.PreserveAspectCrop; opacity: 0.28; asynchronous: true; smooth: true }
        Row {
            id: viz
            visible: win.bars.length > 0
            anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: th.px(90)
            Repeater { model: 32; Rectangle { required property int index; width: viz.width / 32 - 2; height: Math.max(0, viz.height * (win.bars[index] || 0) / 100); anchors.bottom: parent.bottom; radius: th.corner("marks", 2, width); color: th.accent; opacity: 0.28; transform: Translate { x: 1 } } }
        }
    }
    Component { id: song; Block { part: "media/song"; order: 0
        Item {
            width: th.px(116); height: width
            ClippingRectangle {
                width: th.px(116); height: width; radius: th.corner("albumArt", th.radiusM, width); color: th.accentDim
                Icon { anchors.centerIn: parent; icon: "album"; size: 54; color: th.sub }
                Image { id: art; anchors.fill: parent; source: Media.art; sourceSize: Qt.size(256, 256); fillMode: Image.PreserveAspectCrop; asynchronous: true; opacity: status === Image.Ready ? 1 : 0; Behavior on opacity { Fade { duration: Motion.normal } } }
                scale: Media.playing || !Motion.moves ? 1 : 0.92; Behavior on scale { enabled: Motion.moves; Anim { duration: Motion.slow } }
            }
        }
        Column {
            x: th.px(134); y: th.px(2); width: parent.width - x; spacing: th.px(3)
            Txt { width: parent.width; text: Media.title; size: 17; font.weight: Font.Bold; wrapMode: Text.Wrap; maximumLineCount: 2 }
            Txt { width: parent.width; text: Media.artist; color: th.sub; size: 13 }
            Item { width: 1; height: th.px(8) }
            Row {
                spacing: th.px(6)
                IconBtn { size: 34; iconSize: 18; flat: true; icon: "shuffle"; visible: win.p?.shuffleSupported ?? false; iconColor: win.p?.shuffle ? th.accent : th.sub; onClicked: win.p.shuffle = !win.p.shuffle }
                IconBtn { size: 40; icon: "skip_previous"; fill: true; enabledTap: win.p?.canGoPrevious ?? false; onClicked: Media.prev() }
                Tap { width: th.px(52); height: th.px(40); radius: th.corner("playButton", th.radiusM, height); active: true; onClicked: Media.toggle(); Icon { anchors.centerIn: parent; icon: Media.playing ? "pause" : "play_arrow"; fill: true; size: 26; color: th.accentInk } }
                IconBtn { size: 40; icon: "skip_next"; fill: true; enabledTap: win.p?.canGoNext ?? false; onClicked: Media.next() }
                IconBtn { size: 34; iconSize: 18; flat: true; icon: "lyrics"; label: "Lyrics"; onClicked: Panels.open("lyrics") }
                IconBtn { size: 34; iconSize: 18; flat: true; visible: win.p?.loopSupported ?? false; icon: win.p?.loopState === MprisLoopState.Track ? "repeat_one" : "repeat"; iconColor: win.p?.loopState !== MprisLoopState.None ? th.accent : th.sub; onClicked: win.p.loopState = win.p.loopState === MprisLoopState.None ? MprisLoopState.Playlist : win.p.loopState === MprisLoopState.Playlist ? MprisLoopState.Track : MprisLoopState.None }
            }
        }
    } }
    Component { id: seek; Block { part: "media/seek"; order: 1; here: !!win.p?.lengthSupported && win.p.length > 0
        Item {
            width: parent.width; height: th.px(46)
            property real drag: 0
            Slide { id: sk; width: parent.width; to: Math.max(1, win.p?.length ?? 1); value: win.p?.position ?? 0; onReleased: v => { if (win.p.canSeek) win.p.position = v; } }
            Txt { y: th.px(25); text: Media.time(sk.shownValue); mono: true; size: 11; color: th.sub }
            Txt { y: th.px(25); anchors.right: parent.right; text: Media.time(win.p?.length); mono: true; size: 11; color: th.sub }
        }
    } }
    Component { id: players; Block { part: "media/players"; order: 2; here: Media.players.length > 1
        Row {
            spacing: th.px(6)
            Repeater { model: Media.players; Btn { required property var modelData; height: th.px(30); primary: modelData === win.p; text: modelData.identity; onClicked: Media.preferred = modelData.dbusName } }
        }
    } }
    Blocks { id: all; visible: !!win.p; x: th.px(18); y: th.px(18); width: parent.width - x * 2; spacing: th.px(14); path: "parts.media"; base: "media"; kit: ({ song, seek, players }) }
    Empty { visible: !win.p; width: parent.width - th.px(40); anchors.centerIn: parent; title: "Nothing playing"; body: "Start some music and it shows up here." }
}

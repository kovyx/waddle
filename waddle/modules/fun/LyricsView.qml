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
// The whole screen is the song
Overlay {
    id: win
    name: "lyrics"
    dim: 0.2; clickCloses: false
    Component.onCompleted: { Lyrics.watchers++; Lyrics.tick(); }
    Component.onDestruction: Lyrics.watchers--
    Timer { interval: 500; repeat: true; running: win.shown && Media.playing; onTriggered: Media.player?.positionChanged() }
    readonly property var o: Config.o.lyrics
    Item {
        anchors.fill: parent; opacity: Math.min(1, win.t); clip: true
        Rectangle { anchors.fill: parent; color: "#0a0910" }
        // the cover, tiny and blown up, drifts around as the backdrop
        Image { id: bg; anchors.centerIn: parent; width: Math.max(parent.width, parent.height) * 1.5; height: width; source: Media.art; sourceSize: Qt.size(20, 20); smooth: true; fillMode: Image.PreserveAspectCrop; opacity: 0.62; retainWhileLoading: true; RotationAnimation on rotation { from: 0; to: 360; duration: 90000; loops: Animation.Infinite; running: win.shown && Motion.moves } scale: 1 + Viz.bass * 0.07; Behavior on scale { NumberAnimation { duration: 90 } } }
        Rectangle { anchors.fill: parent; gradient: Gradient { GradientStop { position: 0; color: "#66000000" } GradientStop { position: 0.5; color: "#33000000" } GradientStop { position: 1; color: "#aa000000" } } }
        Bands { anchors { left: parent.left; right: parent.right; bottom: parent.bottom } height: parent.height * 0.26; opacity: 0.22; count: 48; tone: "#ffffff"; tone2: th.pal.accent; live: win.shown }
    }
    Column {
        id: left
        x: win.width * 0.06; width: win.width * 0.27; anchors.verticalCenter: parent.verticalCenter; spacing: th.px(8)
        opacity: win.t; transform: Translate { x: (win.t - 1) * th.px(60) }
        ClippingRectangle { width: parent.width; height: width; radius: th.corner("albumArt", th.radius, width); color: "#22ffffff"; Icon { anchors.centerIn: parent; icon: "album"; size: 110; color: "#88ffffff" } Image { anchors.fill: parent; source: Media.art; sourceSize: Qt.size(720, 720); fillMode: Image.PreserveAspectCrop; asynchronous: true; retainWhileLoading: true } scale: Media.playing ? 1 : 0.93; Behavior on scale { Anim { duration: Motion.slow } } }
        Item { width: 1; height: th.px(6) }
        Txt { width: parent.width; text: Media.title; size: 24; font.weight: Font.Bold; color: "#ffffff"; wrapMode: Text.Wrap; maximumLineCount: 2 }
        Txt { width: parent.width; text: Media.artist; size: 15; color: "#c8ffffff" }
        Rectangle { width: parent.width; height: th.px(5); radius: 3; color: "#33ffffff"; Rectangle { width: parent.width * Media.progress; height: parent.height; radius: 3; color: "#ffffff" } TapHandler { onTapped: p => { if (Media.player?.canSeek && Media.player.length > 0) { Media.player.position = p.position.x / parent.width * Media.player.length; Lyrics.tick(); } } } }
        Row { spacing: th.px(8); anchors.horizontalCenter: parent.horizontalCenter; IconBtn { size: 46; iconSize: 28; flat: true; fill: true; iconColor: "#ffffff"; icon: "skip_previous"; onClicked: Media.prev() } IconBtn { size: 56; iconSize: 32; fillColor: "#ffffff"; fill: true; iconColor: "#111111"; icon: Media.playing ? "pause" : "play_arrow"; onClicked: Media.toggle() } IconBtn { size: 46; iconSize: 28; flat: true; fill: true; iconColor: "#ffffff"; icon: "skip_next"; onClicked: Media.next() } }
    }
    ListView {
        id: list
        x: win.width * 0.4; width: win.width * 0.57; y: th.px(70); height: win.height - y; visible: Lyrics.synced      // starts under the buttons
        model: Lyrics.lines.length; spacing: th.px(o_.gap); interactive: true; clip: true; boundsBehavior: Flickable.StopAtBounds
        QtObject { id: o_; property real gap: 20 }
        preferredHighlightBegin: height * 0.38; preferredHighlightEnd: height * 0.38 + 60; highlightRangeMode: held.running ? ListView.NoHighlightRange : ListView.StrictlyEnforceRange
        highlightMoveDuration: Math.max(1, Motion.slow * 1.3); highlightMoveVelocity: -1; currentIndex: Math.max(0, Lyrics.index)
        onCurrentIndexChanged: if (!held.running && currentIndex !== Math.max(0, Lyrics.index)) currentIndex = Qt.binding(() => Math.max(0, Lyrics.index))
        header: Item { height: list.height * 0.38 } footer: Item { height: list.height * 0.5 }
        onMovementStarted: held.restart()
        Timer { id: held; interval: 3500 }
        WheelHandler { onWheel: e => { held.restart(); list.contentY = Math.max(list.originY, list.contentY - e.angleDelta.y * 0.8); } }
        delegate: Item {
            id: ln
            required property int index
            readonly property int off: index - Lyrics.index
            readonly property bool here: off === 0
            width: list.width / 1.07; height: tx.implicitHeight      // the current line grows by that much
            opacity: Math.max(0, Math.min(1, (y + height - list.contentY) / Math.max(1, Math.min(height, th.px(60)))))      // fades out at the top
            Text {
                id: tx
                width: parent.width; wrapMode: Text.Wrap; textFormat: Text.PlainText; text: Lyrics.lines[ln.index]?.s || "♪"
                font.family: th.fontUi; font.weight: Font.ExtraBold; font.pixelSize: th.px(win.o.size * 1.25); color: "#ffffff"; renderType: Text.CurveRendering
                transformOrigin: Item.Left; scale: ln.here ? 1.07 : 0.94; opacity: ln.here ? 1 : lh.hovered ? 0.85 : ln.off < 0 ? 0.26 : Math.max(0.2, 0.56 - ln.off * 0.07)
                Behavior on scale { enabled: Motion.moves; Anim { duration: Motion.slow } } Behavior on opacity { Fade { duration: Motion.normal } }
            }
            HoverHandler { id: lh; cursorShape: Qt.PointingHandCursor }
            TapHandler { onTapped: { Lyrics.seek(ln.index); held.stop(); } }
        }
    }
    Scroll { visible: Lyrics.state === "plain"; x: win.width * 0.4; y: win.height * 0.1; width: win.width * 0.54; height: win.height * 0.8; Text { width: parent.width; text: Lyrics.plain; wrapMode: Text.Wrap; color: "#ffffff"; font.family: th.fontUi; font.weight: Font.Bold; font.pixelSize: th.px(win.o.size * 0.8); lineHeight: 1.35 } }
    Column {
        visible: !Lyrics.synced && Lyrics.state !== "plain"; x: win.width * 0.42; width: win.width * 0.46; anchors.verticalCenter: parent.verticalCenter; spacing: th.px(14); opacity: win.t
        Txt { width: parent.width; color: "#ffffff"; display: true; size: 54; wrapMode: Text.Wrap; lineHeight: 0.95; text: ({ off: "Sing along?", idle: "Nothing is playing", loading: "Finding the words", none: "No lyrics for this one", error: "The lyrics site did not answer" })[Lyrics.state] ?? "" }
        Txt { width: parent.width; visible: Lyrics.state === "off"; color: "#d0ffffff"; size: 15; wrapMode: Text.Wrap; lineHeight: 1.25; text: "Waddle can fetch lyrics that follow the song from lrclib.net, a free lyrics library. It sends them the title, artist and length of what you play. Nothing else." }
        Btn { visible: Lyrics.state === "off"; text: "Turn on lyrics"; icon: "lyrics"; primary: true; onClicked: Config.set("lyrics.online", true) }
        Btn { visible: Lyrics.state === "error"; text: "Try again"; icon: "refresh"; onClicked: Lyrics.load() }
    }
    Row {
        anchors { right: parent.right; top: parent.top; margins: th.px(18) } spacing: th.px(6); opacity: win.t
        component W: IconBtn { size: 40; fillColor: "#22ffffff"; iconColor: "#ffffff" }
        W { icon: "fast_rewind"; label: "Lyrics earlier"; visible: Lyrics.synced; onClicked: Config.set("lyrics.offset", win.o.offset + 0.25) }
        Txt { visible: Lyrics.synced; width: th.px(56); height: th.px(40); horizontalAlignment: Text.AlignHCenter; color: "#ffffff"; mono: true; size: 12; text: (win.o.offset > 0 ? "+" : "") + win.o.offset.toFixed(2) }
        W { icon: "fast_forward"; label: "Lyrics later"; visible: Lyrics.synced; onClicked: Config.set("lyrics.offset", win.o.offset - 0.25) }
        W { icon: "text_decrease"; label: "Smaller"; onClicked: Config.set("lyrics.size", Math.max(16, win.o.size - 2)) }
        W { icon: "text_increase"; label: "Bigger"; onClicked: Config.set("lyrics.size", Math.min(60, win.o.size + 2)) }
        W { icon: "close"; label: "Close"; onClicked: Panels.close() }
    }
    root.Keys.onPressed: e => { if (e.key === Qt.Key_Space) Media.toggle(); else if (e.key === Qt.Key_Right) Media.next(); else if (e.key === Qt.Key_Left) Media.prev(); else if (e.key === Qt.Key_Down) Lyrics.seek(Lyrics.index + 1); else if (e.key === Qt.Key_Up) Lyrics.seek(Math.max(0, Lyrics.index - 1)); }
}

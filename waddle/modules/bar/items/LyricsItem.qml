import QtQuick
import qs.config
import qs.services
import qs.widgets
import qs.modules.bar
BarItem {
    id: it
    shownInBar: Config.o.lyrics.online && Lyrics.synced && Lyrics.index >= 0
    tip: Lyrics.next || Media.title
    onClicked: Panels.toggle("lyrics", -1, bar.screen)
    Component.onCompleted: Lyrics.watchers++
    Component.onDestruction: Lyrics.watchers--
    Icon { icon: "lyrics"; size: 17; color: th.accent; height: parent.height }
    Item { height: parent.height; width: Math.min(tx.implicitWidth, th.px(320)); clip: true; Behavior on width { enabled: Motion.moves; Anim {} }
        Txt { id: tx; height: parent.height; width: th.px(320); text: Lyrics.line || "♪"; size: 12.5; font.weight: Font.DemiBold; onTextChanged: if (Motion.moves) up.restart(); transform: Translate { id: tr } ParallelAnimation { id: up; Anim { target: tr; property: "y"; from: it.height * 0.7; to: 0; duration: Motion.slow } Fade { target: tx; property: "opacity"; from: 0; to: 1; duration: Motion.normal } } } }
}

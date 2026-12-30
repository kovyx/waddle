import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Widgets
import qs.config
import qs.services
import qs.widgets
import qs.modules.desktop
DW {
    id: w
    glass: false
    Component.onCompleted: Lyrics.watchers++
    Component.onDestruction: Lyrics.watchers--
    readonly property int around: style === 1 ? 2 : 0
    Column {
        width: th.px(560); spacing: th.px(4)
        Repeater {
            model: w.style === 1 ? [-2, -1, 0, 1, 2] : [0, 1]
            DW.On {
                required property int modelData
                readonly property bool here: modelData === 0
                width: parent.width; wrapMode: Text.Wrap; maximumLineCount: 2; elide: Text.ElideRight
                size: here ? 30 : 17; font.weight: here ? Font.Bold : Font.Medium; opacity: here ? 1 : 0.55
                text: Lyrics.synced ? Lyrics.lines[Lyrics.index + modelData]?.s || (here ? "♪" : "") : !here ? "" : w.preview || Lyrics.state === "idle" ? "Lyrics show up here" : Lyrics.state === "off" ? "Turn on lyrics in Settings" : Lyrics.state === "loading" ? "…" : ""
                onTextChanged: if (here && Motion.moves) pop.restart()
                transform: Translate { id: tr }
                ParallelAnimation { id: pop; Anim { target: tr; property: "y"; from: th.px(14); to: 0; duration: Motion.slow } }
            }
        }
    }
    TapHandler { enabled: !w.preview; onTapped: Panels.open("lyrics") }
}

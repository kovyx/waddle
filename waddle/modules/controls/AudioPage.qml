import QtQuick
import Quickshell.Services.Pipewire
import qs.config
import qs.services
import qs.widgets
Item {
    id: pg
    implicitHeight: Math.min(th.px(620), sc.contentHeight)
    PwObjectTracker { objects: [...Audio.sinks, ...Audio.sources, ...Audio.streams] }
    component Head: Txt { size: 12; font.weight: Font.Bold; color: th.sub; height: th.px(24); leftPadding: th.px(4) }
    Scroll {
        id: sc
        anchors.fill: parent; spacing: th.px(4)
        Head { text: "Output" }
        Slide { width: parent.width; thick: true; icon: Audio.icon; dim: Audio.muted; to: Audio.top; value: Audio.volume; onMoved: v => Audio.setVolume(v); onIconClicked: Audio.toggleMute() }
        Repeater { model: Audio.sinks; Row2 { required property var modelData; height: th.px(42); icon: "speaker"; title: modelData.description || modelData.name; on: modelData === Audio.sink; onClicked: Audio.useSink(modelData) } }
        Head { visible: Audio.sources.length > 0; text: "Input" }
        Slide { visible: Audio.micReady; width: parent.width; thick: true; tone: th.accent2; icon: Audio.micMuted ? "mic_off" : "mic"; dim: Audio.micMuted; value: Audio.micVolume; onMoved: v => Audio.setMic(v); onIconClicked: Audio.toggleMic() }
        Repeater { model: Audio.sources; Row2 { required property var modelData; height: th.px(42); icon: "mic"; title: modelData.description || modelData.name; on: modelData === Audio.source; onClicked: Audio.useSource(modelData) } }
        Head { text: "Apps" }
        Txt { visible: !Audio.streams.length; text: "Nothing is making noise right now"; color: th.faint; size: 12.5; leftPadding: th.px(4) }
        Repeater {
            model: Audio.streams
            Item {
                id: st
                required property var modelData
                readonly property bool ok: modelData.ready && modelData.audio
                width: parent.width; height: th.px(54)
                AppIcon { id: ai; size: 28; x: th.px(6); anchors.verticalCenter: parent.verticalCenter; name: nm.text; icon: Apps.iconFor(st.modelData.properties["application.icon-name"] || st.modelData.properties["application.process.binary"] || nm.text) }
                Txt { id: nm; x: th.px(46); y: th.px(4); width: parent.width - x - th.px(50); text: Audio.nameOf(st.modelData) + (st.modelData.properties["media.name"] ? " · " + st.modelData.properties["media.name"] : ""); size: 12.5 }
                Slide { x: th.px(46); y: th.px(25); width: parent.width - x - th.px(48); value: st.ok ? st.modelData.audio.volume : 0; dim: st.ok && st.modelData.audio.muted; onMoved: v => { if (st.ok) st.modelData.audio.volume = v; } }
                IconBtn { size: 32; iconSize: 18; anchors { right: parent.right; verticalCenter: parent.verticalCenter } icon: st.ok && st.modelData.audio.muted ? "volume_off" : "volume_up"; label: "Mute"; onClicked: if (st.ok) st.modelData.audio.muted = !st.modelData.audio.muted }
            }
        }
    }
}

import QtQuick
import qs.config
import qs.services
import qs.widgets
import qs.modules.bar
BarItem {
    id: it
    shownInBar: Audio.recorders.length > 0 || Shot.recording
    tip: Shot.recording ? "Recording. Click to stop" : "Microphone in use by " + Audio.recorders.map(n => Audio.nameOf(n)).join(", ")
    onClicked: if (Shot.recording) Shot.stopRecording(); else Audio.toggleMic()
    Rectangle {
        anchors.verticalCenter: parent.verticalCenter
        width: r.implicitWidth + th.px(14); height: th.px(24); radius: th.corner("privacy", height / 2, height)
        color: Shot.recording ? th.bad : th.warn
        Row {
            id: r; anchors.centerIn: parent; spacing: th.px(4)
            Icon { visible: Shot.recording; icon: "stop_circle"; fill: true; size: 16; color: th.badInk }
            Icon { visible: Audio.recorders.length > 0; icon: Audio.micMuted ? "mic_off" : "mic"; fill: true; size: 16; color: th.badInk }
        }
    }
}

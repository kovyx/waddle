import QtQuick
import QtMultimedia
// Plays a video without sound, over and over
Item {
    id: m
    property string file: ""
    property bool running: true
    onRunningChanged: running ? pl.play() : pl.pause()
    MediaPlayer { id: pl; source: "file://" + m.file; loops: MediaPlayer.Infinite; videoOutput: out; autoPlay: true }
    VideoOutput { id: out; anchors.fill: parent; fillMode: VideoOutput.PreserveAspectCrop }
}

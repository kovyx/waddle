import QtQuick
import Quickshell
import qs.config
import qs.services
import qs.widgets
// One group of bar items. Grows and shrinks smoothly as items come and go.
Item {
    id: isl
    property var bar
    property var ids: []
    property string zone: "bar.left"
    readonly property var sortZone: ({ path: zone, group: "bar" })
    property real room: 400
    readonly property bool boxed: Config.o.bar.layout === "islands"
    readonly property real wantedWidth: row.implicitWidth + th.px(boxed ? 10 : 16)
    readonly property bool blank: row.implicitWidth < 2
    height: parent.height
    width: blank ? (Custom.on ? th.px(90) : 0) : Math.min(room, wantedWidth)
    Behavior on width { enabled: Motion.moves && isl.ready; Anim { duration: Motion.slow; easing.overshoot: 0.9 } }
    property bool ready: false
    Timer { interval: 600; running: true; onTriggered: isl.ready = true }
    opacity: blank && !Custom.on ? 0 : 1      // not `visible`: hidden rows measure as empty and would never come back
    clip: wantedWidth > width + 1

    Glass { anchors.fill: parent; visible: isl.boxed; radius: th.corner("bar", th.radius, height) }
    Row {
        id: row
        anchors.centerIn: parent
        height: parent.height
        spacing: th.px(2)
        Repeater {
            model: ScriptModel { values: isl.ids }
            Loader {
                id: ld
                required property string modelData
                readonly property string skinId: "bar/" + modelData
                readonly property var sort: ({ path: isl.zone, id: modelData, group: "bar", across: true })
                readonly property bool known: Items.has(modelData)
                source: known ? "items/" + Items.file(modelData) + ".qml" : ""
                readonly property bool on: status === Loader.Ready && item.shownInBar
                visible: on
                height: row.height
                width: on ? item.implicitWidth : 0
                onLoaded: { item.itemId = modelData; item.bar = Qt.binding(() => isl.bar); item.height = Qt.binding(() => row.height); }
            }
        }
    }
}

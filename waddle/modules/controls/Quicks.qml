import QtQuick
import Quickshell
import qs.config
import qs.services
import qs.widgets
// A row of icon buttons made of actions; wraps when there are many
Flow {
    id: qk
    required property string path
    property bool fit: false            // share the width evenly
    property real size: 36
    readonly property var ids: Config.list(Config.get(path)).filter(i => Actions.get(i))
    readonly property int across_: Math.max(1, Math.min(8, ids.length))
    readonly property var sortZone: ({ path, group: "acts" })
    spacing: th.px(6)
    move: Transition { enabled: Motion.moves; Anim { properties: "x,y"; duration: Motion.slow; easing.type: Easing.OutCubic } }
    Repeater {
        model: ScriptModel { values: qk.ids }
        IconBtn {
            id: ib
            required property string modelData
            readonly property var sort: ({ path: qk.path, id: modelData, group: "acts", across: true })
            readonly property var act: Actions.get(modelData)
            size: qk.size
            width: qk.fit ? Math.floor((qk.width - qk.spacing * (qk.across_ - 1)) / qk.across_ - 0.01) : implicitWidth
            icon: act?.icon ?? ""; label: act?.name ?? ""; active: !!Quick.lit[modelData]
            iconColor: modelData === "session" && !active ? th.bad : ink
            onClicked: Quick.run(modelData)
        }
    }
}

import QtQuick
import Quickshell
import qs.config
// Parts of a panel in the order you gave them. `kit` maps an id to its Component (a Block), `other` finds one for unknown ids.
Flow {
    id: bl
    required property string path           // the list in the settings, like "parts.controls"
    required property string base           // "controls"
    property var kit: ({})
    property var other: null
    property var shares: ({})               // usual width of a part, 1 is all of it
    property var steps: [1, 0.5, 1 / 3, 2 / 3]
    readonly property var ids: Config.list(Config.get(path)).filter(i => kit[i] || other?.(i))
    spacing: th.px(12)
    move: Transition { enabled: Motion.moves; Anim { properties: "x,y"; duration: Motion.slow; easing.type: Easing.OutCubic } }
    Repeater {
        model: ScriptModel { values: bl.ids }
        Loader {
            id: one
            required property string modelData
            required property int index
            readonly property string skinId: bl.base + "/" + modelData
            readonly property real share: Math.max(0.2, Math.min(1, Config.o.parts.sizes?.[skinId] ?? bl.shares[modelData] ?? 1))
            readonly property var sort: ({ path: bl.path, id: modelData, group: bl.base, key: skinId, size: share, steps: bl.steps })
            width: Math.floor((bl.width + bl.spacing) * share - bl.spacing - 0.01)
            visible: item?.here ?? true
            sourceComponent: bl.kit[modelData] ?? bl.other(modelData)
            onLoaded: if (item.guest) item.part = skinId
        }
    }
}

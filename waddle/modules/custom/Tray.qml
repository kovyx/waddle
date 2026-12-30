import QtQuick
import qs.config
import qs.services
import qs.widgets
// Things that are not on the surface yet; a click puts them there
Part {
    id: t
    property string path: ""
    property var every: []                  // [{ id, name, icon }]
    property string empty: "Everything is on it already"
    readonly property var have: Config.list(Config.get(path))
    readonly property var spare: every.filter(e => !have.includes(e.id))
    Flow {
        width: parent.width; spacing: th.px(5)
        Repeater { model: t.spare; Btn { required property var modelData; height: th.px(30); icon: modelData.icon ?? "add"; text: modelData.name; onClicked: Custom.add(t.path, modelData.id) } }
        Txt { visible: !t.spare.length; text: t.empty; size: 12; color: th.sub; height: th.px(24) }
    }
}

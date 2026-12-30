import QtQuick
import qs.config
import qs.services
import qs.widgets
// Pinned dock apps: move, remove, and add any installed app
Column {
    id: pn
    spacing: th.px(4); bottomPadding: th.px(8)
    readonly property var ids: Config.list(Config.o.dock.pinned)
    function put(l: var): void { Config.set("dock.pinned", l); }
    function move(i: int, d: int): void { const l = [...ids], j = i + d; if (j < 0 || j >= l.length) return; [l[i], l[j]] = [l[j], l[i]]; put(l); }
    Repeater {
        model: pn.ids
        Rectangle {
            id: pi
            required property string modelData
            required property int index
            readonly property var app: Apps.find(modelData)
            width: pn.width; height: th.px(42); radius: th.corner("row", th.radiusS, height); color: th.card
            AppIcon { x: th.px(10); anchors.verticalCenter: parent.verticalCenter; size: 26; icon: pi.app?.icon || pi.modelData; name: pi.app?.name || pi.modelData }
            Txt { x: th.px(46); width: parent.width - x - th.px(110); height: parent.height; text: pi.app?.name || pi.modelData }
            Row {
                anchors { right: parent.right; rightMargin: th.px(6); verticalCenter: parent.verticalCenter }
                IconBtn { size: 30; iconSize: 18; flat: true; icon: "arrow_upward"; label: "Up"; enabledTap: pi.index > 0; onClicked: pn.move(pi.index, -1) }
                IconBtn { size: 30; iconSize: 18; flat: true; icon: "arrow_downward"; label: "Down"; enabledTap: pi.index < pn.ids.length - 1; onClicked: pn.move(pi.index, 1) }
                IconBtn { size: 30; iconSize: 18; flat: true; icon: "close"; label: "Remove"; onClicked: pn.put(pn.ids.filter(x => x !== pi.modelData)) }
            }
        }
    }
    Field { id: q; width: parent.width; icon: "add"; placeholder: "Type an app's name to add it" }
    Flow {
        width: parent.width; spacing: th.px(6); visible: q.text.trim() !== ""
        Repeater { model: q.text.trim() ? Apps.search(q.text.trim()).filter(e => !pn.ids.includes(e.id)).slice(0, 8) : []; Btn { required property var modelData; height: th.px(32); icon: "add"; text: modelData.name; onClicked: { pn.put([...pn.ids, modelData.id]); q.text = ""; } } }
    }
}

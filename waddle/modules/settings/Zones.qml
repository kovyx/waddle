import QtQuick
import qs.config
import qs.widgets
import qs.modules.bar
Column {
    id: zn
    spacing: th.px(10); bottomPadding: th.px(8)
    readonly property var names: ["left", "center", "right"]
    function get(n: string): var { return Config.list(Config.o.bar[n]); }
    readonly property var used: [...get("left"), ...get("center"), ...get("right")]
    function move(zone: string, i: int, d: int): void { const l = get(zone), j = i + d; if (j < 0 || j >= l.length) return; [l[i], l[j]] = [l[j], l[i]]; Config.set("bar." + zone, l); }
    function drop(zone: string, i: int): void { const l = get(zone); l.splice(i, 1); Config.set("bar." + zone, l); }
    function send(zone: string, i: int, d: int): void { const to = names[names.indexOf(zone) + d]; if (!to) return; const id = get(zone)[i]; drop(zone, i); const l = get(to); d > 0 ? l.unshift(id) : l.push(id); Config.set("bar." + to, l); }
    Row {
        width: parent.width; spacing: th.px(8)
        Repeater {
            model: zn.names
            Rectangle {
                id: zone
                required property string modelData
                width: (zn.width - th.px(16)) / 3; height: Math.max(th.px(90), zc.implicitHeight + th.px(12)); radius: th.corner("card", th.radiusS, 0); color: th.card
                Column {
                    id: zc
                    x: th.px(6); y: th.px(6); width: parent.width - th.px(12); spacing: th.px(3)
                    Txt { text: ({ left: "Left", center: "Middle", right: "Right" })[zone.modelData]; size: 11.5; font.weight: Font.Bold; color: th.sub; leftPadding: th.px(4); height: th.px(20) }
                    Repeater {
                        model: zn.get(zone.modelData)
                        Rectangle {
                            id: ch
                            required property string modelData
                            required property int index
                            readonly property var info: Items.get(modelData)
                            width: zc.width; height: th.px(hh.hovered ? 62 : 32); radius: th.corner("row", th.radiusS, height); color: hh.hovered ? th.cardHover : th.card; clip: true
                            Behavior on height { enabled: Motion.moves; Anim { easing.type: Easing.OutCubic } }
                            HoverHandler { id: hh }
                            Icon { icon: ch.info?.icon ?? "help"; size: 17; x: th.px(8); y: th.px(7) }
                            Txt { x: th.px(32); width: parent.width - x - 4; height: th.px(32); text: ch.info?.name ?? ch.modelData; size: 12 }
                            Row {
                                y: th.px(32); x: th.px(4); spacing: th.px(2)
                                component B: IconBtn { size: 26; iconSize: 16; flat: true }
                                B { icon: "arrow_back"; label: "To the zone on the left"; enabledTap: zone.modelData !== "left"; onClicked: zn.send(zone.modelData, ch.index, -1) }
                                B { icon: "arrow_upward"; label: "Up"; enabledTap: ch.index > 0; onClicked: zn.move(zone.modelData, ch.index, -1) }
                                B { icon: "arrow_downward"; label: "Down"; enabledTap: ch.index < zn.get(zone.modelData).length - 1; onClicked: zn.move(zone.modelData, ch.index, 1) }
                                B { icon: "arrow_forward"; label: "To the zone on the right"; enabledTap: zone.modelData !== "right"; onClicked: zn.send(zone.modelData, ch.index, 1) }
                                B { icon: "close"; label: "Remove"; onClicked: zn.drop(zone.modelData, ch.index) }
                            }
                        }
                    }
                }
            }
        }
    }
    Txt { text: "Not on the bar (click to add)"; size: 11.5; color: th.sub; leftPadding: th.px(4) }
    Flow {
        width: parent.width; spacing: th.px(6)
        Repeater { model: Items.all.filter(i => !zn.used.includes(i.id)); Btn { required property var modelData; height: th.px(30); icon: modelData.icon; text: modelData.name; onClicked: Config.set("bar.right", [...zn.get("right"), modelData.id]) } }
    }
    Btn { text: "Put everything back"; icon: "undo"; onClicked: { for (const n of zn.names) Config.reset("bar." + n); } }
}

import QtQuick
import qs.config
import qs.services
import qs.widgets
// One quick tile. Its look follows the "tiles" part, or its own style.
Item {
    id: tp
    required property string modelData
    required property int index
    property real share: 1
    readonly property string skinId: "controls/tiles/" + modelData
    readonly property QtObject th: Skins.of(skinId)
    readonly property var tile: Quick.get(modelData) ?? ({})
    readonly property string way: Config.o.parts.tileStyle
    readonly property int columns: Math.max(1, Config.o.parts.tileColumns)
    readonly property int span: Math.max(1, Math.min(columns, Config.o.parts.sizes?.[skinId] ?? 1))
    readonly property var sort: ({ path: "parts.tiles", id: modelData, group: "tiles", key: skinId, size: span, steps: Array.from({ length: columns }, (_, i) => i + 1), across: columns > 1 })
    property int order: 0
    signal more(string page)
    height: th.px(Config.o.parts.tileHeight * (way === "tall" ? 1.45 : 1))
    Pop {
        order: tp.order; width: tp.width; height: tp.height
        Tap {
            id: tapT
            kind: "tile"
            width: tp.width; height: tp.height; radius: th.corner("tile", th.radiusM, height)
            active: !!tp.tile.on
            onClicked: tp.tile.act()
            Icon {
                id: ti
                icon: tp.tile.icon ?? ""; size: tp.way === "tall" ? 26 : 22; fill: tapT.active; color: tapT.ink
                x: tp.way === "row" ? th.px(14) : (parent.width - width) / 2; y: tp.way === "tall" ? th.px(12) : (parent.height - height) / 2
            }
            Column {
                visible: tp.way !== "icon"
                x: tp.way === "tall" ? th.px(6) : ti.x + ti.width + th.px(10); width: parent.width - x - th.px(tp.way === "tall" ? 6 : tp.tile.page ? 38 : 10)
                y: tp.way === "tall" ? parent.height - height - th.px(9) : (parent.height - height) / 2
                Txt { width: parent.width; text: tp.tile.name ?? ""; size: 13; font.weight: Font.DemiBold; color: tapT.ink; horizontalAlignment: tp.way === "tall" ? Text.AlignHCenter : Text.AlignLeft }
                Txt { width: parent.width; visible: text !== ""; text: tp.tile.state ?? ""; size: 11.5; color: tapT.ink; opacity: 0.75; horizontalAlignment: tp.way === "tall" ? Text.AlignHCenter : Text.AlignLeft }
            }
            Tap {
                kind: ""
                visible: !!tp.tile.page && tp.way !== "icon"
                width: th.px(tp.way === "tall" ? 24 : 32); height: tp.way === "tall" ? width : parent.height - th.px(12); anchors { right: parent.right; rightMargin: th.px(6) }
                y: tp.way === "tall" ? th.px(6) : (parent.height - height) / 2
                radius: th.corner("tileArrow", th.radiusS, width); fillColor: tapT.active ? Qt.alpha(tapT.ink, 0.12) : th.card
                onClicked: tp.more(tp.tile.page)
                Icon { anchors.centerIn: parent; icon: "chevron_right"; size: tp.way === "tall" ? 16 : 20; color: tapT.ink }
            }
        }
    }
}

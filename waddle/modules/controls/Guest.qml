import QtQuick
import qs.config
import qs.widgets
import qs.modules.desktop
// A desktop widget living inside a panel, "w:clock:1" is a clock in its second style
Block {
    id: g
    part: "controls/guest"          // Blocks fills in the real one
    readonly property bool guest: true
    property string code: part.slice(part.lastIndexOf("/") + 1)
    readonly property var bits: code.split(":")
    readonly property var info: Kinds.get(bits[1])
    readonly property real k: ld.item ? Math.min(1, (hold.width - th.px(24)) / Math.max(1, ld.item.implicitWidth)) : 1
    Rectangle {
        width: g.hold.width; height: (ld.item ? ld.item.implicitHeight * g.k : 40) + th.px(24)
        radius: th.corner("card", th.radiusM, 0); color: g.slab ? "transparent" : th.card
        Loader { id: ld; source: g.info ? "../desktop/w/" + g.info.file + ".qml" : ""; scale: g.k; transformOrigin: Item.TopLeft; x: (parent.width - (item?.implicitWidth ?? 0) * g.k) / 2; y: th.px(12); onLoaded: { item.part = g.part; item.inside = true; item.cfg = { t: g.bits[1], s: Number(g.bits[2] ?? 0) }; } }
    }
}

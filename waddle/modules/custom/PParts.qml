import QtQuick
import qs.config
import qs.services
import qs.widgets
// Buttons, sliders and so on: their colours, edge and roundness here, or everywhere when "Everything" is picked
Column {
    id: pg
    width: parent?.width ?? 0; spacing: th.px(5)
    property string open: Custom.kind || "tile"
    Connections { target: Custom; function onKindChanged() { if (Custom.kind) pg.open = Custom.kind; } }
    Txt { width: parent.width; text: Custom.all ? "These change them everywhere" : "Only in: " + Custom.title(Custom.target); size: 12; color: th.sub; height: th.px(22); leftPadding: th.px(4) }
    Repeater {
        model: Custom.kinds
        Rectangle {
            id: k
            required property var modelData
            readonly property string at: "kinds." + modelData.id + "."
            readonly property bool on: pg.open === modelData.id
            width: pg.width; height: th.px(42) + (on ? inner.implicitHeight + th.px(8) : 0); radius: th.radiusS; color: th.card; clip: true
            Behavior on height { enabled: Motion.moves; Anim { easing.type: Easing.OutCubic } }
            Tap { kind: ""; flat: true; width: parent.width; height: th.px(42); radius: parent.radius; onClicked: pg.open = k.on ? "" : k.modelData.id
                Icon { x: th.px(11); height: parent.height; icon: k.modelData.icon; size: 19; color: Custom.own("kinds." + k.modelData.id) ? th.accent : th.text }
                Txt { x: th.px(40); height: parent.height; text: k.modelData.name; size: 13; font.weight: Font.DemiBold }
                Icon { icon: "expand_more"; size: 18; rotation: k.on ? 180 : 0; Behavior on rotation { Anim {} } anchors { right: parent.right; rightMargin: th.px(10); verticalCenter: parent.verticalCenter } } }
            Column {
                id: inner
                visible: k.on; x: th.px(10); y: th.px(42); width: parent.width - x * 2
                Swatches { columns: 4; keys: [[k.at + "off", k.modelData.id.includes("lider") ? "Rail" : "Normal", Custom.th.raised], [k.at + "on", "Switched on", Custom.th.accent], [k.at + "line", "Edge", Custom.th.accent]] }
                CSlide { title: "Edge"; key: k.at + "edge"; fallback: 0; to: 5; step: 0.5; unit: " px" }
                CSlide { title: "Roundness"; key: "corners." + k.modelData.corner; from: -1; to: 40; step: 1; unit: " px" }
                CSlide { visible: !!k.modelData.size; title: "Thickness"; key: k.at + "size"; fallback: 1; from: 0.5; to: 2.5; step: 0.05; shows: 100; unit: "%" }
            }
        }
    }
    Part {
        title: "Corners of the rest"
        CSlide { title: "Boxes"; key: "corners.card"; from: -1; to: 40; step: 1; unit: " px" }
        CSlide { title: "Album art"; key: "corners.albumArt"; from: -1; to: 60; step: 1; unit: " px" }
        CSlide { title: "Slider knob"; key: "corners.sliderKnob"; from: -1; to: 20; step: 1; unit: " px" }
        CSlide { title: "Switch knob"; key: "corners.toggleKnob"; from: -1; to: 20; step: 1; unit: " px" }
        Txt { text: "-1 follows the roundness of the whole thing"; size: 11; color: th.faint; height: th.px(22) }
    }
    Item { width: 1; height: th.px(6) }
}

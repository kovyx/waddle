import QtQuick
import qs.config
import qs.services
import qs.widgets
Column {
    id: pg
    width: parent?.width ?? 0
    Row {
        visible: Looks.canUndo; spacing: th.px(8); height: visible ? th.px(52) : 0
        Txt { height: th.px(38); text: "Trying a look."; size: 13; font.weight: Font.DemiBold; leftPadding: th.px(8) }
        Btn { text: "Keep it"; primary: true; icon: "check"; onClicked: Looks.keep() }
        Btn { text: "Back to mine"; icon: "undo"; onClicked: Looks.undo() }
    }
    Group {
        title: "Ready made"
        Opt { title: "Click one to try it"; desc: "Your wallpaper and what is on the bar stay. You can always go back"; words: "theme style preset look skin sk8er glass terminal vaporwave"
            below: Grid {
                id: g
                width: parent.width; columns: 3; spacing: th.px(8); bottomPadding: th.px(10)
                Repeater { model: [...Looks.builtin, ...Looks.mine]; Tap {
                    id: l
                    required property var modelData
                    readonly property var c: Theme.presetColors((Theme.presets.find(p => p.id === modelData.seed) ?? { seed: th.seed }).seed)
                    readonly property real r: Math.min(18, (modelData.stock ? Config.def("appearance.radius") : modelData.set?.["appearance.radius"] ?? modelData.all?.appearance?.radius ?? 16) * 0.6)
                    width: (g.width - th.px(16)) / 3; height: th.px(118); radius: th.corner("card", th.radiusM, height); fillColor: c.bg; border.width: Looks.last === modelData.id ? 3 : 1; border.color: Looks.last === modelData.id ? th.accent : th.outline
                    onClicked: Looks.apply(modelData)
                    Rectangle { x: th.px(10); y: th.px(10); width: parent.width - x * 2; height: th.px(12); radius: Math.min(l.r, height / 2); color: l.c.raised; Rectangle { x: 4; width: th.px(16); height: parent.height - 6; y: 3; radius: parent.radius; color: l.c.accent } }
                    Rectangle { x: th.px(10); y: th.px(28); width: parent.width * 0.42; height: th.px(38); radius: l.r; color: l.c.raised; Rectangle { x: 6; y: 7; width: parent.width * 0.6; height: 5; radius: 3; color: l.c.text } Rectangle { x: 6; y: 17; width: parent.width * 0.4; height: 5; radius: 3; color: l.c.sub } }
                    Rectangle { x: parent.width * 0.42 + th.px(18); y: th.px(28); width: parent.width - x - th.px(10); height: th.px(38); radius: l.r; gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: l.c.accent } GradientStop { position: 1; color: l.c.accent2 } } }
                    Txt { x: th.px(12); y: th.px(72); text: l.modelData.name; size: 13.5; font.weight: Font.Bold; color: l.c.text } Txt { x: th.px(12); y: th.px(91); width: parent.width - x * 2; text: l.modelData.text; size: 11; color: l.c.sub }
                    IconBtn { visible: l.modelData.id.startsWith("my"); anchors { right: parent.right; bottom: parent.bottom; margins: th.px(6) } size: 26; iconSize: 16; flat: true; icon: "delete"; iconColor: l.c.sub; onClicked: Looks.drop(l.modelData.id) }
                } }
            } }
    }
    Group { title: "Your own"; Opt { title: "Save how it looks now"; desc: "Colours, corners, motion, bar, dock, widgets and effects"; words: "save look snapshot"; Row { spacing: th.px(6); Field { id: nm; width: th.px(180); placeholder: "Name"; onAccepted: t => { Looks.save(t); text = ""; } } Btn { text: "Save"; icon: "save"; onClicked: { Looks.save(nm.text); nm.text = ""; } } } } }
}

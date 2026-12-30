import QtQuick
import qs.config
import qs.services
import qs.widgets
import "../../config/colors.js" as C
Column {
    id: pg
    width: parent?.width ?? 0
    readonly property var a: Config.o.appearance
    Group {
        title: "Colours"
        OptPick { title: "Mode"; path: "appearance.mode"; words: "dark light theme"; options: [{ v: "dark", t: "Dark", icon: "dark_mode" }, { v: "light", t: "Light", icon: "light_mode" }] }
        OptToggle { title: "Light by day, dark by night"; path: "appearance.schedule"; words: "automatic schedule sunset" }
        OptText { title: "Day starts"; path: "appearance.dayFrom"; wide: 90; on: pg.a.schedule; ok: t => /^([01]\d|2[0-3]):[0-5]\d$/.test(t) }
        OptText { title: "Night starts"; path: "appearance.nightFrom"; wide: 90; on: pg.a.schedule; ok: t => /^([01]\d|2[0-3]):[0-5]\d$/.test(t) }
        OptPick { title: "Take colours from"; path: "appearance.source"; words: "accent theme wallpaper preset"; options: [{ v: "wallpaper", t: "Wallpaper" }, { v: "preset", t: "Theme" }, { v: "custom", t: "My colour" }] }
        Opt {
            title: "Theme"; words: "preset rainy arch tux"; visible: height > 0 && pg.a.source === "preset"; path: ""
            below: Flow {
                width: parent.width; spacing: th.px(8); bottomPadding: th.px(8)
                Repeater {
                    model: Theme.presets
                    Tap {
                        id: pr
                        required property var modelData
                        readonly property var c: Theme.presetColors(modelData.seed)
                        readonly property bool sel: pg.a.preset === modelData.id
                        width: th.px(124); height: th.px(62); radius: th.corner("card", th.radiusS, height); fillColor: c.surface
                        border.width: sel ? 2 : 1; border.color: sel ? th.accent : th.outline
                        onClicked: { Config.set("appearance.preset", modelData.id); Config.set("appearance.source", "preset"); }
                        Row { x: th.px(10); y: th.px(10); spacing: th.px(5); Repeater { model: [pr.c.accent, pr.c.accent2, pr.c.text]; Rectangle { required property color modelData; width: th.px(16); height: width; radius: th.corner("swatch", width / 2, width); color: modelData } } }
                        Txt { x: th.px(10); y: th.px(34); text: pr.modelData.name; size: 12; color: pr.c.text; font.weight: Font.DemiBold }
                    }
                }
            }
        }
        Opt {
            title: "Accent colour"; path: "appearance.accent"; words: "custom hue hex"; visible: height > 0 && pg.a.source === "custom"
            Row {
                spacing: th.px(8)
                Rectangle { width: th.px(34); height: width; radius: th.corner("swatch", th.radiusS, width); color: pg.a.accent; border.width: 1; border.color: th.outline }
                Field { width: th.px(110); mono: true; text: pg.a.accent; onEdited: t => { if (/^#[0-9a-f]{6}$/i.test(t)) Config.set("appearance.accent", t); } }
            }
            below: Item {
                width: parent.width; height: th.px(40)
                Row { id: hues; width: parent.width; height: th.px(26); spacing: 0; Repeater { model: 36; Rectangle { required property int index; width: hues.width / 36; height: hues.height; color: C.lch(0.76, 0.13, index * 10) } } }
                MouseArea { anchors.fill: hues; cursorShape: Qt.PointingHandCursor; function at(x) { const c = C.lch(0.76, 0.13, Math.max(0, Math.min(359, x / width * 360))); Config.set("appearance.accent", "" + c); } onPressed: m => at(m.x); onPositionChanged: m => at(m.x) }
            }
        }
        OptSlide { title: "Tint"; desc: "How much colour goes into the panels themselves"; path: "appearance.tint"; to: 2.5; step: 0.1; shows: 100; unit: "%" }
    }
    Group {
        title: "Glass"
        OptSlide { title: "Panel opacity"; desc: "Lower is more see-through"; path: "appearance.opacity"; words: "transparency transparent"; from: 0.15; to: 1; step: 0.01; shows: 100; unit: "%" }
        OptSlide { title: "Card opacity"; desc: "Buttons and tiles on top of the glass"; path: "appearance.cardOpacity"; to: 0.3; step: 0.01; shows: 100; unit: "%" }
        OptToggle { title: "Blur"; desc: "Frost whatever is behind panels. Off saves some battery"; path: "appearance.blur" }
        OptSlide { title: "Blur size"; path: "appearance.blurSize"; from: 1; to: 20; on: pg.a.blur }
        OptSlide { title: "Blur passes"; desc: "2 is plenty for this kind of GPU"; path: "appearance.blurPasses"; from: 1; to: 4; on: pg.a.blur }
        OptToggle { title: "Edge line"; path: "appearance.outline"; words: "border outline" }
    }
    Group {
        title: "Shape and size"
        OptSlide { title: "Corner radius"; desc: "For everything. Corners has one for each part"; path: "appearance.radius"; words: "round corners"; to: 32; unit: " px" }
        OptSlide { title: "Gaps"; desc: "Around the bar, panels and windows"; path: "appearance.gaps"; words: "margin spacing"; to: 30; unit: " px" }
        OptSlide { title: "Interface scale"; path: "appearance.scale"; words: "zoom size"; from: 0.75; to: 1.6; step: 0.05; shows: 100; unit: "%" }
    }
    Group {
        title: "Fonts"
        OptFont { title: "Text"; path: "appearance.fontUi"; words: "font family" }
        OptFont { title: "Big numbers and headings"; path: "appearance.fontDisplay"; words: "font display clock" }
        OptFont { title: "Monospace"; path: "appearance.fontMono"; words: "font code" }
    }
    Group {
        title: "Tux"
        OptToggle { title: "Show Tux"; desc: "In the bar, the dock, empty lists and on the lock screen"; path: "appearance.penguin"; words: "penguin mascot" }
        OptPick { title: "Style"; path: "appearance.tuxStyle"; words: "penguin"; on: pg.a.penguin; options: [{ v: "classic", t: "Classic" }, { v: "line", t: "One colour" }] }
    }
}

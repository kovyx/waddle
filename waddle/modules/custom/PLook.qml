import QtQuick
import qs.config
import qs.services
import qs.widgets
Column {
    id: pg
    width: parent?.width ?? 0; spacing: th.px(4)
    readonly property string fill: Custom.seen("fill", "flat")
    readonly property string line: Custom.seen("line", "soft")
    readonly property bool deep: Custom.target.includes("/")
    Part {
        title: "Ready-made"
        Flow {
            id: rf
            width: parent.width; spacing: th.px(5); topPadding: th.px(2); bottomPadding: th.px(2)
            Repeater {
                model: Custom.ready
                Tap {
                    id: rt
                    required property var modelData
                    readonly property var c: modelData.set.colors ?? ({})
                    readonly property color ground: c.bg ?? th.card
                    readonly property color pen: c.text ?? (c.bg ? (ground.hslLightness > 0.55 ? "#1b1b20" : "#ffffff") : th.text)
                    kind: ""; width: (rf.width - rf.spacing * 2) / 3 - 0.1; height: th.px(44); radius: th.radiusS; fillColor: ground; border.width: 1; border.color: c.accent ?? th.outline
                    color: ground
                    onClicked: Custom.merge(modelData.set, true)
                    Rectangle { visible: !!rt.modelData.set.color2; anchors.fill: parent; radius: rt.radius; opacity: 0.8; gradient: Gradient { orientation: Gradient.Horizontal; GradientStop { position: 0; color: rt.ground } GradientStop { position: 1; color: rt.modelData.set.color2 ?? "transparent" } } }
                    Icon { x: th.px(8); height: parent.height; icon: rt.modelData.icon; size: 17; color: rt.c.accent ?? rt.pen; fill: true }
                    Txt { x: th.px(29); width: parent.width - x - 2; height: parent.height; text: rt.modelData.name; size: 11.5; font.weight: Font.Bold; color: rt.pen }
                }
            }
        }
    }
    Part {
        title: "Colours"
        Swatches { keys: [["colors.bg", "Background"], ["colors.card", "Boxes"], ["colors.accent", "Accent"], ["colors.accent2", "Second"], ["colors.text", "Text"], ["colors.sub", "Soft text"], ["colors.faint", "Hints"], ["colors.good", "Good"], ["colors.warn", "Careful"], ["colors.bad", "Danger"]] }
        CPick { title: "Light or dark"; key: "mode"; columns: 3; none: Custom.all ? null : "auto"; options: Custom.all ? [{ v: "dark", t: "Dark" }, { v: "light", t: "Light" }] : [{ v: "auto", t: "Like the rest" }, { v: "dark", t: "Dark" }, { v: "light", t: "Light" }] }
        CRow {
            title: "Colour theme"; key: Custom.all ? "" : "preset"; tall: true
            Flow {
                id: tf
                width: pg.width - th.px(20); spacing: th.px(5)
                Repeater {
                    model: Theme.presets
                    Rectangle {
                        id: td
                        required property var modelData
                        readonly property var c: Theme.presetColors(modelData.seed)
                        readonly property bool sel: Custom.all ? Theme.a.source === "preset" && Theme.a.preset === modelData.id : Custom.own("preset") === modelData.id
                        width: th.px(28); height: width; radius: width / 2; color: c.bg; border.width: sel ? 3 : 1; border.color: sel ? th.accent : th.outline
                        Rectangle { width: parent.width * 0.5; height: width; radius: width / 2; color: td.c.accent; anchors.centerIn: parent; anchors.horizontalCenterOffset: -3 }
                        Rectangle { width: parent.width * 0.3; height: width; radius: width / 2; color: td.c.accent2; anchors.centerIn: parent; anchors.horizontalCenterOffset: 6; anchors.verticalCenterOffset: 4 }
                        scale: tm.containsMouse && Motion.moves ? 1.15 : 1; Behavior on scale { Anim {} }
                        MouseArea { id: tm; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: { if (Custom.all) { Config.set("appearance.preset", td.modelData.id); Config.set("appearance.source", "preset"); } else Custom.put("preset", td.modelData.id); } }
                    }
                }
            }
        }
        CPick { visible: Custom.all; title: "Take colours from"; path: "appearance.source"; columns: 3; options: [{ v: "wallpaper", t: "Wallpaper" }, { v: "preset", t: "Theme" }, { v: "custom", t: "My colour" }] }
        CSlide { title: "Tint"; key: "tint"; to: 2.5; step: 0.05; shows: 100; unit: "%" }
    }
    Part {
        title: "Background"
        CPick { title: "Filled with"; key: "fill"; fallback: "flat"; none: "flat"; options: [{ v: "flat", t: "Colour", i: "square" }, { v: "gradient", t: "Fade", i: "gradient" }, { v: "round", t: "Spot", i: "radio_button_checked" }, { v: "picture", t: "Picture", i: "image" }] }
        Swatches { visible: pg.fill === "gradient" || pg.fill === "round"; columns: 4; keys: [["colors.bg", "From"], ["color2", "To", th.accent]] }
        CSlide { visible: pg.fill === "gradient"; title: "Direction"; key: "angle"; fallback: 135; to: 360; step: 5; unit: "°" }
        CRow {
            visible: pg.fill === "picture"; title: "Picture"; key: "picture"; tall: true
            Column {
                width: pg.width - th.px(20); spacing: th.px(5)
                Field { id: pf; width: parent.width; height: th.px(32); icon: "image"; placeholder: "Path of a picture"; text: Custom.own("picture") ?? ""; onAccepted: t => Custom.put("picture", t.trim() || undefined) }
                ListView {
                    id: pl; width: parent.width; height: th.px(52); orientation: ListView.Horizontal; spacing: th.px(5); clip: true; model: Wall.files.filter(f => !Wall.isLive(f) && !Wall.isVideo(f)); boundsBehavior: Flickable.StopAtBounds
                    WheelHandler { onWheel: e => pl.contentX = Math.max(0, Math.min(Math.max(0, pl.contentWidth - pl.width), pl.contentX - e.angleDelta.y)) }
                    delegate: Rectangle { id: pd; required property string modelData; width: th.px(80); height: pl.height; radius: 6; color: th.card; border.width: 2; border.color: Custom.own("picture") === modelData ? th.accent : "transparent"; Image { anchors { fill: parent; margins: 2 } source: "file://" + pd.modelData; sourceSize: Qt.size(160, 100); fillMode: Image.PreserveAspectCrop; asynchronous: true } MouseArea { anchors.fill: parent; cursorShape: Qt.PointingHandCursor; onClicked: Custom.put("picture", pd.modelData) } }
                }
            }
        }
        CSlide { visible: pg.fill === "picture"; title: "Colour over it"; key: "dim"; fallback: 0.35; shows: 100; unit: "%" }
        CSlide { visible: pg.fill !== "picture"; title: "Solid"; key: "opacity"; shows: 100; unit: "%"; from: Custom.all ? 0.12 : 0 }
        CSlide { title: "Boxes on it"; key: "cardOpacity"; to: Custom.th.pal.card ? 1 : 0.5; shows: 100; unit: "%" }
        CSlide { title: "Shine on top"; key: "sheen"; fallback: 1; to: 3; step: 0.1; shows: 100; unit: "%" }
    }
    Part {
        title: "Pattern"
        CPick { title: "Drawn on it"; key: "pattern"; fallback: "none"; none: "none"; columns: 3; options: [{ v: "none", t: "None" }, { v: "grain", t: "Grain" }, { v: "dots", t: "Dots" }, { v: "grid", t: "Grid" }, { v: "stripes", t: "Stripes" }, { v: "waves", t: "Waves" }, { v: "aurora", t: "Aurora" }, { v: "stars", t: "Stars" }, { v: "scan", t: "Scan lines" }] }
        CSlide { title: "Strength"; key: "patternAmount"; fallback: 0.4; shows: 100; unit: "%" }
        CSwitch { title: "It moves"; key: "patternMove"; fallback: true }
    }
    Part {
        title: "Edge and glow"
        CSlide { title: "Edge"; key: "border"; fallback: Theme.edge; to: 8; step: 0.5; unit: " px" }
        CPick { title: "Edge colour"; key: "line"; fallback: "soft"; none: "soft"; columns: 5; options: [{ v: "soft", t: "Soft" }, { v: "accent", t: "Accent" }, { v: "two", t: "Two" }, { v: "rainbow", t: "Rainbow" }, { v: "own", t: "Mine" }] }
        Swatches { visible: pg.line === "own"; columns: 4; keys: [["lineColor", "Edge", th.accent]] }
        CSlide { visible: pg.line === "two" || pg.line === "rainbow"; title: "Runs around"; key: "spin"; fallback: 0; to: 1.5; step: 0.05; shows: 100; unit: "%" }
        CSlide { title: "Glow"; key: "glow"; fallback: 0; to: 26; step: 1; unit: " px" }
        Swatches { visible: Custom.seen("glow", 0) > 0; columns: 4; keys: [["glowColor", "Glow", Custom.th.accent]] }
        CSwitch { visible: Custom.seen("glow", 0) > 0; title: "Beats with the music"; key: "glowBeat"; fallback: false }
    }
    Part {
        title: "Shape and writing"
        CSlide { title: "Roundness"; key: "radius"; to: 60; step: 1; unit: " px" }
        CSlide { title: "Size of it all"; key: "size"; fallback: 1; from: 0.6; to: 1.6; step: 0.05; shows: 100; unit: "%" }
        CSlide { title: "Text size"; key: "textScale"; from: 0.75; to: 1.4; step: 0.05; shows: 100; unit: "%" }
        CSlide { title: "Letter space"; key: "letter"; from: -1; to: 4; step: 0.25; unit: " px" }
        CSwitch { title: "All capitals"; key: "caps" }
        Fonts { title: "Text font"; key: "font"; fallback: Custom.th.fontUi }
        Fonts { title: "Font of headings and big numbers"; key: "fontDisplay"; fallback: Custom.th.fontDisplay }
    }
    Item { width: 1; height: th.px(6) }
}

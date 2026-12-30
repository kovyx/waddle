import QtQuick
import "colors.js" as C
// The theme of one surface ("controls") or one part of it ("controls/wifi"). It answers everything Theme does, so whatever
// sits inside a surface just says `th.accent`: its own value if there is one, else that of what it sits in, else Theme's.
QtObject {
    id: k
    required property string name
    property bool alone: false          // ignores everybody's own colours; the editor uses this to stay readable
    property var s: Skins.styles[name] ?? ({})
    readonly property string up: name.includes("/") ? name.slice(0, name.lastIndexOf("/")) : ""
    readonly property QtObject base: up ? Skins.of(up) : Theme
    readonly property var a: Theme.a

    // --- colours
    readonly property bool dark: s.colors?.bg ? C.lum(Qt.color(s.colors.bg)) < 0.3 : s.mode ? s.mode === "dark" : base.dark
    readonly property var seed: s.preset ? (Theme.presets.find(p => p.id === s.preset) ?? Theme.presets[0]).seed : base.seed
    readonly property real tint: s.tint ?? base.tint
    readonly property bool fresh: alone || !!s.preset || s.tint !== undefined || dark !== base.dark
    readonly property bool tinted: fresh || !!s.colors
    readonly property var pal: tinted ? C.own(fresh ? C.palette(seed, dark, tint) : base.pal, s.colors) : base.pal
    readonly property color bg: tinted ? pal.bg : base.bg
    readonly property color surface: tinted ? pal.surface : base.surface
    readonly property color raised: tinted ? pal.raised : base.raised
    readonly property color line: tinted ? pal.line : base.line
    readonly property color text: tinted ? pal.text : base.text
    readonly property color sub: tinted ? pal.sub : base.sub
    readonly property color faint: tinted ? pal.faint : base.faint
    readonly property color accent: tinted ? pal.accent : base.accent
    readonly property color accentDim: tinted ? pal.accentDim : base.accentDim
    readonly property color accentInk: tinted ? pal.accentInk : base.accentInk
    readonly property color accent2: tinted ? pal.accent2 : base.accent2
    readonly property color accent2Ink: tinted ? pal.accent2Ink : base.accent2Ink
    readonly property color good: tinted ? pal.good : base.good
    readonly property color warn: tinted ? pal.warn : base.warn
    readonly property color bad: tinted ? pal.bad : base.bad
    readonly property color badInk: tinted ? pal.badInk : base.badInk

    // --- glass and boxes
    readonly property real glassAlpha: s.opacity ?? base.glassAlpha
    readonly property color glass: Qt.alpha(bg, glassAlpha)
    readonly property real cardOpacity: s.cardOpacity ?? base.cardOpacity
    readonly property color cardBase: pal.card ?? text
    readonly property color card: Qt.alpha(cardBase, cardOpacity)
    readonly property color cardHover: Qt.tint(Qt.alpha(cardBase, Math.min(1, cardOpacity + 0.07)), pal.card ? Qt.alpha(text, 0.08) : "transparent")
    readonly property color cardPress: Qt.tint(Qt.alpha(cardBase, Math.min(1, cardOpacity + 0.13)), pal.card ? Qt.alpha(text, 0.14) : "transparent")
    readonly property int edge: base.edge
    readonly property color outline: edge ? Qt.alpha(text, dark ? 0.13 : 0.16) : "transparent"
    // Widgets take over the slab they all share; parts of a panel start plain, or a glowing panel would be full of glowing boxes
    readonly property var look: alone ? ({}) : up && up !== "widget" ? C.pick(s) : Object.assign({}, base.look, C.pick(s))

    // --- shape and writing
    readonly property string fontUi: s.font || base.fontUi
    readonly property string fontDisplay: s.fontDisplay || base.fontDisplay
    readonly property string fontMono: base.fontMono
    readonly property real textScale: s.textScale ?? (alone ? 1 : base.textScale)
    readonly property real letter: s.letter ?? (alone ? 0 : base.letter)
    readonly property bool caps: s.caps ?? (alone ? false : base.caps)
    readonly property real scale: Math.max(0.4, base.scale * (s.size ?? 1))
    readonly property real rad: s.radius ?? base.rad
    readonly property bool ownRad: s.radius !== undefined || base.ownRad
    readonly property int radius: px(rad)
    readonly property int radiusM: Math.round(radius * 0.7)
    readonly property int radiusS: Math.round(radius * 0.45)
    readonly property int gap: base.gap
    function px(n: real): int { return Math.round(n * scale); }
    // A surface with its own roundness doesn't listen to the corners set for everything
    function cornerOf(id: string): int { return s.corners?.[id] ?? (alone || s.radius !== undefined ? -1 : base.cornerOf(id)); }
    function corner(id: string, auto: real, side: real): real {
        const v = cornerOf(id), r = v < 0 ? auto : px(v);
        return side > 0 ? Math.min(r, side / 2) : r;
    }
    function kind(id: string): var { const b = alone ? Theme.none : base.kind(id), m = s.kinds?.[id]; return m ? Object.assign({}, b, m) : b; }
}

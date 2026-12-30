pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import "colors.js" as C

Singleton {
    id: root
    readonly property var a: Config.o.appearance
    readonly property bool dark: a.mode !== "light"

    readonly property var presets: [
        { id: "rainy",   name: "Rainy city",     seed: { h: 300, c: 0.10, h2: 62 } },
        { id: "btw",     name: "btw blue",       seed: { h: 236, c: 0.14, h2: 200 } },
        { id: "tux",     name: "Tux",            seed: { h: 80,  c: 0.0,  h2: 72 } },
        { id: "sunset",  name: "Sunset",         seed: { h: 38,  c: 0.15, h2: 350 } },
        { id: "gum",     name: "Bubblegum",      seed: { h: 350, c: 0.15, h2: 230 } },
        { id: "moss",    name: "Moss",           seed: { h: 140, c: 0.12, h2: 95 } },
        { id: "glacier", name: "Glacier",        seed: { h: 200, c: 0.10, h2: 290 } },
        { id: "espresso",name: "Espresso",       seed: { h: 65,  c: 0.09, h2: 30 } },
        { id: "sk8er",   name: "Sk8er",          seed: { h: 358, c: 0.17, h2: 130 } },
        { id: "matrix",  name: "Matrix",         seed: { h: 145, c: 0.17, h2: 170 } },
        { id: "vapor",   name: "Vaporwave",      seed: { h: 330, c: 0.16, h2: 200 } },
        { id: "lava",    name: "Lava",           seed: { h: 28,  c: 0.17, h2: 70 } },
        { id: "lemon",   name: "Lemon",          seed: { h: 100, c: 0.15, h2: 150 } },
        { id: "ocean",   name: "Deep sea",       seed: { h: 220, c: 0.12, h2: 160 } },
        { id: "grape",   name: "Grape soda",     seed: { h: 310, c: 0.17, h2: 100 } },
        { id: "mint",    name: "Mint",           seed: { h: 170, c: 0.11, h2: 20 } },
        { id: "peach",   name: "Peach",          seed: { h: 52,  c: 0.11, h2: 0 } },
        { id: "ink",     name: "Ink",            seed: { h: 260, c: 0.0,  h2: 25 } }
    ]
    // From the wallpaper; remembered between starts so the colours are right from the first frame.
    property var wallpaperSeed: stored.seed
    property real party: -1         // a hue while party mode runs
    readonly property var seed: {
        if (party >= 0) return { h: party, c: 0.17, h2: (party + 140) % 360 };
        if (a.source === "custom") { const c = C.toLch(Qt.color(a.accent)); return { h: c.h, c: c.c, h2: (c.h + 130) % 360 }; }
        if (a.source === "wallpaper" && wallpaperSeed && wallpaperSeed.h !== undefined) return wallpaperSeed;
        return (presets.find(p => p.id === a.preset) ?? presets[0]).seed;
    }
    // What the "Everything" surface of customise mode changes, see Skin.qml
    readonly property var s: C.tidy(Config.o.skins.styles?.all)
    readonly property real tint: a.tint
    readonly property var pal: C.own(C.palette(seed, dark, a.tint), dark ? a.ownDark : a.ownLight)
    function presetColors(s: var): var { return C.palette(s, dark, a.tint); }
    function mix(l: real, c: real, h: real): color { return C.lch(l, c, (h % 360 + 360) % 360); }

    // Theme changes cross-fade. One animation blends the old palette into the new one.
    // (A Behavior inside a singleton crashes Qt 6.12.1, so don't "simplify" this into Behaviors.)
    property var _from: null
    property real _k: 1
    onPalChanged: {
        if (!_shown) { _shown = pal; return; }
        const now = {};
        for (const n in pal) now[n] = root[n];
        _from = now; _shown = pal;
        if (Motion.on) { fade.stop(); _k = 0; fade.start(); } else _k = 1;
    }
    property var _shown: null
    Component.onCompleted: _shown = pal
    NumberAnimation { id: fade; target: root; property: "_k"; from: 0; to: 1; duration: 500; easing.type: Easing.InOutQuad }
    function _mix(n: string): color {
        const b = pal[n];
        if (_k >= 1 || !_from) return b;
        const a = _from[n], k = _k;
        return Qt.rgba(a.r + (b.r - a.r) * k, a.g + (b.g - a.g) * k, a.b + (b.b - a.b) * k, 1);
    }
    readonly property color bg: _mix("bg")
    readonly property color surface: _mix("surface")
    readonly property color raised: _mix("raised")
    readonly property color line: _mix("line")
    readonly property color text: _mix("text")
    readonly property color sub: _mix("sub")
    readonly property color faint: _mix("faint")
    readonly property color accent: _mix("accent")
    readonly property color accentDim: _mix("accentDim")
    readonly property color accentInk: _mix("accentInk")
    readonly property color accent2: _mix("accent2")
    readonly property color accent2Ink: _mix("accent2Ink")
    readonly property color good: _mix("good")
    readonly property color warn: _mix("warn")
    readonly property color bad: _mix("bad")
    readonly property color badInk: _mix("badInk")

    // Glass. ignore_alpha in the blur rule sits just under this, so shadows stay sharp and glass gets frosted.
    readonly property real glassAlpha: Math.max(0.12, dark ? a.opacity : Math.min(1, a.opacity + 0.2 * (1 - a.opacity) * 2))      // light glass needs a bit more body
    readonly property color glass: Qt.alpha(bg, glassAlpha)
    readonly property real cardOpacity: a.cardOpacity
    readonly property color cardBase: pal.card ?? text
    readonly property color card: Qt.alpha(cardBase, cardOpacity)
    readonly property color cardHover: Qt.tint(Qt.alpha(cardBase, Math.min(1, cardOpacity + 0.07)), pal.card ? Qt.alpha(text, 0.08) : "transparent")
    readonly property color cardPress: Qt.tint(Qt.alpha(cardBase, Math.min(1, cardOpacity + 0.13)), pal.card ? Qt.alpha(text, 0.14) : "transparent")
    readonly property int edge: a.outline ? 1 : 0
    readonly property color outline: a.outline ? Qt.alpha(text, dark ? 0.13 : 0.16) : "transparent"

    readonly property string fontUi: a.fontUi
    readonly property string fontDisplay: a.fontDisplay
    readonly property string fontMono: a.fontMono
    readonly property real scale: Math.max(0.6, a.scale)
    readonly property real textScale: s.textScale ?? 1
    readonly property real letter: s.letter ?? 0
    readonly property bool caps: s.caps ?? false
    readonly property real rad: a.radius
    readonly property bool ownRad: false
    readonly property int radius: px(a.radius)
    readonly property int radiusM: Math.round(radius * 0.7)
    readonly property int radiusS: Math.round(radius * 0.45)
    // Radius of one kind of element: its own setting, or `auto`. `side` keeps it from passing half of that length.
    function cornerOf(id: string): int { return Config.o.corners[id] ?? -1; }
    // How one sort of element (button, slider, tile…) was changed: { on, off, edge, line, size }
    readonly property var none: ({})
    function kind(id: string): var { return s.kinds?.[id] ?? none; }
    readonly property var look: C.pick(s)
    function corner(id: string, auto: real, side: real): real {
        const v = cornerOf(id), r = v < 0 ? auto : px(v);
        return side > 0 ? Math.min(r, side / 2) : r;
    }
    readonly property int gap: px(a.gaps)
    function px(n: real): int { return Math.round(n * scale); }

    ColorQuantizer {
        id: quant
        source: Config.o.appearance.source === "wallpaper" && root.wallpaperFile ? "file://" + root.wallpaperFile : ""
        depth: 6
        rescaleSize: 96
        onColorsChanged: {
            const s = C.seedFrom(colors);
            if (s) { root.wallpaperSeed = s; stored.seed = s; stateFile.writeAdapter(); }
        }
    }
    property string wallpaperFile: ""
    property bool ready: false

    FileView {
        id: stateFile
        path: Quickshell.statePath("theme.json")
        blockLoading: true
        printErrors: false
        onLoaded: root.ready = true
        onLoadFailed: root.ready = true
        JsonAdapter { id: stored; property var seed: ({}) }
    }
    // Other programs can follow Waddle's colours through this file, or the "colour hook" command.
    readonly property string exported: JSON.stringify({ mode: a.mode, bg: "" + pal.bg, surface: "" + pal.surface, text: "" + pal.text, sub: "" + pal.sub, accent: "" + pal.accent, accent2: "" + pal.accent2, error: "" + pal.bad }, null, 2)
    onExportedChanged: exportLater.restart()
    Timer {
        id: exportLater; interval: 900
        onTriggered: {
            if (root.party >= 0) return;
            colorsFile.setText(root.exported);
            if (Config.o.system.colorHook) Quickshell.execDetached(["sh", "-c", Config.o.system.colorHook, "waddle", Quickshell.statePath("colors.json")]);
        }
    }
    // kitty reads this file through one include line in its own config (waddle kitty on) and reloads by itself.
    // Don't send kitty SIGUSR1 for this: it closes a terminal that is still starting.
    readonly property string kittyTheme: {
        const m = Config.o.system.terminal;
        return "# Written by Waddle. Settings > System > Terminal colours\n" + (m === "off" ? "" : C.kitty(seed, m === "dark" || dark, a.tint) + "\n");
    }
    onKittyThemeChanged: kittyLater.restart()
    Timer {
        id: kittyLater; interval: 700; running: true
        onTriggered: if (root.party < 0) Quickshell.execDetached(["sh", "-c", 'printf "%s\n" "$1" | cmp -s - "$2/kitty-colors.conf" || printf "%s\n" "$1" > "$2/kitty-colors.conf"', "sh", root.kittyTheme.trim(), Config.dir])
    }
    FileView { id: colorsFile; path: Quickshell.statePath("colors.json"); preload: false; printErrors: false }
}

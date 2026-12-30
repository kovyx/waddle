pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config
// Whole-desktop styles. Trying one keeps a copy of what you had, so "Back to mine" always works.
Singleton {
    id: root
    readonly property var parts: ["appearance", "skins", "parts", "corners", "motion", "bar", "dock", "widgets", "effects"]
    // Only what a look says is changed; the wallpaper, items on the bar and your widgets stay yours
    readonly property var builtin: [
        { id: "waddle", name: "Waddle", text: "How it comes", seed: "gum", stock: true, set: ({}) },
        { id: "frost", name: "Frosted", text: "Dark glass islands", seed: "rainy", set: { "appearance.mode": "dark", "appearance.radius": 20, "appearance.opacity": 0.62, "appearance.gaps": 10, "bar.layout": "islands", "bar.height": 40, "motion.style": "bouncy", "motion.entrance": "pop", "appearance.source": "wallpaper", "effects.sky": "auto", "bar.workspaceStyle": "numbers" } },
        { id: "sk8er", name: "Sk8er", text: "Black, hot pink, loud", seed: "sk8er", set: { "appearance.mode": "dark", "appearance.source": "preset", "appearance.preset": "sk8er", "appearance.tint": 0.4, "appearance.radius": 4, "appearance.opacity": 0.7, "bar.layout": "floating", "bar.height": 36, "motion.style": "snappy", "motion.entrance": "slide", "effects.glow": true, "effects.sky": "off" } },
        { id: "glass", name: "Pure glass", text: "Almost nothing there", seed: "glacier", set: { "appearance.opacity": 0.12, "appearance.cardOpacity": 0.07, "appearance.radius": 26, "appearance.outline": true, "appearance.blur": true, "appearance.blurSize": 12, "bar.layout": "floating", "motion.style": "smooth", "motion.entrance": "fade", "appearance.source": "wallpaper" } },
        { id: "terminal", name: "Terminal", text: "Square, green, no nonsense", seed: "matrix", set: { "appearance.mode": "dark", "appearance.source": "preset", "appearance.preset": "matrix", "appearance.radius": 0, "appearance.gaps": 4, "appearance.opacity": 0.85, "appearance.fontUi": "JetBrainsMono Nerd Font", "bar.layout": "docked", "bar.height": 30, "motion.style": "snappy", "motion.entrance": "fade", "effects.saver": "matrix", "effects.sky": "off" } },
        { id: "vapor", name: "Vaporwave", text: "It is always 1995", seed: "vapor", set: { "appearance.mode": "dark", "appearance.source": "preset", "appearance.preset": "vapor", "appearance.tint": 2, "appearance.radius": 14, "appearance.opacity": 0.45, "bar.layout": "islands", "effects.sky": "stars", "effects.glow": true, "effects.saver": "warp", "motion.style": "smooth" } },
        { id: "cozy", name: "Cozy", text: "Warm, round and slow", seed: "espresso", set: { "appearance.source": "preset", "appearance.preset": "espresso", "appearance.radius": 30, "appearance.opacity": 0.72, "appearance.gaps": 14, "motion.style": "gentle", "motion.entrance": "unfold", "motion.speed": 0.8, "bar.layout": "islands", "effects.sky": "fireflies" } },
        { id: "blossom", name: "Blossom", text: "Petals everywhere", seed: "gum", set: { "appearance.mode": "light", "appearance.source": "preset", "appearance.preset": "gum", "appearance.radius": 24, "appearance.opacity": 0.5, "effects.sky": "petals", "motion.style": "gentle", "bar.layout": "floating" } },
        { id: "sea", name: "Deep sea", text: "Bubbles and blue", seed: "ocean", set: { "appearance.mode": "dark", "appearance.source": "preset", "appearance.preset": "ocean", "appearance.tint": 1.8, "appearance.radius": 22, "appearance.opacity": 0.5, "effects.sky": "bubbles", "motion.style": "gentle", "motion.entrance": "slide" } },
        { id: "ink", name: "Ink", text: "Black and white, sharp", seed: "ink", set: { "appearance.source": "preset", "appearance.preset": "ink", "appearance.radius": 2, "appearance.opacity": 0.9, "appearance.outline": true, "bar.layout": "docked", "motion.style": "snappy", "effects.sky": "off", "effects.glow": false } },
        { id: "winter", name: "Snowed in", text: "Cold outside", seed: "glacier", set: { "appearance.source": "preset", "appearance.preset": "glacier", "appearance.radius": 20, "appearance.opacity": 0.4, "effects.sky": "snow", "effects.amount": 1.6, "motion.style": "gentle", "bar.layout": "islands" } }
    ]
    readonly property var plain: ({ "appearance.mode": "dark", "appearance.source": "wallpaper", "appearance.tint": 1, "appearance.opacity": 0.62, "appearance.cardOpacity": 0.08, "appearance.blur": true, "appearance.radius": 20, "appearance.gaps": 10, "appearance.fontUi": "Inter", "skins.styles": ({}), "bar.layout": "islands", "bar.height": 40, "motion.style": "bouncy", "motion.entrance": "pop", "motion.speed": 1, "effects.sky": "auto", "corners.window": -1 })
    readonly property var mine: data.mine ?? []
    readonly property bool canUndo: !!data.before
    property string last: ""
    function snap(): var { const out = {}; for (const s of parts) { out[s] = {}; for (const k of Config.keysOf(Config.o[s])) out[s][k] = Config.get(s + "." + k); } return out; }
    function apply(l: var): void {
        if (!data.before) data.before = snap();
        if (l.stock) for (const k in plain) Config.reset(k);
        else if (l.set) {
            // The look it comes with is a strong one. What you never touched makes room, what you changed yourself stays
            for (const k in plain) if (!(k in l.set) && Config.same(Config.get(k), Config.def(k))) Config.set(k, plain[k]);
            for (const k in l.set) Config.set(k, l.set[k]);
        }
        else if (l.all) Config.importText(JSON.stringify(l.all));
        last = l.id; Trophies.add("looks", 1);
    }
    function undo(): void { if (!data.before) return; Config.importText(JSON.stringify(data.before)); data.before = null; last = ""; }
    function keep(): void { data.before = null; }
    function save(name: string): void { if (!name.trim()) return; data.mine = [...mine, { id: "my" + Date.now().toString(36), name: name.trim(), text: "Yours", all: snap() }]; }
    function drop(id: string): void { data.mine = mine.filter(m => m.id !== id); }
    FileView { id: view; path: Config.dir + "/looks.json"; blockLoading: true; printErrors: false; atomicWrites: true; onAdapterUpdated: later.restart(); JsonAdapter { id: data; property var mine: []; property var before: null } }
    Timer { id: later; interval: 400; onTriggered: view.writeAdapter() }
}

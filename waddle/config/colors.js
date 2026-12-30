.pragma library
// OKLCH colour maths: keeps every generated theme at the same contrast, whatever the wallpaper looks like.
function lin(c) { return c <= 0.04045 ? c / 12.92 : Math.pow((c + 0.055) / 1.055, 2.4); }
function gam(c) { return c <= 0.0031308 ? 12.92 * c : 1.055 * Math.pow(c, 1 / 2.4) - 0.055; }

function toLch(col) {
    const r = lin(col.r), g = lin(col.g), b = lin(col.b);
    const l = Math.cbrt(0.4122214708 * r + 0.5363325363 * g + 0.0514459929 * b);
    const m = Math.cbrt(0.2119034982 * r + 0.6806995451 * g + 0.1073969566 * b);
    const s = Math.cbrt(0.0883024619 * r + 0.2817188376 * g + 0.6299787005 * b);
    const L = 0.2104542553 * l + 0.7936177850 * m - 0.0040720468 * s;
    const A = 1.9779984951 * l - 2.4285922050 * m + 0.4505937099 * s;
    const B = 0.0259040371 * l + 0.7827717662 * m - 0.8086757660 * s;
    return { l: L, c: Math.hypot(A, B), h: (Math.atan2(B, A) * 180 / Math.PI + 360) % 360 };
}
function raw(L, C, h) {
    const a = C * Math.cos(h * Math.PI / 180), b = C * Math.sin(h * Math.PI / 180);
    const l = Math.pow(L + 0.3963377774 * a + 0.2158037573 * b, 3);
    const m = Math.pow(L - 0.1055613458 * a - 0.0638541728 * b, 3);
    const s = Math.pow(L - 0.0894841775 * a - 1.2914855480 * b, 3);
    return [4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
            -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
            -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s];
}
function lch(L, C, h) {
    let c = C, v = raw(L, c, h);
    for (let i = 0; i < 24 && c > 0.001 && v.some(x => x < -0.0005 || x > 1.0005); i++) { c *= 0.9; v = raw(L, c, h); }
    const f = v.map(x => gam(Math.max(0, Math.min(1, x))));
    return Qt.rgba(f[0], f[1], f[2], 1);
}
function palette(seed, dark, tint) {
    const h = seed.h, h2 = seed.h2, t = tint * Math.min(1, seed.c / 0.06);
    const ca = Math.min(0.17, seed.c < 0.02 ? 0.004 : Math.max(0.09, seed.c));
    if (dark) return {
        bg: lch(0.19, 0.030 * t, h), surface: lch(0.235, 0.034 * t, h), raised: lch(0.29, 0.038 * t, h),
        line: lch(0.45, 0.045 * t, h), text: lch(0.955, 0.012 * t, h), sub: lch(0.79, 0.026 * t, h), faint: lch(0.64, 0.034 * t, h),
        accent: lch(0.79, ca, h), accentDim: lch(0.42, ca * 0.62, h), accentInk: lch(0.20, 0.045 * t, h),
        accent2: lch(0.82, 0.13, h2), accent2Ink: lch(0.22, 0.05, h2),
        good: lch(0.81, 0.14, 155), warn: lch(0.84, 0.14, 82), bad: lch(0.71, 0.17, 22), badInk: lch(0.18, 0.05, 22) };
    return {
        bg: lch(0.955, 0.016 * t, h), surface: lch(0.925, 0.022 * t, h), raised: lch(0.885, 0.03 * t, h),
        line: lch(0.70, 0.045 * t, h), text: lch(0.24, 0.035 * t, h), sub: lch(0.41, 0.045 * t, h), faint: lch(0.52, 0.045 * t, h),
        accent: lch(0.50, Math.min(0.16, ca * 1.15), h), accentDim: lch(0.82, ca * 0.6, h), accentInk: lch(0.985, 0.01 * t, h),
        accent2: lch(0.58, 0.14, h2), accent2Ink: lch(0.985, 0.01, h2),
        good: lch(0.50, 0.13, 155), warn: lch(0.56, 0.12, 75), bad: lch(0.53, 0.19, 25), badInk: lch(0.985, 0.01, 25) };
}
// The hues that cover most of a picture, biggest first (up to 4, at least 35 degrees apart). Empty for a grey one.
function mainHues(all) {
    const bins = new Array(36).fill(0), out = [];
    for (const x of all) if (x.c > 0.025 && x.l > 0.08 && x.l < 0.97) bins[Math.floor(x.h / 10) % 36] += x.c;
    const at = i => bins[(i + 36) % 36], sm = bins.map((_, i) => at(i - 1) * 0.6 + at(i) + at(i + 1) * 0.6), top = Math.max(...sm);
    if (top < 0.05) return out;
    for (const i of sm.map((_, k) => k).sort((a, b) => sm[b] - sm[a])) {
        if (sm[i] < top * 0.08 || out.length === 4) break;
        const l = at(i - 1) * 0.6, r = at(i + 1) * 0.6, h = (i * 10 + 5 + 10 * (r - l) / sm[i] + 360) % 360;
        if (out.every(o => Math.abs(((h - o + 540) % 360) - 180) >= 35)) out.push(h);
    }
    return out;
}
// A kitty theme in the wallpaper's own colours: background, blue, cyan and magenta take its main hues;
// red, green and yellow move towards the nearest one but keep their meaning.
function kitty(seed, dark, tint) {
    const p = palette(seed, dark, tint), grey = seed.c < 0.02, t = grey ? 0 : tint;
    const H = seed.hues && seed.hues.length ? seed.hues : [seed.h, seed.h2], base = H[0];
    const diff = (a, b) => ((a - b + 540) % 360) - 180;
    const lean = (h, max) => { const d = H.map(x => diff(x, h)).sort((a, b) => Math.abs(a) - Math.abs(b))[0]; return h + (grey ? 0 : Math.max(-max, Math.min(max, d * 0.6))); };
    const tone = (l, c) => lch(l, c * t, base);
    const hue = [["1", lean(24, 14)], ["2", lean(148, 32)], ["3", lean(80, 24)], ["4", grey ? 255 : base], ["5", grey ? 335 : H[2] ?? (H[1] !== undefined ? seed.h2 : base + 60)], ["6", grey ? 200 : H[1] ?? base - 45]];
    const bg = dark ? tone(0.21, 0.05) : tone(0.925, 0.042);
    const out = { foreground: dark ? tone(0.95, 0.02) : tone(0.25, 0.05), background: bg, selection_foreground: p.accentInk, selection_background: p.accent, cursor: p.accent, cursor_text_color: p.accentInk, url_color: p.accent,
        active_border_color: p.accent, inactive_border_color: p.line, bell_border_color: p.warn,
        active_tab_foreground: p.accentInk, active_tab_background: p.accent, inactive_tab_foreground: dark ? tone(0.8, 0.03) : tone(0.41, 0.05), inactive_tab_background: dark ? tone(0.27, 0.055) : tone(0.88, 0.05), tab_bar_background: bg,
        color0: dark ? tone(0.36, 0.05) : tone(0.27, 0.05), color8: dark ? tone(0.64, 0.05) : tone(0.53, 0.05), color7: dark ? tone(0.83, 0.03) : tone(0.61, 0.04), color15: dark ? tone(0.95, 0.02) : tone(0.40, 0.05) };
    const c = grey ? 0.07 : 0.13;
    for (const [n, h] of hue) {
        out["color" + n] = lch(dark ? 0.77 : 0.48, c, h);
        out["color" + (+n + 8)] = lch(dark ? 0.85 : 0.41, c, h);
    }
    return Object.keys(out).map(k => k + " " + out[k]).join("\n");
}
// Picks the liveliest colour of a wallpaper, plus a second one with a clearly different hue.
function seedFrom(cols) {
    const all = Array.from(cols).map(toLch);
    if (!all.length) return null;
    const score = x => x.c * (1 - Math.abs(x.l - 0.62) * 0.9) + (x.l > 0.12 && x.l < 0.95 ? 0.01 : -0.05);
    const s = all.sort((a, b) => score(b) - score(a)), a = s[0];
    const gap = x => { const d = Math.abs(x.h - a.h) % 360; return d > 180 ? 360 - d : d; };
    const b = s.find(x => x.c > 0.035 && gap(x) > 45);
    // a muted picture still gets a real accent, a truly grey one stays grey
    return { h: a.h, c: a.c > 0.02 ? Math.max(0.085, a.c) : a.c, h2: b ? b.h : (a.h + 130) % 360, hues: mainHues(all) };
}
// --- your own colours on top of a generated palette
function lum(c) { return 0.2126 * lin(c.r) + 0.7152 * lin(c.g) + 0.0722 * lin(c.b); }
function contrast(a, b) { const x = lum(a), y = lum(b); return (Math.max(x, y) + 0.05) / (Math.min(x, y) + 0.05); }
function blend(a, b, t) { return Qt.rgba(a.r + (b.r - a.r) * t, a.g + (b.g - a.g) * t, a.b + (b.b - a.b) * t, 1); }
// Dark or light writing for that background, in the background's own hue
function ink(bg) {
    const x = toLch(bg), h = x.h, c = Math.min(0.03, x.c * 0.3), d = lch(0.19, c, h), l = lch(0.98, c * 0.4, h);
    return contrast(bg, l) >= contrast(bg, d) ? l : d;
}
// `mine` holds only the colours somebody picked. What hangs off them (text on an accent, softer text, raised boxes) follows,
// so a new background never leaves unreadable text behind.
function own(pal, mine) {
    if (!mine || !Object.keys(mine).length) return pal;
    const p = Object.assign({}, pal), c = {};
    for (const k in mine) if (isColour(mine[k])) { c[k] = Qt.color(mine[k]); p[k] = c[k]; }
    if (c.bg || c.text) {
        if (!c.text && contrast(p.bg, p.text) < 5) p.text = ink(p.bg);
        if (!c.sub) p.sub = blend(p.text, p.bg, 0.24);
        if (!c.faint) p.faint = blend(p.text, p.bg, 0.42);
        p.line = blend(p.text, p.bg, 0.6);
        if (c.bg) { p.surface = blend(p.bg, p.text, 0.05); p.raised = blend(p.bg, p.text, 0.11); }
    }
    if (c.accent) { if (!c.accentInk) p.accentInk = ink(c.accent); p.accentDim = blend(p.bg, c.accent, 0.4); }
    if (c.accent2) p.accent2Ink = ink(c.accent2);
    if (c.bad) p.badInk = ink(c.bad);
    return p;
}
// Styles come from a file anybody can edit or import, so only values that make sense get through
function isColour(v) { return typeof v === "string" && /^#([0-9a-f]{3}|[0-9a-f]{6}|[0-9a-f]{8})$/i.test(v); }
const ranges = { tint: [0, 4], angle: [0, 360], dim: [0, 1], opacity: [0, 1], cardOpacity: [0, 1], sheen: [0, 4], patternAmount: [0, 1], border: [0, 12], spin: [0, 3], glow: [0, 40], radius: [0, 80], size: [0.5, 2], textScale: [0.6, 1.8], letter: [-2, 8] };
function tidy(s) {
    const o = {}, obj = x => x && typeof x === "object" && !Array.isArray(x);
    if (!obj(s)) return o;
    const num = (v, r) => Math.min(r[1], Math.max(r[0], v));
    for (const k in s) {
        const v = s[k];
        if (v === null || v === undefined) continue;
        if (ranges[k]) { if (typeof v === "number" && isFinite(v)) o[k] = num(v, ranges[k]); }
        else if (/^(color2|lineColor|glowColor)$/.test(k)) { if (isColour(v)) o[k] = v; }
        else if (k === "colors") { const c = {}; if (obj(v)) for (const n in v) if (isColour(v[n])) c[n] = v[n]; if (Object.keys(c).length) o.colors = c; }
        else if (k === "corners") { const c = {}; if (obj(v)) for (const n in v) if (typeof v[n] === "number" && isFinite(v[n])) c[n] = num(v[n], [-1, 80]); if (Object.keys(c).length) o.corners = c; }
        else if (k === "kinds") {
            const all = {};
            if (obj(v)) for (const n in v) { const c = {}; if (obj(v[n])) for (const p in v[n]) { const x = v[n][p]; if (p === "edge" || p === "size" ? typeof x === "number" && isFinite(x) : isColour(x)) c[p] = typeof x === "number" ? num(x, p === "size" ? [0.4, 3] : [0, 8]) : x; } if (Object.keys(c).length) all[n] = c; }
            if (Object.keys(all).length) o.kinds = all;
        }
        else o[k] = v;
    }
    return o;
}
function tidyAll(m) { const o = {}; if (m && typeof m === "object") for (const k in m) { const s = tidy(m[k]); if (Object.keys(s).length) o[k] = s; } return o; }
// The part of a style that describes the slab itself
const slab = ["fill", "color2", "angle", "picture", "dim", "border", "line", "lineColor", "spin", "glow", "glowColor", "glowBeat", "sheen", "pattern", "patternAmount", "patternMove"];
function pick(s) { const o = {}; for (const k of slab) if (s[k] !== undefined) o[k] = s[k]; return o; }

.pragma library
// A small calculator with its own parser: nothing typed into the launcher is ever run as code.
const FN = { sqrt: Math.sqrt, cbrt: Math.cbrt, sin: Math.sin, cos: Math.cos, tan: Math.tan, asin: Math.asin, acos: Math.acos, atan: Math.atan,
    ln: Math.log, log: Math.log10, log2: Math.log2, exp: Math.exp, abs: Math.abs, floor: Math.floor, ceil: Math.ceil, round: Math.round,
    deg: x => x * 180 / Math.PI, rad: x => x * Math.PI / 180 };
const K = { pi: Math.PI, e: Math.E, tau: Math.PI * 2, phi: (1 + Math.sqrt(5)) / 2 };
function parse(src) {
    const t = src.replace(/×/g, "*").replace(/÷/g, "/").replace(/−/g, "-").replace(/π/g, "pi").replace(/\*\*/g, "^").replace(/(\d),(?=\d{3}\b)/g, "$1").match(/0x[0-9a-f]+|0b[01]+|\d*\.?\d+(?:e[+-]?\d+)?|[a-z][a-z0-9]*|[-+*\/%^()!]|\S/gi) || [];
    let i = 0;
    const peek = () => t[i], eat = x => t[i] === x ? (i++, true) : false;
    function sum() { let v = mul(); for (;;) { if (eat("+")) v += mul(); else if (eat("-")) v -= mul(); else return v; } }
    function mul() {
        let v = unary();
        for (;;) {
            if (eat("*")) v *= unary(); else if (eat("/")) v /= unary();
            else if (peek() === "%" && t[i + 1] !== undefined && /[\d(a-z.]/i.test(t[i + 1])) { i++; v %= unary(); }
            else if (peek() !== undefined && /^[(a-z]/i.test(peek())) v *= unary();
            else return v;
        }
    }
    function unary() { if (eat("-")) return -unary(); if (eat("+")) return unary(); return pow(); }
    function pow() { const v = post(); return eat("^") ? Math.pow(v, unary()) : v; }
    function post() {
        let v = atom();
        for (;;) {
            if (eat("!")) { if (v < 0 || v > 170 || v % 1) throw 0; let r = 1; for (let k = 2; k <= v; k++) r *= k; v = r; }
            else if (peek() === "%" && (t[i + 1] === undefined || !/[\d(a-z.]/i.test(t[i + 1]))) { i++; v /= 100; }
            else return v;
        }
    }
    function atom() {
        const x = t[i++];
        if (x === undefined) throw 0;
        if (x === "(") { const v = sum(); if (!eat(")") && i < t.length) throw 0; return v; }
        if (/^[\d.]/.test(x)) { const v = Number(x); if (isNaN(v)) throw 0; return v; }
        const n = x.toLowerCase();
        if (n in K) return K[n];
        if (n in FN) { if (eat("(")) { const v = sum(); if (!eat(")") && i < t.length) throw 0; return FN[n](v); } return FN[n](unary()); }
        throw 0;
    }
    const v = sum();
    if (i < t.length) throw 0;
    return v;
}
function run(src) {
    try {
        const v = parse(src);
        if (typeof v !== "number" || !isFinite(v)) return null;
        return Math.abs(v) >= 1e15 || (v !== 0 && Math.abs(v) < 1e-6) ? v.toExponential(8).replace(/\.?0+e/, "e") : String(Number(v.toPrecision(13)));
    } catch (e) { return null; }
}
// Only treat plain typing as maths when it really looks like it
function looksLike(s) { return /\d/.test(s) && /[-+*\/^%!×÷]|\b(sqrt|sin|cos|tan|log|ln)\b/.test(s) && !/^[-+]?\d+$/.test(s.trim()) && /^[\d\s.,a-z()+\-*\/%^!×÷−π]+$/i.test(s) && run(s) !== null; }

// "5 km in miles", "30 c to f", "2 h in min", "1.5 gb to mb"
const U = {};
(function () {
    const add = (kind, list) => { for (const [f, ...n] of list) for (const x of n) U[x] = [kind, f, n[0]]; };
    add("len", [[1, "m", "meter", "meters", "metre", "metres"], [1000, "km", "kilometers", "kilometres"], [0.01, "cm"], [0.001, "mm"], [1609.344, "mi", "mile", "miles"], [0.9144, "yd", "yard", "yards"], [0.3048, "ft", "foot", "feet"], [0.0254, "in", "inch", "inches"], [1852, "nmi"]]);
    add("mass", [[1, "g", "gram", "grams"], [1000, "kg", "kilo", "kilos"], [0.001, "mg"], [453.59237, "lb", "lbs", "pound", "pounds"], [28.349523, "oz", "ounce", "ounces"], [6350.29318, "st", "stone"], [1e6, "t", "tonne", "tonnes"]]);
    add("time", [[1, "s", "sec", "seconds"], [60, "min", "minute", "minutes"], [3600, "h", "hr", "hour", "hours"], [86400, "d", "day", "days"], [604800, "wk", "week", "weeks"], [31557600, "yr", "year", "years"]]);
    add("data", [[1, "b", "byte", "bytes"], [1e3, "kb"], [1e6, "mb"], [1e9, "gb"], [1e12, "tb"], [1024, "kib"], [1048576, "mib"], [1073741824, "gib"], [1099511627776, "tib"]]);
    add("vol", [[1, "l", "liter", "litre", "liters", "litres"], [0.001, "ml"], [0.01, "cl"], [0.1, "dl"], [3.785411784, "gal", "gallon", "gallons"], [0.2365882365, "cup", "cups"], [0.473176473, "pint", "pints"], [0.01478676, "tbsp"], [0.00492892, "tsp"]]);
    add("speed", [[1, "m/s", "mps"], [1 / 3.6, "km/h", "kmh", "kph"], [0.44704, "mph"], [0.514444, "kn", "knots"]]);
    add("area", [[1, "m2", "sqm"], [1e6, "km2"], [10000, "ha", "hectares"], [4046.8564, "acre", "acres"], [0.09290304, "ft2", "sqft"]]);
})();
function units(q) {
    const m = q.trim().toLowerCase().match(/^(-?[\d.,]+)\s*°?\s*([a-z][a-z0-9\/]*)\s+(?:in|to|as|into)\s+°?([a-z][a-z0-9\/]*)$/);
    if (!m) return null;
    const v = Number(m[1].replace(/,/g, "")), T = { c: "c", celsius: "c", f: "f", fahrenheit: "f", k: "k", kelvin: "k" };
    if (isNaN(v)) return null;
    const nice = x => String(Number(x.toPrecision(7)));
    if (T[m[2]] && T[m[3]]) { const a = T[m[2]], b = T[m[3]], c = a === "c" ? v : a === "f" ? (v - 32) * 5 / 9 : v - 273.15; return nice(b === "c" ? c : b === "f" ? c * 9 / 5 + 32 : c + 273.15) + (b === "k" ? " K" : " °" + b.toUpperCase()); }
    const a = U[m[2]], b = U[m[3]];
    return a && b && a[0] === b[0] ? nice(v * a[1] / b[1]) + " " + m[3] : null;
}

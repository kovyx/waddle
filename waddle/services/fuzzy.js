.pragma library
// 0 = no match. Prefix beats word start beats substring beats scattered letters.
function score(q, s) {
    if (!q) return 1;
    if (!s) return 0;
    q = q.toLowerCase(); s = s.toLowerCase();
    if (s === q) return 1000;
    if (s.startsWith(q)) return 800 - Math.min(100, s.length - q.length);
    const at = s.indexOf(q);
    if (at > 0) return (/[\s\-_.\/(]/.test(s[at - 1]) ? 650 : 450) - Math.min(100, at);
    let i = 0, total = 0, run = 0, last = -2;
    for (let j = 0; j < s.length && i < q.length; j++) {
        if (s[j] !== q[i]) continue;
        run = j === last + 1 ? run + 1 : 0;
        total += 10 + run * 12 + (j === 0 || /[\s\-_.]/.test(s[j - 1]) ? 25 : 0) - Math.min(8, j - last - 1);
        last = j; i++;
    }
    return i === q.length && total > q.length * 8 ? Math.min(400, total) : 0;
}
// "fire web" matches when every word matches
function words(q, s) {
    const parts = q.trim().split(/\s+/);
    if (parts.length < 2) return score(q.trim(), s);
    let sum = 0;
    for (const p of parts) { const v = score(p, s); if (!v) return score(q.trim(), s); sum += v; }
    return sum / parts.length;
}

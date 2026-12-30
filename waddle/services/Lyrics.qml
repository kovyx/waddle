pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Time-synced lyrics from lrclib.net for whatever is playing. Off until you allow it, because it sends the title and artist there.
Singleton {
    id: root
    readonly property var o: Config.o.lyrics
    property string server: Quickshell.env("WADDLE_LYRICS_URL") || "https://lrclib.net"
    property int watchers: 0
    property var lines: []              // [{ t, s }] seconds and text
    property string plain: ""
    property string state: "idle"       // idle | off | loading | synced | plain | none | error
    property real pos: 0
    property int index: -1
    readonly property string line: index >= 0 ? lines[index]?.s ?? "" : ""
    readonly property string next: lines[index + 1]?.s ?? ""
    readonly property bool synced: state === "synced"
    readonly property string key: Media.active && Media.player?.trackTitle ? Media.player.trackTitle + "\n" + Media.player.trackArtist : ""
    property var _cache: ({})
    property string _for: ""

    function clean(s: string): string { return s.replace(/\s*[-(\[][^-(\[]*(remaster|live|version|edit|mono|stereo|official|video|audio|lyric)[^)\]]*[)\]]?\s*$/i, "").trim(); }
    function parse(text: string): var {
        const out = [];
        for (const l of text.split("\n")) {
            const tags = (l.match(/\[\d+:\d+(?:\.\d+)?\]/g) ?? []).map(x => x.match(/(\d+):([\d.]+)/)), s = l.replace(/\[[^\]]*\]/g, "").trim();
            for (const m of tags) out.push({ t: Number(m[1]) * 60 + Number(m[2]), s });
        }
        return out.sort((a, b) => a.t - b.t);
    }
    function show(r: var): void { lines = r.lines; plain = r.plain; state = r.lines.length ? "synced" : r.plain ? "plain" : "none"; index = -1; tick(); }
    function ask(url: string, done: var): void {
        const x = new XMLHttpRequest();
        x.onreadystatechange = () => { if (x.readyState !== XMLHttpRequest.DONE) return; let j = null; try { j = JSON.parse(x.responseText); } catch (e) {} done(x.status, j); };
        x.open("GET", url); x.send();
    }
    function load(): void {
        const k = key; _for = k; lines = []; plain = ""; index = -1;
        if (!k) { state = "idle"; return; }
        if (!o.online) { state = "off"; return; }
        if (_cache[k]) { show(_cache[k]); return; }
        state = "loading";
        const p = Media.player, title = encodeURIComponent(clean(p.trackTitle)), artist = encodeURIComponent((p.trackArtist || "").split(/, | & | feat/)[0]);
        const done = j => { const r = { lines: parse(j?.syncedLyrics ?? ""), plain: j?.plainLyrics ?? "" }; _cache[k] = r; if (_for === k) show(r); };
        const len = p.lengthSupported ? Math.round(p.length) : 0;
        ask(`${server}/api/get?track_name=${title}&artist_name=${artist}` + (len ? "&duration=" + len : ""), (st, j) => {
            if (_for !== k) return;
            if (st === 200 && j?.syncedLyrics) { done(j); return; }
            ask(`${server}/api/search?track_name=${title}&artist_name=${artist}`, (s2, list) => {
                if (_for !== k) return;
                if (s2 !== 200 || !Array.isArray(list)) { if (j && st === 200) done(j); else state = "error"; return; }
                const near = x => len ? Math.abs((x.duration ?? 0) - len) : 0;
                const best = list.filter(x => x.syncedLyrics && near(x) < 12).sort((a, b) => near(a) - near(b))[0];
                done(best ?? (st === 200 ? j : list[0]));
            });
        });
    }
    function tick(): void {
        if (!Media.player) return;
        pos = Media.player.position + o.offset;
        let i = -1, lo = 0, hi = lines.length - 1;
        while (lo <= hi) { const m = (lo + hi) >> 1; if (lines[m].t <= pos + 0.15) { i = m; lo = m + 1; } else hi = m - 1; }
        if (i !== index) index = i;
    }
    function seek(i: int): void { if (Media.player?.canSeek && lines[i]) { Media.player.position = Math.max(0, lines[i].t - o.offset + 0.05); tick(); } }
    readonly property bool wanted: watchers > 0
    onWantedChanged: if (wanted && _for !== key) later.restart(); else if (wanted) tick()
    onKeyChanged: if (wanted) later.restart(); else { lines = []; plain = ""; index = -1; _for = ""; state = "idle"; }
    readonly property bool allowed: o.online
    onAllowedChanged: if (wanted) later.restart()
    Timer { id: later; interval: 350; onTriggered: root.load() }
    Timer { interval: 120; repeat: true; running: root.wanted && root.synced && Media.playing; onTriggered: root.tick() }
}

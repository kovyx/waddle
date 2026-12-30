pragma Singleton
import QtQuick
import Quickshell
import qs.config
import "fuzzy.js" as F

Singleton {
    id: root
    readonly property var all: Array.from(DesktopEntries.applications.values).filter(e => !e.noDisplay && e.name)
    function boost(id: string): real {
        if (!Config.o.launcher.frecency) return 0;
        const u = Store.s.usage[id];
        if (!u) return 0;
        const days = (Date.now() - u.t) / 864e5;
        return Math.min(140, u.n * 8) * Math.pow(0.5, days / 14);
    }
    function search(q: string): var {
        const max = Config.o.launcher.maxResults, out = [];
        for (const e of all) {
            let s = q ? Math.max(F.words(q, e.name), F.words(q, e.genericName ?? "") * 0.7, ...Array.from(e.keywords ?? []).map(k => F.score(q, k) * 0.6), F.score(q, e.id) * 0.5) : 1;
            if (s <= 0 || (q && s < 30)) continue;
            out.push({ e, m: s, s: s + boost(e.id) });
        }
        // next to a clear hit, scattered-letter matches are only noise
        const best = out.reduce((a, x) => Math.max(a, x.m), 0);
        const keep = best >= 400 ? out.filter(x => x.m >= 200) : out;
        keep.sort((a, b) => b.s - a.s || a.e.name.localeCompare(b.e.name));
        return keep.slice(0, q ? max : 500).map(x => x.e);
    }
    function used(id: string): void {
        const u = Object.assign({}, Store.s.usage), old = u[id];
        u[id] = { n: (old ? old.n : 0) + 1, t: Date.now() };
        Store.s.usage = u;
    }
    function launch(e: var): void {
        used(e.id);
        if (e.runInTerminal) Quickshell.execDetached({ command: [Config.o.launcher.terminal, "-e", ...Array.from(e.command)], workingDirectory: e.workingDirectory || Config.home });
        else e.execute();
    }
    function find(appId: string): var { return appId ? DesktopEntries.byId(appId) ?? DesktopEntries.heuristicLookup(appId) : null; }
    function iconFor(appId: string): string { return find(appId)?.icon || appId || ""; }
}

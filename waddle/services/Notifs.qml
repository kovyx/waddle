pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Services.Notifications
import qs.config

Singleton {
    id: root
    readonly property var o: Config.o.notifications
    property var entries: []        // newest first
    property var popups: []
    readonly property int count: entries.length
    property int unread: 0
    readonly property bool dnd: Store.s.dnd
    property int _seq: 0
    signal arrived()
    // The island shows them one at a time; the ones you can answer keep their own window with a text box
    readonly property bool inIsland: Config.o.island.enabled && Config.o.island.notifications
    readonly property var stack: inIsland ? popups.filter(e => e.canReply) : popups

    // Same app together, the app with the newest message first
    readonly property var groups: {
        const by = new Map();
        for (const e of entries) { if (!by.has(e.app)) by.set(e.app, []); by.get(e.app).push(e); }
        return Array.from(by, ([app, items]) => ({ app, items }));
    }

    component Entry: QtObject {
        property int key
        property string app
        property string appIcon
        property string summary
        property string body
        property string image
        property int urgency: 1
        property double time
        property var n: null
        readonly property var actions: n ? Array.from(n.actions).filter(a => a.identifier !== "default" && a.text) : []
        readonly property bool critical: urgency === NotificationUrgency.Critical
        readonly property bool canReply: n?.hasInlineReply ?? false
    }
    Component { id: entryC; Entry {} }

    function setDnd(on: bool): void { Store.s.dnd = on; if (on) popups = popups.filter(e => e.critical); }
    function toggleDnd(): void { setDnd(!dnd); }
    function hide(e: var): void { popups = popups.filter(p => p !== e); }
    function hideAll(): void { popups = []; }
    function remove(e: var): void {
        hide(e);
        entries = entries.filter(x => x !== e);
        if (e.n) e.n.dismiss();
        e.destroy(1500);
        persist();
    }
    function removeApp(app: string): void { for (const e of entries.filter(x => x.app === app)) remove(e); }
    function clear(): void { const all = entries; popups = []; entries = []; for (const e of all) { if (e.n) e.n.dismiss(); e.destroy(1500); } unread = 0; persist(); }
    function mute(app: string): void { const l = Config.list(o.muted); if (!l.includes(app)) Config.set("notifications.muted", [...l, app]); }
    function activate(e: var): void {
        const d = e.n ? Array.from(e.n.actions).find(a => a.identifier === "default") : null;
        if (d) d.invoke();
        const keep = e.n?.resident ?? false;
        if (!keep) remove(e); else hide(e);
    }
    function act(e: var, a: var): void { const keep = e.n?.resident ?? false; a.invoke(); if (!keep) remove(e); }
    function reply(e: var, text: string): void { if (e.n && text) { e.n.sendInlineReply(text); remove(e); } }

    // Text comes from other programs: only light formatting gets through, no embedded images.
    function clean(b: string): string {
        return b.replace(/<img[^>]*>/gi, "").replace(/<(?!\/?(b|i|u|a|br)\b)[^>]*>/gi, "").trim().replace(/\n/g, "<br>");
    }
    function persist(): void {
        if (!o.keepHistory) { if (Store.s.history.length) Store.s.history = []; return; }
        Store.s.history = entries.slice(0, o.historySize).map(e => ({ app: e.app, appIcon: e.appIcon, summary: e.summary, body: e.body, urgency: e.urgency, time: e.time }));
    }
    function drop(entry: var): void { hide(entry); entries = entries.filter(x => x !== entry); entry.destroy(1500); persist(); }

    Component.onCompleted: {
        if (!o.keepHistory) return;
        entries = Config.list(Store.s.history).map(h => entryC.createObject(root, { key: ++_seq, app: h.app ?? "", appIcon: h.appIcon ?? "", summary: h.summary ?? "", body: h.body ?? "", urgency: h.urgency ?? 1, time: h.time ?? 0 }));
    }

    NotificationServer {
        id: server
        keepOnReload: true
        bodySupported: true
        bodyMarkupSupported: true
        bodyHyperlinksSupported: true
        actionsSupported: true
        imageSupported: true
        inlineReplySupported: true
        persistenceSupported: true
        onNotification: n => {
            n.tracked = true;
            const app = n.appName || "System";
            let e = null;
            if (n.lastGeneration) e = root.entries.find(x => !x.n && x.app === app && x.summary === n.summary && x.body === n.body) ?? null;
            const replaced = root.entries.find(x => x.n && x.n.id === n.id) ?? null;
            if (replaced && !e) e = replaced;
            const de = n.desktopEntry ? DesktopEntries.byId(n.desktopEntry) : null;
            const props = { app, appIcon: n.appIcon || de?.icon || DesktopEntries.heuristicLookup(app)?.icon || "", summary: n.summary, body: n.body, image: n.image, urgency: n.urgency, time: Date.now(), n };
            if (e) { if (n.lastGeneration) delete props.time; Object.assign(e, props); }
            else { props.key = ++root._seq; e = entryC.createObject(root, props); }
            const entry = e;
            n.closed.connect(reason => {
                if (entry.n !== n) return;
                entry.n = null; entry.image = "";
                root.hide(entry);
                if (reason === NotificationCloseReason.CloseRequested || !root.o.keepHistory) root.drop(entry);
            });
            root.entries = [entry, ...root.entries.filter(x => x !== entry)];
            const old = root.entries.slice(Math.max(10, root.o.historySize));
            for (const x of old) root.remove(x);
            root.persist();
            if (n.lastGeneration) return;
            if (Panels.current !== "notifications") root.unread++;
            root.arrived();
            const quiet = Config.list(root.o.muted).includes(app) || (root.dnd || (root.o.hideInFullscreen && Hypr.fullscreen)) && !(entry.critical && root.o.criticalBypass);
            if (quiet || Panels.current === "notifications") return;
            root.popups = [entry, ...root.popups.filter(p => p !== entry)].slice(0, Math.max(1, root.o.maxPopups));
        }
    }
}

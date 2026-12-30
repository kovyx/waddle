import QtQuick
import qs.config
import qs.services
// Sits on top of a surface while customise mode is on. Point at anything to see its outline, click to style it, drag to move it.
// It looks for these on the items below: skinId (has its own style), kind + look (a button, a slider…), sort (can be moved).
Loader {
    id: ld
    required property Item search
    property bool enabledPick: true
    readonly property bool pickerItem: true
    z: 1000
    anchors.fill: parent
    active: Custom.on && enabledPick
    sourceComponent: Item {
        id: pk
        property var hot: null
        property Item chosen: null
        property rect hotRect
        property rect blockRect
        property rect pickRect
        function rectOf(it: Item): rect { try { const a = it.mapToItem(pk, 0, 0), b = it.mapToItem(pk, it.width, it.height); return Qt.rect(a.x, a.y, b.x - a.x, b.y - a.y); } catch (e) { return Qt.rect(0, 0, 0, 0); } }
        // Deepest thing under the point that means something
        function dig(it: Item, x: real, y: real, r: var): bool {
            let got = false;
            if (it.skinId) { r.skin = it.skinId; r.item = it; r.kind = ""; r.piece = null; got = true; }
            if (it.look !== undefined && typeof it.kind === "string" && it.kind) { r.kind = it.kind; r.piece = it; got = true; }
            if (it.sort) { r.sorts = [...r.sorts, it]; got = true; }
            if (it.sortZone) { r.zone = it; got = true; }
            const kids = it.children;
            for (let i = kids.length - 1; i >= 0; i--) {
                const c = kids[i];
                if (!c || !c.visible || c.opacity < 0.05 || c.pickerItem) continue;
                const q = c.mapFromItem(it, x, y), inside = q.x >= 0 && q.y >= 0 && q.x <= c.width && q.y <= c.height;
                if (!inside && c.width > 0 && c.height > 0) continue;
                const s = Object.assign({}, r);
                if (dig(c, q.x, q.y, s)) { Object.assign(r, s); return true; }
            }
            return got;
        }
        function find(x: real, y: real): var { const p = ld.search.mapFromItem(pk, x, y), r = { skin: "", item: null, kind: "", piece: null, sorts: [], zone: null }; return dig(ld.search, p.x, p.y, r) ? r : null; }
        function seek(it: Item, id: string): Item { if (it.skinId === id) return it; const k = it.children; for (let i = 0; i < k.length; i++) { if (!k[i] || k[i].pickerItem || !k[i].visible) continue; const f = seek(k[i], id); if (f) return f; } return null; }
        function measure(): void {
            const it = hot ? hot.piece ?? hot.sorts[hot.sorts.length - 1] ?? hot.item : null;
            hotRect = it ? rectOf(it) : Qt.rect(0, 0, 0, 0);
            blockRect = hot && hot.sorts.length > 1 ? rectOf(hot.sorts[0]) : Qt.rect(0, 0, 0, 0);
            pickRect = chosen ? rectOf(chosen) : Qt.rect(0, 0, 0, 0);
        }
        Timer { interval: 60; repeat: true; running: true; property int n: 0; onTriggered: { if (n++ % 6 === 0) pk.chosen = pk.seek(ld.search, Custom.target); pk.measure(); } }

        MouseArea {
            id: ma
            anchors.fill: parent; hoverEnabled: true; acceptedButtons: Qt.LeftButton | Qt.RightButton
            cursorShape: held ? Qt.ClosedHandCursor : pk.hot?.sorts.length ? Qt.OpenHandCursor : Qt.PointingHandCursor
            property var held: null         // the sort item's own { path, id, group }
            property var from: null
            property real sx: 0
            property real sy: 0
            property double wait: 0
            function grabOn(it: Item, m: var): void {
                held = Object.assign({}, it.sort); const r = pk.rectOf(it); ghost.width = r.width; ghost.height = r.height; ghost.gx = m.x - r.x; ghost.gy = m.y - r.y;
                it.grabToImage(g => { ghost.source = g.url; });
            }
            onPressed: m => { sx = m.x; sy = m.y; from = pk.find(m.x, m.y); }
            onPositionChanged: m => {
                if (!pressed) { pk.hot = pk.find(m.x, m.y); pk.measure(); return; }
                if (!held) { const s = from?.sorts ?? []; if (s.length && Math.hypot(m.x - sx, m.y - sy) > 8) grabOn(s[s.length - 1], m); else return; }
                ghost.x = m.x - ghost.gx; ghost.y = m.y - ghost.gy;
                place(m.x, m.y);
            }
            function place(x: real, y: real): void {
                if (Date.now() < wait) return;
                const h = pk.find(x, y); if (!h) return;
                const t = h.sorts.filter(s => s.sort.group === held.group).pop();
                if (t) {
                    if (t.sort.id === held.id && t.sort.path === held.path) return;
                    const l = Config.list(Config.get(t.sort.path)), at = l.indexOf(t.sort.id), i = t.sort.path === held.path ? l.indexOf(held.id) : -1, r = pk.rectOf(t), flat = t.sort.across ?? false;
                    const after = flat || Math.abs(y - r.y - r.height / 2) < r.height * 0.3 && r.width < pk.width * 0.7 ? x > r.x + r.width / 2 : y > r.y + r.height / 2;
                    let to = at + (after ? 1 : 0); if (i >= 0 && i < to) to--;
                    if (to === i && t.sort.path === held.path) return;
                    Custom.move(held.path, held.id, t.sort.path, to); held = Object.assign({}, held, { path: t.sort.path });
                } else if (h.zone && h.zone.sortZone.group === held.group && h.zone.sortZone.path !== held.path) {
                    const p = h.zone.sortZone.path; Custom.move(held.path, held.id, p, Config.list(Config.get(p)).length); held = Object.assign({}, held, { path: p });
                } else return;
                wait = Date.now() + 160;
            }
            onReleased: m => {
                if (held) { held = null; ghost.source = ""; }
                else if (from) Custom.pick(m.button === Qt.RightButton && from.skin.includes("/") ? from.skin.slice(0, from.skin.lastIndexOf("/")) : from.skin, from.kind);
            }
            onCanceled: { held = null; ghost.source = ""; }
            onExited: if (!pressed) pk.hot = null
            onWheel: w => w.accepted = false
        }
        component Frame: Rectangle { property rect r; property color tone; x: r.x - 2; y: r.y - 2; width: r.width + 4; height: r.height + 4; visible: r.width > 3 && r.height > 3; color: "transparent"; radius: 7; border.color: tone; Behavior on x { Fade { duration: 90 } } Behavior on y { Fade { duration: 90 } } Behavior on width { Fade { duration: 90 } } Behavior on height { Fade { duration: 90 } } }
        // white under pink, so it shows on any background
        // and gone after a moment, or it would hide the edge being styled
        Item {
            anchors.fill: parent; opacity: picked.running ? 1 : 0; Behavior on opacity { Fade { duration: 400 } }
            Timer { id: picked; interval: 1600; running: true }
            Connections { target: Custom; function onTargetChanged() { pk.chosen = pk.seek(ld.search, Custom.target); pk.measure(); picked.restart(); } }
            Frame { r: pk.pickRect; tone: "#ffffff"; border.width: 3 }
            Frame { r: pk.pickRect; tone: "#ff2e7e"; border.width: 2 }
        }
        Frame { r: pk.blockRect; tone: "#80ff2e7e"; border.width: 1 }
        Frame { id: hf; r: pk.hotRect; tone: "#c0ff2e7e"; border.width: 1; color: "#16ff2e7e" }
        component Dot: Rectangle {
            id: dt
            property string icon
            signal tapped()
            width: 22; height: 22; radius: 11; color: dma.containsMouse ? "#ff5c9b" : "#ff2e7e"; border.width: 1; border.color: "#ffffff"
            Icon { anchors.centerIn: parent; icon: dt.icon; font.pixelSize: 15; color: "#ffffff" }
            MouseArea { id: dma; anchors.fill: parent; hoverEnabled: true; cursorShape: Qt.PointingHandCursor; onClicked: dt.tapped() }
        }
        readonly property var last: hot && !ma.held ? hot.sorts[hot.sorts.length - 1] ?? null : null
        Dot { visible: !!pk.last; icon: "close"; x: Math.min(pk.width - 22, hf.x + hf.width - 13); y: Math.max(0, hf.y - 9); onTapped: { const s = pk.last.sort; pk.hot = null; Custom.drop(s.path, s.id); } }
        Dot { visible: !!pk.last?.sort.steps; icon: "width"; x: Math.min(pk.width - 22, hf.x + hf.width - 13); y: hf.y + hf.height - 13; onTapped: { const s = pk.last.sort, i = s.steps.findIndex(v => Math.abs(v - s.size) < 0.01); Custom.resize(s.key, s.steps[(i + 1) % s.steps.length]); } }
        // A block that is full of movable things needs something to hold on to
        Dot {
            id: grip
            visible: !!pk.hot && !ma.held && pk.hot.sorts.length > 1; icon: "drag_indicator"; x: Math.max(0, pk.blockRect.x - 9); y: pk.blockRect.y + pk.blockRect.height / 2 - 11
            MouseArea {
                anchors.fill: parent; cursorShape: Qt.OpenHandCursor; preventStealing: true
                property Item it: null
                onPressed: m => { it = pk.hot.sorts[0]; const p = mapToItem(pk, m.x, m.y); ma.grabOn(it, p); }
                onPositionChanged: m => { if (!ma.held) return; const p = mapToItem(pk, m.x, m.y); ghost.x = p.x - ghost.gx; ghost.y = p.y - ghost.gy; ma.place(p.x, p.y); }
                onReleased: { ma.held = null; ghost.source = ""; }
            }
        }
        Rectangle {
            visible: !!pk.hot && !ma.held && !pk.hot.sorts.length || !!pk.hot?.piece; width: lb.implicitWidth + 14; height: 20; radius: 6; color: "#ff2e7e"
            x: Math.max(2, Math.min(pk.width - width - 2, hf.x)); y: hf.y > 22 ? hf.y - 22 : hf.y + 3
            Text { id: lb; anchors.centerIn: parent; color: "#ffffff"; font.pixelSize: 11; font.bold: true; font.family: "Inter"; text: !pk.hot ? "" : pk.hot.piece ? Custom.kinds.find(k => k.id === pk.hot.kind)?.name ?? "" : Custom.title(pk.hot.skin) }
        }
        Image { id: ghost; property real gx: 0; property real gy: 0; visible: ma.held !== null; opacity: 0.85; scale: 1.05; rotation: Motion.moves ? 2 : 0 }
    }
}

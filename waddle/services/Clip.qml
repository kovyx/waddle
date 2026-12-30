pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

// Clipboard history through cliphist
Singleton {
    id: root
    property bool available: false
    property var items: []          // { id, text, image }
    readonly property string thumbs: Quickshell.cachePath("clip")
    function refresh(): void { if (available) lister.running = true; }
    function copy(it: var): void { Quickshell.execDetached(["sh", "-c", 'printf "%s\\t" "$1" | cliphist decode | wl-copy', "waddle", it.id]); }
    function remove(it: var): void { items = items.filter(x => x !== it); Quickshell.execDetached(["sh", "-c", 'printf "%s\\t" "$1" | cliphist delete', "waddle", it.id]); }
    function wipe(): void { items = []; Quickshell.execDetached(["sh", "-c", 'cliphist wipe; rm -rf -- "$1"', "waddle", thumbs]); }
    function thumb(it: var, done: var): void { const p = thumbC.createObject(root, { done, out: thumbs + "/" + it.id + ".png", idv: it.id }); p.running = true; }
    Component {
        id: thumbC
        Process {
            property var done
            property string out
            property string idv
            command: ["sh", "-c", 'mkdir -p "$(dirname "$2")"; [ -s "$2" ] || printf "%s\\t" "$1" | cliphist decode > "$2"', "waddle", idv, out]
            onExited: { try { if (done) done("file://" + out); } catch (e) {} destroy(); }
        }
    }
    Process {
        running: true
        command: ["sh", "-c", "command -v cliphist >/dev/null && command -v wl-paste >/dev/null"]
        onExited: c => { root.available = c === 0; root.refresh(); }
    }
    Process {
        id: lister
        command: ["cliphist", "-preview-width", "180", "list"]
        stdout: StdioCollector {
            onStreamFinished: root.items = text.split("\n").filter(l => l).slice(0, Config.o.launcher.clipboardItems).map(l => {
                const i = l.indexOf("\t"), t = l.slice(i + 1);
                return { id: l.slice(0, i), text: t, image: /^\[\[ binary data .*(png|jpe?g|webp|bmp|gif)/.test(t) };
            })
        }
    }
    readonly property bool watching: available && Hypr.present && Config.o.launcher.clipboardHistory
    Process { running: root.watching; command: ["wl-paste", "--type", "text", "--watch", "cliphist", "store"] }
    Process { running: root.watching; command: ["wl-paste", "--type", "image", "--watch", "cliphist", "store"] }
}

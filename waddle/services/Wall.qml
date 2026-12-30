pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import qs.config

Singleton {
    id: root
    readonly property var o: Config.o.wallpaper
    readonly property string builtin: Quickshell.shellPath("assets/plum-blossom.jpg")
    readonly property var extra: [Quickshell.shellPath("assets/rainy-city.png")]
    function pathFor(name: string): string { return Config.expand((o.perScreen ?? {})[name] || o.path || builtin); }
    function set(path: string, screen: string): void {
        if (screen) { const m = Object.assign({}, o.perScreen); m[screen] = path; Config.set("wallpaper.perScreen", m); }
        else { Config.set("wallpaper.perScreen", ({})); Config.set("wallpaper.path", path); }
    }
    property var files: []
    property bool scanned: false
    function scan(): void { finder.running = true; }
    Process {
        id: finder
        command: ["sh", "-c", 'find -L "$1" -maxdepth 3 -type f \\( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" -o -iname "*.mp4" -o -iname "*.webm" -o -iname "*.mkv" -o -iname "*.mov" -o -iname "*.gif" \\) 2>/dev/null | sort | head -600', "waddle", Config.expand(Config.o.wallpaper.folder)]
        stdout: StdioCollector { onStreamFinished: { root.files = [root.builtin, ...root.extra, ...root.lives.map(l => l.id), ...text.split("\n").filter(l => l)]; root.scanned = true; } }
    }
    function random(): void { pick.running = true; }
    Process {
        id: pick
        command: ["sh", "-c", 'find -L "$1" -maxdepth 2 -type f \\( -iname "*.jpg" -o -iname "*.jpeg" -o -iname "*.png" -o -iname "*.webp" \\) ! -path "$2" | shuf -n1', "waddle", Config.expand(root.o.folder), root.main]
        stdout: StdioCollector { onStreamFinished: if (text.trim()) root.set(text.trim(), "") }
    }
    // moving wallpapers: "live:waves" is drawn by the graphics card, .mp4 and friends are played
    readonly property var lives: [{ id: "live:aurora", name: "Aurora" }, { id: "live:waves", name: "Silk waves" }, { id: "live:nebula", name: "Nebula" }, { id: "live:sunset", name: "Endless sunset" }, { id: "live:warp", name: "Warp speed" }, { id: "live:matrix", name: "Matrix" }, { id: "live:lava", name: "Lava lamp" }]
    function isLive(p: string): bool { return p.startsWith("live:"); }
    function isVideo(p: string): bool { return /\.(mp4|webm|mkv|mov|gif)$/i.test(p); }
    function nameOf(p: string): string { return lives.find(l => l.id === p)?.name ?? p.split("/").pop(); }
    property var stills: ({})
    // a picture that stands in for a moving wallpaper: lock screen, previews and the colours use it
    function still(p: string): string { return isLive(p) ? Quickshell.shellPath("assets/fx/" + p.slice(5) + ".jpg") : isVideo(p) ? stills[p] ?? "" : p; }
    readonly property string mainStill: still(main)
    readonly property var videos: [...new Set([main, ...Object.values(o.perScreen ?? {}).map(p => Config.expand(p))])].filter(p => isVideo(p))
    readonly property string need: videos.find(p => !stills[p]) ?? ""
    onNeedChanged: if (need) shoot.running = true
    Process {
        id: shoot
        property string of: root.need
        command: ["sh", "-c", 'd=$2/stills; mkdir -p "$d"; f=$d/$(printf %s "$1" | md5sum | cut -c1-16).jpg; [ -s "$f" ] || ffmpeg -loglevel quiet -y -ss 1 -i "$1" -frames:v 1 -q:v 3 "$f" || ffmpeg -loglevel quiet -y -i "$1" -frames:v 1 -q:v 3 "$f"; echo "$1"; echo "$f"', "waddle", root.need, Quickshell.cachePath("")]
        stdout: StdioCollector { onStreamFinished: { const l = text.split("\n"); if (l[1]) { const s = Object.assign({}, root.stills); s[l[0]] = l[1]; root.stills = s; } } }
    }
    readonly property string main: pathFor(Quickshell.screens[0]?.name ?? "")
    onMainStillChanged: if (mainStill) Theme.wallpaperFile = mainStill
    Component.onCompleted: if (mainStill) Theme.wallpaperFile = mainStill
}

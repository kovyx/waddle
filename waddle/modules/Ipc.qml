import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.config
import qs.services
// Every panel can be reached two ways: Hyprland global shortcuts (waddle:launcher) and `waddle ipc ...`
Scope {
    id: root
    component Key: GlobalShortcut { appid: "waddle" }
    LazyLoader {
        active: Hypr.present
        Scope {
            Key { name: "launcher"; description: "App launcher"; onPressed: Panels.toggle("launcher") }
            // Hyprland reports a tapped modifier as "released" only
            Key { name: "tap"; description: "App launcher (modifier tap)"; onReleased: Panels.toggle("launcher") }
            Key { name: "clipboard"; description: "Clipboard history"; onPressed: Panels.toggle("launcher", -1, null, ";") }
            Key { name: "emoji"; description: "Emoji"; onPressed: Panels.toggle("launcher", -1, null, ":") }
            Key { name: "controls"; description: "Control centre"; onPressed: Panels.toggle("controls", -1, null, "") }
            Key { name: "notifications"; description: "Notifications"; onPressed: Panels.toggle("notifications") }
            Key { name: "calendar"; description: "Calendar"; onPressed: Panels.toggle("calendar") }
            Key { name: "media"; description: "Media player"; onPressed: Panels.toggle("media") }
            Key { name: "overview"; description: "Workspace overview"; onPressed: Panels.toggle("overview") }
            Key { name: "wallpaper"; description: "Wallpaper picker"; onPressed: Panels.toggle("wallpaper") }
            Key { name: "session"; description: "Power menu"; onPressed: Panels.toggle("session") }
            Key { name: "screenshot"; description: "Screenshot"; onPressed: Panels.toggle("screenshot") }
            Key { name: "keys"; description: "Shortcut list"; onPressed: Panels.toggle("keys") }
            Key { name: "settings"; description: "Settings"; onPressed: Panels.settings("") }
            Key { name: "lock"; description: "Lock the screen"; onPressed: Lock.lock() }
            Key { name: "dash"; description: "Dashboard"; onPressed: Panels.toggle("dash") }
            Key { name: "notes"; description: "Notes and to-do"; onPressed: Panels.toggle("dash", -1, null, "notes") }
            Key { name: "tasks"; description: "Task manager"; onPressed: Panels.toggle("dash", -1, null, "system") }
            Key { name: "lyrics"; description: "Lyrics"; onPressed: Panels.toggle("lyrics") }
            Key { name: "arcade"; description: "Arcade"; onPressed: Panels.toggle("arcade") }
            Key { name: "radial"; description: "Radial menu"; onPressed: Panels.toggle("radial") }
            Key { name: "draw"; description: "Draw on the screen"; onPressed: Panels.toggle("draw") }
            Key { name: "files"; description: "Find files"; onPressed: Panels.toggle("launcher", -1, null, "~") }
            Key { name: "widgets"; description: "Edit desktop widgets"; onPressed: { Config.set("widgets.enabled", true); Modes.editDesk = !Modes.editDesk; } }
            Key { name: "customise"; description: "Customise everything"; onPressed: Custom.toggle() }
            Key { name: "ocr"; description: "Copy text from the screen"; onPressed: Shot.ocr() }
            Key { name: "game"; description: "Game mode"; onPressed: Modes.setGame(!Modes.game) }
            Key { name: "saver"; description: "Screensaver"; onPressed: Modes.saver = true }
            Key { name: "zoomin"; description: "Zoom in"; onPressed: Modes.zoomBy(0.5) }
            Key { name: "zoomout"; description: "Zoom out"; onPressed: Modes.zoomBy(-0.5) }
            Key { name: "switch"; description: "Switch windows"; onPressed: Panels.current === "switcher" ? Modes.switchStep(1) : Panels.open("switcher") }
            Key { name: "switchback"; description: "Switch windows, backwards"; onPressed: Panels.current === "switcher" ? Modes.switchStep(-1) : Panels.open("switcher") }
            Key { name: "switchdone"; description: "Alt was let go"; onReleased: if (Panels.current === "switcher") Modes.switchDone() }
            Key { name: "lockkeys"; description: "Caps/Num Lock was pressed"; onPressed: Hypr.refreshKeyboard() }
        }
    }
    IpcHandler {
        target: "panel"
        function toggle(name: string): string { return root.check(name) || (Panels.toggle(name), "ok"); }
        function open(name: string): string { return root.check(name) || (Panels.open(name), "ok"); }
        function openWith(name: string, arg: string): string { return root.check(name) || (Panels.open(name, -1, null, arg), "ok"); }
        function close(): void { Panels.close(); }
        function current(): string { return Panels.current; }
        function list(): string { return Panels.names.join("\n"); }
    }
    function check(name: string): string { return Panels.names.includes(name) ? "" : "no such panel, try: " + Panels.names.join(", "); }
    IpcHandler {
        target: "settings"
        function open(page: string): void { Panels.settings(page); }
        function close(): void { Panels.settingsOpen = false; }
        function get(path: string): string { try { return JSON.stringify(Config.get(path)); } catch (e) { return "no such setting"; } }
        function set(path: string, value: string): string {
            let v; try { v = JSON.parse(value); } catch (e) { v = value; }
            let old; try { old = Config.def(path); } catch (e) {}
            if (old === undefined) return "no such setting";
            if (typeof old !== typeof v || Array.isArray(old) !== Array.isArray(v)) return "wrong type, expected something like " + JSON.stringify(old);
            Config.set(path, v); return "ok";
        }
        function reset(path: string): string { try { if (path.includes(".")) Config.reset(path); else Config.resetSection(path); return "ok"; } catch (e) { return "no such setting"; } }
        function resetAll(): void { Config.resetAll(); }
        function exportAll(): string { return Config.exportText(); }
        function importAll(json: string): string { const n = Config.importText(json); return n < 0 ? "not valid settings" : n + " settings read"; }
    }
    IpcHandler {
        target: "custom"
        function start(what: string): string { if (what && !Custom.surfaces.some(s => s.id === what.split("/")[0])) return "no such surface, try: " + Custom.surfaces.map(s => s.id).join(", "); Custom.start(what); return "ok"; }
        function done(): void { Custom.stop(); }
        function toggle(): void { Custom.toggle(); }
        function undo(): void { Custom.undo(); }
        function redo(): void { Custom.redo(); }
        function set(what: string, key: string, value: string): string { let v; try { v = JSON.parse(value); } catch (e) { v = value; } Custom.write(what, key, value === "" ? undefined : v); return "ok"; }
        function ready(what: string, name: string): string { const r = Custom.ready.find(x => x.name.toLowerCase() === name.toLowerCase()); if (!r) return "no such style, try: " + Custom.ready.map(x => x.name).join(", "); const t = Custom.target; Custom.target = what; Custom.merge(r.set, true); Custom.target = t; return "ok"; }
        function get(): string { return JSON.stringify(Skins.styles); }
    }
    IpcHandler {
        target: "lock"
        function lock(): void { Lock.lock(); }
        function unlock(): void { Lock.unlock(); }
        function state(): string { return Lock.locked ? (Lock.secure ? "locked" : "locking") : "unlocked"; }
    }
    IpcHandler {
        target: "do"
        function run(id: string): string { const a = Actions.get(id); if (!a) return "no such action, try: " + Actions.all.map(x => x.id).join(", "); a.run(); return "ok"; }
        function dnd(on: bool): void { Notifs.setDnd(on); }
        function volume(delta: int): void { Audio.step(delta); }
        function mute(): void { Audio.toggleMute(); }
        function mic(): void { Audio.toggleMic(); }
        function brightness(delta: int): void { Brightness.step(delta); }
        function media(what: string): void { if (what === "next") Media.next(); else if (what === "prev") Media.prev(); else Media.toggle(); }
        function wallpaper(path: string): void { Wall.set(path, ""); }
    }
}

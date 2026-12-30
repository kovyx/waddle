pragma Singleton
import QtQuick
import Quickshell
import qs.config

// Things Waddle can do by name: the launcher's "/" mode and the control centre both use this list
Singleton {
    readonly property var all: [
        { id: "lock", short: "Lock", name: "Lock screen", icon: "lock", words: "secure away", run: () => Lock.lock() },
        { id: "session", short: "Power", name: "Power menu", icon: "power_settings_new", words: "shutdown reboot logout suspend", run: () => Panels.open("session") },
        { id: "settings", short: "Settings", name: "Waddle settings", icon: "settings", words: "preferences config options", run: () => Panels.settings("") },
        { id: "customise", short: "Customise", name: Custom.on ? "Done customising" : "Customise everything", icon: "brush", words: "edit style look theme design layout colours change", run: () => Custom.on ? Custom.stop() : Custom.start("") },
        { id: "wallpaper", short: "Wallpaper", name: "Change wallpaper", icon: "wallpaper", words: "background picture", run: () => Panels.open("wallpaper") },
        { id: "shuffle", short: "Shuffle", name: "Random wallpaper", icon: "shuffle", words: "background surprise", run: () => Wall.random() },
        { id: "dark", short: "Dark mode", name: Theme.dark ? "Light mode" : "Dark mode", icon: "contrast", words: "theme night day dark light", run: () => Config.set("appearance.mode", Theme.dark ? "light" : "dark") },
        { id: "dnd", short: "Quiet", name: Notifs.dnd ? "Turn notifications back on" : "Do not disturb", icon: "do_not_disturb_on", words: "dnd quiet silence notifications", run: () => Notifs.toggleDnd() },
        { id: "night", short: "Night light", name: "Toggle night light", icon: "nightlight", words: "blue warm hyprsunset", run: () => Night.toggle() },
        { id: "caffeine", short: "Stay awake", name: Idle.caffeine ? "Let the screen sleep" : "Keep the screen awake", icon: "coffee", words: "caffeine idle inhibit", run: () => Idle.toggleCaffeine() },
        { id: "shot", short: "Screenshot", name: "Screenshot an area", icon: "screenshot_region", words: "capture grab", run: () => Panels.open("screenshot") },
        { id: "record", short: "Record", name: Shot.recording ? "Stop recording" : "Record the screen", icon: "videocam", words: "video capture", run: () => Shot.record("", Hypr.focusedScreen?.name ?? "") },
        { id: "pick", short: "Pick colour", name: "Pick a colour", icon: "colorize", words: "color eyedropper hyprpicker", run: () => Shot.pick() },
        { id: "overview", short: "Overview", name: "Window overview", icon: "overview_key", words: "workspaces expose", run: () => Panels.open("overview") },
        { id: "dock", short: "Dock", name: Config.o.dock.enabled ? "Remove the dock" : "Bring back the dock", icon: "dock_to_bottom", words: "hide show taskbar", run: () => {
            const on = !Config.o.dock.enabled;
            Config.set("dock.enabled", on);
            if (!on) Quickshell.execDetached(["notify-send", "-a", "Waddle", "Dock removed", "Get it back in Settings > Dock"]);
        } },
        { id: "clearnotifs", short: "Clear", name: "Clear notifications", icon: "clear_all", words: "dismiss", run: () => Notifs.clear() },
        { id: "wifi", short: "Wi-Fi", name: Net.wifiOn ? "Turn Wi-Fi off" : "Turn Wi-Fi on", icon: "wifi", words: "network internet", run: () => Net.setWifi(!Net.wifiOn) },
        { id: "bluetooth", short: "Bluetooth", name: Bt.on ? "Turn Bluetooth off" : "Turn Bluetooth on", icon: "bluetooth", words: "", run: () => Bt.toggle() },
        { id: "keys", short: "Shortcuts", name: "Keyboard shortcuts", icon: "keyboard", words: "help keybinds cheat sheet", run: () => Panels.open("keys") },
        { id: "dash", name: "Dashboard", icon: "dashboard", words: "home overview", run: () => Panels.open("dash") },
        { id: "notes", name: "Notes and to-do", short: "Notes", icon: "checklist", words: "task list sticky", run: () => Panels.open("dash", -1, null, "notes") },
        { id: "timers", name: "Timers and alarms", short: "Timers", icon: "timer", words: "pomodoro stopwatch alarm countdown", run: () => Panels.open("dash", -1, null, "time") },
        { id: "weather", name: "Weather", icon: "partly_cloudy_day", words: "forecast rain sun", run: () => Panels.open("dash", -1, null, "weather") },
        { id: "tasks", name: "Task manager", short: "Tasks", icon: "monitoring", words: "process kill cpu memory system", run: () => Panels.open("dash", -1, null, "system") },
        { id: "usage", name: "Screen time", icon: "hourglass", words: "usage apps", run: () => Panels.open("dash", -1, null, "usage") },
        { id: "trophies", name: "Trophies", icon: "trophy", words: "achievements", run: () => Panels.open("dash", -1, null, "trophies") },
        { id: "lyrics", name: "Lyrics", icon: "lyrics", words: "karaoke song words sing", run: () => Panels.open("lyrics") },
        { id: "music", name: "Music player", short: "Music", icon: "music_note", words: "media song", run: () => Panels.open("media") },
        { id: "launcher", name: "Apps and search", short: "Apps", icon: "apps", words: "launcher", run: () => Panels.open("launcher") },
        { id: "controls", name: "Control centre", short: "Controls", icon: "tune", words: "quick settings", run: () => Panels.open("controls") },
        { id: "arcade", name: "Arcade", icon: "sports_esports", words: "games play snake 2048 flappy mines", run: () => Panels.open("arcade") },
        { id: "radial", name: "Radial menu", short: "Pie", icon: "donut_large", words: "pie", run: () => Panels.open("radial") },
        { id: "switch", short: "Windows", name: "Switch windows", icon: "select_window", words: "alt tab", run: () => Panels.open("switcher") },
        { id: "draw", name: "Draw on the screen", short: "Draw", icon: "draw", words: "annotate pen scribble", run: () => Panels.open("draw") },
        { id: "ocr", name: "Copy text from the screen", short: "Read text", icon: "document_scanner", words: "ocr tesseract scan", run: () => Shot.ocr() },
        { id: "saver", name: "Screensaver", icon: "auto_awesome_motion", words: "idle dvd warp matrix", run: () => Modes.saver = true },
        { id: "party", name: Modes.party ? "Stop the party" : "Party mode", short: "Party", icon: "celebration", words: "rainbow rgb disco", run: () => Modes.party = !Modes.party },
        { id: "focus", name: Modes.focus ? "Leave focus mode" : "Focus mode", short: "Focus", icon: "self_improvement", words: "quiet work dnd concentrate", run: () => Modes.setFocus(!Modes.focus) },
        { id: "game", name: Modes.game ? "Leave game mode" : "Game mode", short: "Game mode", icon: "swords", words: "performance fps no effects", run: () => Modes.setGame(!Modes.game) },
        { id: "looks", name: "Looks", icon: "styler", words: "theme style skin", run: () => Panels.settings("looks") },
        { id: "widgets", name: Modes.editDesk ? "Done with widgets" : "Edit desktop widgets", short: "Widgets", icon: "widgets", words: "desktop place move", run: () => { if (Modes.editDesk) { Modes.editDesk = false; return; } Config.set("widgets.enabled", true); Modes.editDesk = true; } },
        { id: "tux", name: Config.o.pet.enabled ? "Send Tux away" : "Call Tux", short: "Tux", icon: "pets", words: "penguin pet", run: () => Config.set("pet.enabled", !Config.o.pet.enabled) },
        { id: "filter", name: "Next screen filter", short: "Filter", icon: "filter_b_and_w", words: "crt mono sepia shader", run: () => { const l = Modes.filters, i = l.findIndex(f => f.v === Modes.filter); Modes.setFilter(l[(i + 1) % l.length].v); } },
        { id: "nofilter", name: "Remove the screen filter", short: "No filter", icon: "block", words: "reset normal", run: () => Modes.setFilter("") },
        { id: "zoomin", name: "Zoom in", icon: "zoom_in", words: "magnifier bigger", run: () => Modes.zoomBy(0.5) },
        { id: "zoomout", name: "Zoom out", icon: "zoom_out", words: "magnifier smaller", run: () => Modes.zoomBy(-0.5) },
        { id: "suspend", name: "Suspend", icon: "bedtime", words: "sleep", run: () => Power.act("suspend") },
        { id: "reload", short: "Reload", name: "Reload Waddle", icon: "refresh", words: "restart shell", run: () => Quickshell.reload(false) }
    ]
    function get(id: string): var { return all.find(a => a.id === id) ?? null; }
}

pragma Singleton
import QtQuick
import Quickshell
import qs.services
// All bar items: id, file, name for the settings app
Singleton {
    readonly property var all: [
        { id: "tux", file: "TuxItem", name: "Tux (launcher)", icon: "apps" },
        { id: "workspaces", file: "Workspaces", name: "Workspaces", icon: "grid_view" },
        { id: "title", file: "Title", name: "Window title", icon: "title" },
        { id: "clock", file: "ClockItem", name: "Clock", icon: "schedule" },
        { id: "media", file: "MediaItem", name: "Media", icon: "music_note" },
        { id: "privacy", file: "Privacy", name: "Mic in use and recording", icon: "mic" },
        { id: "tray", file: "Tray", name: "System tray", icon: "expand_circle_down" },
        { id: "resources", file: "Resources", name: "CPU and memory", icon: "memory" },
        { id: "layout", file: "LayoutItem", name: "Keyboard layout", icon: "keyboard" },
        { id: "network", file: "Network", name: "Network", icon: "wifi" },
        { id: "bluetooth", file: "BtItem", name: "Bluetooth", icon: "bluetooth" },
        { id: "volume", file: "Volume", name: "Volume", icon: "volume_up" },
        { id: "brightness", file: "Bright", name: "Brightness", icon: "brightness_medium" },
        { id: "battery", file: "Battery", name: "Battery", icon: "battery_full" },
        { id: "notifications", file: "Bell", name: "Notifications", icon: "notifications" },
        { id: "controls", file: "ControlsItem", name: "Control centre", icon: "tune" },
        { id: "updates", file: "Updates", name: "Pacman updates", icon: "deployed_code_update" },
        { id: "wallpaper", file: "WallItem", name: "Wallpaper picker", icon: "wallpaper" },
        { id: "screenshot", file: "ShotItem", name: "Screenshot", icon: "screenshot_region" },
        { id: "power", file: "PowerItem", name: "Power menu", icon: "power_settings_new" }
        ,{ id: "dash", file: "DashItem", name: "Dashboard", icon: "dashboard" },
        { id: "weather", file: "WeatherItem", name: "Weather", icon: "partly_cloudy_day" },
        { id: "timer", file: "TimerItem", name: "Running timer", icon: "timer" },
        { id: "lyrics", file: "LyricsItem", name: "Lyrics line", icon: "lyrics" },
        { id: "viz", file: "VizItem", name: "Visualizer", icon: "graphic_eq" },
        { id: "todo", file: "TodoItem", name: "To-do", icon: "checklist" },
        { id: "speed", file: "SpeedItem", name: "Network speed", icon: "swap_vert" },
        { id: "uptime", file: "UptimeItem", name: "Uptime", icon: "avg_pace" },
        { id: "zone", file: "ZoneItem", name: "Other time zone", icon: "public" },
        { id: "arcade", file: "ArcadeItem", name: "Arcade", icon: "sports_esports" }
    ]
    Component.onCompleted: { const m = {}; for (const i of all) m[i.id] = i.name; Custom.barNames = m; }
    function get(id: string): var { return all.find(x => x.id === id) ?? null; }
    function has(id: string): bool { return !!get(id); }
    function file(id: string): string { return get(id)?.file ?? ""; }
}

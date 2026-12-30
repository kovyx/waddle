pragma Singleton
import QtQuick
import Quickshell
// What the Corners page shows. Every id is a setting in the "corners" section; `big` ones stop at 60 px.
Singleton {
    readonly property var groups: [
        { title: "Bar", items: [
            { id: "bar", name: "Bar", desc: "The strip, or each island", big: true },
            { id: "island", name: "Living island", desc: "While it is small", big: false },
            { id: "barItem", name: "Buttons on the bar", desc: "Behind the one you point at or have open", big: false },
            { id: "gauge", name: "CPU, memory and battery rings", desc: "They can be square too", big: false },
            { id: "workspace", name: "Current workspace", desc: "The coloured pill", big: false },
            { id: "workspaceDot", name: "Workspace dots", desc: "", big: false },
            { id: "special", name: "Scratchpad marker", desc: "", big: false },
            { id: "battery", name: "Battery", desc: "", big: false },
            { id: "privacy", name: "Mic and recording badge", desc: "", big: false },
            { id: "trayIcon", name: "Tray icon highlight", desc: "", big: false },
            { id: "barArt", name: "Album art in the bar", desc: "", big: false },
            { id: "tooltip", name: "Tooltips", desc: "", big: false }
        ] },
        { title: "Dock", items: [
            { id: "dock", name: "Dock", desc: "", big: true },
            { id: "dockDot", name: "Dots under open apps", desc: "", big: false },
            { id: "dockMenu", name: "Dock menu", desc: "", big: false }
        ] },
        { title: "Panels", items: [
            { id: "panel", name: "All panels", desc: "Used by every panel below that is on auto", big: true },
            { id: "launcher", name: "Launcher", desc: "", big: true },
            { id: "controls", name: "Control centre", desc: "", big: true },
            { id: "notifications", name: "Notification centre", desc: "", big: true },
            { id: "calendar", name: "Calendar", desc: "", big: true },
            { id: "media", name: "Media player", desc: "", big: true },
            { id: "wallpaper", name: "Wallpaper picker", desc: "", big: true },
            { id: "keys", name: "Shortcut list", desc: "", big: true },
            { id: "welcome", name: "Welcome screen", desc: "", big: true },
            { id: "dash", name: "Dashboard", desc: "", big: true },
            { id: "arcade", name: "Arcade", desc: "", big: true },
            { id: "widget", name: "Desktop widgets", desc: "", big: true },
            { id: "menu", name: "Tray and desktop menus", desc: "", big: false }
        ] },
        { title: "Controls", items: [
            { id: "button", name: "Buttons", desc: "", big: false },
            { id: "iconButton", name: "Icon buttons", desc: "", big: false },
            { id: "playButton", name: "Play button", desc: "", big: false },
            { id: "toggle", name: "Switches", desc: "", big: false },
            { id: "toggleKnob", name: "Knob of a switch", desc: "", big: false },
            { id: "slider", name: "Thin sliders", desc: "", big: false },
            { id: "sliderKnob", name: "Knob of a slider", desc: "", big: false },
            { id: "sliderThick", name: "Volume and brightness bars", desc: "", big: false },
            { id: "segments", name: "Choice bars", desc: "Like Dark | Light", big: false },
            { id: "field", name: "Text fields", desc: "", big: false },
            { id: "tile", name: "Quick tiles", desc: "Wi-Fi, Bluetooth and friends", big: false },
            { id: "tileArrow", name: "Arrow on a quick tile", desc: "", big: false },
            { id: "card", name: "Boxes", desc: "Groups in settings, the media box", big: false },
            { id: "row", name: "List rows", desc: "Networks, devices, menu lines", big: false },
            { id: "scrollbar", name: "Scrollbars", desc: "", big: false }
        ] },
        { title: "Launcher and lists", items: [
            { id: "chip", name: "Mode chips", desc: "", big: false },
            { id: "selection", name: "Selected result", desc: "", big: false },
            { id: "glyph", name: "Icon boxes", desc: "", big: false },
            { id: "emoji", name: "Selected emoji", desc: "", big: false },
            { id: "letterIcon", name: "Letter icons", desc: "For apps without an icon", big: false },
            { id: "keycap", name: "Key caps", desc: "", big: false },
            { id: "day", name: "Days in the calendar", desc: "", big: false }
        ] },
        { title: "Notifications and on-screen display", items: [
            { id: "popup", name: "Notification popups", desc: "", big: true },
            { id: "notifCard", name: "Notifications in the centre", desc: "", big: false },
            { id: "notifPicture", name: "Pictures in notifications", desc: "", big: false },
            { id: "osd", name: "Volume and brightness display", desc: "", big: false },
            { id: "osdBar", name: "Bar inside it", desc: "", big: false }
        ] },
        { title: "Pictures and details", items: [
            { id: "albumArt", name: "Album art", desc: "", big: false },
            { id: "wallThumb", name: "Wallpaper previews", desc: "", big: false },
            { id: "swatch", name: "Colour samples", desc: "", big: false },
            { id: "marks", name: "Tiny marks", desc: "Stripes, alert dots, time-left lines, music bars", big: false }
        ] },
        { title: "Windows and full-screen views", items: [
            { id: "window", name: "App windows", desc: "Needs System > Match windows to Waddle", big: true },
            { id: "workspaceTile", name: "Workspaces in the overview", desc: "", big: false },
            { id: "windowPreview", name: "Windows in the overview", desc: "", big: false },
            { id: "overviewSearch", name: "Search box in the overview", desc: "", big: false },
            { id: "sessionTile", name: "Power menu buttons", desc: "", big: true },
            { id: "shotBar", name: "Screenshot toolbar", desc: "", big: true },
            { id: "lockField", name: "Password field", desc: "", big: false },
            { id: "lockMedia", name: "Media on the lock screen", desc: "", big: true },
            { id: "dialog", name: "Password dialog", desc: "", big: true },
            { id: "dialogIcon", name: "Icon in that dialog", desc: "", big: false }
        ] }
    ]
    readonly property var ids: groups.reduce((a, g) => a.concat(g.items), [])
    function all(v: int): void { for (const i of ids) Config.set("corners." + i.id, i.big ? Math.min(v, 60) : v); }
}

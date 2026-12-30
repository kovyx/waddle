pragma Singleton
import QtQuick
import Quickshell
import qs.services
// Desktop widgets: file, name and their styles
Singleton {
    readonly property var all: [
        { t: "clock", file: "WClock", name: "Clock", icon: "schedule", styles: ["Stacked", "One line", "Hands", "In words", "Binary"] },
        { t: "weather", file: "WWeather", name: "Weather", icon: "partly_cloudy_day", styles: ["Small", "Next hours", "Week"] },
        { t: "music", file: "WMusic", name: "Music", icon: "album", styles: ["Card", "Record", "Poster"] },
        { t: "viz", file: "WViz", name: "Visualizer", icon: "graphic_eq", styles: ["Bars", "Mirror", "Wave", "Ring"] },
        { t: "lyrics", file: "WLyrics", name: "Lyrics", icon: "lyrics", styles: ["Two lines", "Five lines"] },
        { t: "todo", file: "WTodo", name: "To-do", icon: "checklist", styles: ["List"] },
        { t: "note", file: "WNote", name: "Sticky note", icon: "sticky_note_2", styles: ["Newest", "Second", "Third"] },
        { t: "stats", file: "WStats", name: "System", icon: "monitoring", styles: ["Rings", "Graph", "Network"] },
        { t: "month", file: "WMonth", name: "Calendar", icon: "calendar_month", styles: ["Month", "Today"] },
        { t: "events", file: "WEvents", name: "Coming up", icon: "event_upcoming", styles: ["Countdown", "List"] },
        { t: "photo", file: "WPhoto", name: "Photo", icon: "image", styles: ["Plain", "Print", "Round"] },
        { t: "timer", file: "WTimer", name: "Focus timer", icon: "timer", styles: ["Ring"] },
        { t: "world", file: "WWorld", name: "World clock", icon: "public", styles: ["List", "Clocks"] },
        { t: "battery", file: "WBattery", name: "Battery", icon: "battery_full", styles: ["Ring", "Bar"] },
        { t: "fetch", file: "WFetch", name: "About this computer", icon: "terminal", styles: ["With Tux", "Text"] },
        { t: "apps", file: "WApps", name: "App shortcuts", icon: "apps", styles: ["Row", "Column", "Grid"] },
        { t: "year", file: "WYear", name: "Year in dots", icon: "grid_on", styles: ["Dots", "Bar"] },
        { t: "quote", file: "WQuote", name: "Words of wisdom", icon: "format_quote", styles: ["Big", "Small"] },
        { t: "usage", file: "WUsage", name: "Screen time", icon: "hourglass", styles: ["Today", "Week"] }
    ]
    Component.onCompleted: { const m = {}; for (const i of all) m[i.t] = i.name; Custom.widgetNames = m; }
    function get(t: string): var { return all.find(a => a.t === t) ?? null; }
}

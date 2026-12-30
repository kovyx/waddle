pragma Singleton
import QtQuick
import Quickshell

// Which panel is open, where, and with what argument. One at a time.
Singleton {
    id: root
    property string current: ""
    property ShellScreen screen: Quickshell.screens[0] ?? null
    property real anchorX: -1       // centre of the bar item that opened it, -1 when opened by a key
    property var arg: null
    property bool settingsOpen: false
    property string settingsPage: "look"
    property var barWindows: []     // a click on the bar should not count as a click outside

    readonly property var names: ["launcher", "controls", "notifications", "calendar", "media", "session", "wallpaper", "overview", "screenshot", "keys", "welcome", "dash", "lyrics", "arcade", "radial", "switcher", "draw"]

    function open(name: string, x: real, scr: var, a: var): void {
        const target = scr ?? Hypr.focusedScreen;
        if (!target) return;
        if (current && (current !== name || screen !== target)) current = "";
        screen = target;
        anchorX = x ?? -1;
        arg = a ?? null;
        current = name;
    }
    function toggle(name: string, x: real, scr: var, a: var): void {
        if (current === name && (!scr || scr === screen)) current = "";
        else open(name, x, scr, a);
    }
    function close(): void { current = ""; }
    function settings(page: string): void { close(); if (page) settingsPage = page; settingsOpen = true; }
}

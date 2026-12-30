-- Waddle for Hyprland: autostart, shortcuts and layer rules. Load it from any hyprland.lua with
--   dofile(os.getenv("HOME") .. "/.config/waddle/waddle.lua")
-- Shortcut names show up in the shortcut list (Super+F1). Blur, gaps and border colours are set live by the settings app.
local mod = "SUPER"
local bin = os.getenv("HOME") .. "/.local/bin/waddle"
local function key(k, name, text, o) o = o or {}; o.description = text; hl.bind(k, hl.dsp.global("waddle:" .. name), o) end
local function cmd(k, c, text, o) o = o or {}; o.description = text; hl.bind(k, hl.dsp.exec_cmd(c), o) end

hl.on("hyprland.start", function()
    hl.exec_cmd("dbus-update-activation-environment --systemd WAYLAND_DISPLAY XDG_CURRENT_DESKTOP HYPRLAND_INSTANCE_SIGNATURE")
    hl.exec_cmd(bin .. " start")
end)
-- lets Waddle put the lock screen back if it ever crashes while locked
hl.config({ misc = { allow_session_lock_restore = true, disable_hyprland_logo = true, force_default_wallpaper = 0 } })

-- Tapping Super alone opens the launcher; Super+anything still works as usual
key(mod .. " + SUPER_L",   "tap",           "Apps and search", { release = true })
key(mod .. " + space",     "launcher",      "Apps and search")
key(mod .. " + V",         "clipboard",     "Clipboard history")
key(mod .. " + period",    "emoji",         "Emoji")
key(mod .. " + N",         "controls",      "Control centre")
key(mod .. " + A",         "notifications", "Notifications")
key(mod .. " + D",         "calendar",      "Calendar")
key(mod .. " + M",         "media",         "Media player")
key(mod .. " + tab",       "overview",      "All windows and workspaces")
key(mod .. " + W",         "wallpaper",     "Wallpapers")
key(mod .. " + I",         "settings",      "Settings")
key(mod .. " + F1",        "keys",          "This list")
key(mod .. " + L",         "lock",          "Lock the screen")
key(mod .. " + escape",    "session",       "Power menu")
key(mod .. " + SHIFT + S", "screenshot",    "Screenshot or recording")
key("Print",               "screenshot",    "Screenshot or recording")
cmd(mod .. " + SHIFT + C", bin .. " do pick", "Pick a colour")
cmd(mod .. " + SHIFT + R", bin .. " restart", "Restart Waddle")
key(mod .. " + G",         "dash",          "Dashboard")
key(mod .. " + T",         "notes",         "Notes and to-do")
key(mod .. " + Y",         "lyrics",        "Lyrics")
key(mod .. " + R",         "radial",        "Radial menu")
key(mod .. " + S",         "files",         "Find files")
key(mod .. " + SHIFT + A", "arcade",        "Arcade")
key(mod .. " + SHIFT + D", "draw",          "Draw on the screen")
key(mod .. " + SHIFT + T", "ocr",           "Copy text from the screen")
key(mod .. " + SHIFT + W", "widgets",       "Edit desktop widgets")
key(mod .. " + SHIFT + E", "customise",     "Customise everything")
key(mod .. " + SHIFT + G", "game",          "Game mode")
key(mod .. " + SHIFT + L", "saver",         "Screensaver")
key("CTRL + SHIFT + escape", "tasks",       "Task manager")
key(mod .. " + equal",     "zoomin",        "Zoom in",  { repeating = true })
key(mod .. " + minus",     "zoomout",       "Zoom out", { repeating = true })
key("ALT + tab",           "switch",        "Switch windows", { repeating = true })
key("ALT + SHIFT + tab",   "switchback",    "Switch windows, backwards", { repeating = true })
key("ALT + ALT_L",         "switchdone",    "Let go to pick the window", { release = true, transparent = true, non_consuming = true, ignore_mods = true })
-- a terminal that drops in over everything and keeps running when you hide it
hl.on("workspace.created", function(ws) if ws and ws.name == "special:drop" and ws.is_empty then hl.exec_cmd("kitty", { workspace = "special:drop" }) end end)
hl.bind(mod .. " + grave", hl.dsp.workspace.toggle_special("drop"), { description = "Drop-in terminal" })
key("Caps_Lock", "lockkeys", "Caps Lock", { non_consuming = true, locked = true, ignore_mods = true })
key("Num_Lock",  "lockkeys", "Num Lock",  { non_consuming = true, locked = true, ignore_mods = true })

local hold = function() return { locked = true, repeating = true } end
cmd("XF86AudioRaiseVolume",  bin .. " volume 5",      "Volume up", hold())
cmd("XF86AudioLowerVolume",  bin .. " volume -5",     "Volume down", hold())
cmd("XF86AudioMute",         bin .. " mute",          "Mute", { locked = true })
cmd("XF86AudioMicMute",      bin .. " mic",           "Mute the microphone", { locked = true })
cmd("XF86MonBrightnessUp",   bin .. " brightness 5",  "Brighter", hold())
cmd("XF86MonBrightnessDown", bin .. " brightness -5", "Darker", hold())
cmd("XF86AudioPlay",         bin .. " media play",    "Play or pause", { locked = true })
cmd("XF86AudioPause",        bin .. " media play",    "Play or pause", { locked = true })
cmd("XF86AudioNext",         bin .. " media next",    "Next track", { locked = true })
cmd("XF86AudioPrev",         bin .. " media prev",    "Previous track", { locked = true })

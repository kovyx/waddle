-- Full Hyprland config used while Waddle is on (waddle on / waddle off). Yours to edit: updates never overwrite it.
local home = os.getenv("HOME")
local mod = "SUPER"
local function b(k, d, text, o) o = o or {}; o.description = text; hl.bind(k, d, o) end

hl.monitor({ output = "", mode = "preferred", position = "auto", scale = "auto" })
hl.env("XCURSOR_SIZE", "24")
hl.config({
    dwindle   = { preserve_split = true },
    ecosystem = { no_update_news = true, no_donation_nag = true },
    input     = { kb_layout = "us", repeat_rate = 30, repeat_delay = 400, touchpad = { natural_scroll = false, tap_to_click = true, disable_while_typing = true } },
    general   = { layout = "dwindle", resize_on_border = true },
    decoration = { shadow = { enabled = false } },
})
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

hl.curve("pop",  { type = "bezier", points = { { 0.18, 1.25 }, { 0.4, 1 } } })
hl.curve("glide", { type = "bezier", points = { { 0.2, 0.9 }, { 0.2, 1 } } })
hl.animation({ leaf = "windowsIn",   enabled = true, speed = 4, bezier = "pop", style = "popin 80%" })
hl.animation({ leaf = "windowsOut",  enabled = true, speed = 2, bezier = "glide", style = "popin 85%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 4, bezier = "pop" })
hl.animation({ leaf = "workspaces",  enabled = true, speed = 4, bezier = "glide", style = "slide" })
hl.animation({ leaf = "fade",        enabled = true, speed = 3, bezier = "glide" })

b(mod .. " + return",    hl.dsp.exec_cmd("kitty"),   "Terminal")
b(mod .. " + E",         hl.dsp.exec_cmd("dolphin"), "Files")
b(mod .. " + SHIFT + B", hl.dsp.exec_cmd("firefox"), "Browser")
b(mod .. " + Q",         hl.dsp.window.close(),      "Close the window")
b(mod .. " + F",         hl.dsp.window.fullscreen(), "Fullscreen")
b(mod .. " + C",         hl.dsp.window.center(),     "Centre the window")
b(mod .. " + P",         hl.dsp.window.pin(),        "Pin on every workspace")
b(mod .. " + SHIFT + V", hl.dsp.window.float({ action = "toggle" }), "Float or tile")
b(mod .. " + J",         hl.dsp.layout("togglesplit"), "Flip the split")
for _, d in ipairs({ "left", "right", "up", "down" }) do
    b(mod .. " + " .. d,         hl.dsp.focus({ direction = d }),       "Focus " .. d)
    b(mod .. " + SHIFT + " .. d, hl.dsp.window.move({ direction = d }), "Move window " .. d)
end
for i = 1, 10 do
    b(mod .. " + " .. i % 10,         hl.dsp.focus({ workspace = i }),       "Workspace " .. i)
    b(mod .. " + SHIFT + " .. i % 10, hl.dsp.window.move({ workspace = i }), "Send window to " .. i)
end
b(mod .. " + mouse_down", hl.dsp.focus({ workspace = "e+1" }), "Next workspace")
b(mod .. " + mouse_up",   hl.dsp.focus({ workspace = "e-1" }), "Previous workspace")
b(mod .. " + mouse:272",  hl.dsp.window.drag(),   "Move window",   { mouse = true })
b(mod .. " + mouse:273",  hl.dsp.window.resize(), "Resize window", { mouse = true })
b(mod .. " + SHIFT + escape", hl.dsp.exit(), "Leave Hyprland right now")
hl.window_rule({ name = "pip", match = { title = "^Picture-in-Picture$" }, float = true, pin = true })

local ok, err = pcall(dofile, home .. "/.config/waddle/waddle.lua")
if not ok then hl.exec_cmd("notify-send Waddle 'Error in waddle.lua'"); print("waddle: " .. tostring(err)) end

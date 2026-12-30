-- The small compositor behind the login screen. It only shows Waddle's login window, and has no shortcuts.
local app, run = os.getenv("WADDLE_LOGIN_APP") or "/usr/share/waddle-login", os.getenv("WADDLE_LOGIN_RUN") or "/tmp"
local look = os.getenv("WADDLE_LOGIN_LOOK") or "/var/lib/waddle-login/look"
local function word(p, pat, other)
    local f = io.open(p, "r"); if not f then return other end
    local l = f:read("*l") or ""; f:close(); return l:match(pat) or other
end
hl.monitor({ output = "", mode = "preferred", position = "auto", scale = tonumber(word(look .. "/scale", "^%d%.?%d*$", "")) or "auto" })
hl.config({
    general    = { gaps_in = 0, gaps_out = 0, border_size = 0 },
    decoration = { rounding = 0, blur = { enabled = false }, shadow = { enabled = false } },
    animations = { enabled = false },
    input      = { kb_layout = word(look .. "/layout", "^[%w_,%-]+$", "us"), numlock_by_default = true, touchpad = { natural_scroll = false, tap_to_click = true } },
    misc       = { disable_hyprland_logo = true, disable_splash_rendering = true, background_color = "rgb(000000)", key_press_enables_dpms = true, mouse_move_enables_dpms = true, vrr = 0 },
    ecosystem  = { no_update_news = true, no_donation_nag = true },
})
hl.on("hyprland.start", function()
    -- three tries, then leave, so the greeter script can fall back to the text login
    hl.exec_cmd("sh -c 'for i in 1 2 3; do qs -p \"" .. app .. "/login.qml\" > \"" .. run .. "/ui.log\" 2>&1; [ -e \"" .. run .. "/launched\" ] && break; sleep .5; done; hyprctl dispatch \"hl.dsp.exit()\"'")
end)

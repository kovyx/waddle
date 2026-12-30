pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Hyprland
import Quickshell.Io
import qs.config

// Everything that talks to Hyprland. Outside Hyprland it stays quiet and `present` is false.
Singleton {
    id: root
    readonly property bool present: !!Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE")
    readonly property bool guest: !!Quickshell.env("WADDLE_LOGIN_LOOK")      // the login screen or its preview: never touch window settings
    readonly property bool lua: present && Hyprland.usingLua
    readonly property var monitor: present ? Hyprland.focusedMonitor : null
    readonly property var workspace: present ? Hyprland.focusedWorkspace : null
    readonly property var workspaces: present ? Hyprland.workspaces.values : []
    readonly property var toplevels: present ? Hyprland.toplevels.values : []
    readonly property var active: present ? Hyprland.activeToplevel : null
    readonly property bool fullscreen: workspace?.hasFullscreen ?? false
    readonly property ShellScreen focusedScreen: {
        const n = monitor?.name;
        return Quickshell.screens.find(s => s.name === n) ?? Quickshell.screens[0] ?? null;
    }
    function monitorFor(screen: var): var { return present && screen ? Hyprland.monitorFor(screen) : null; }

    function run(luaExpr: string, classic: string): void { if (present) Hyprland.dispatch(lua ? luaExpr : classic); }
    function quote(s: string): string { return JSON.stringify("" + s); }
    function goTo(id: var): void { run(`hl.dsp.focus({ workspace = ${quote(id)} })`, `workspace ${id}`); }
    function special(name: string): void { run(`hl.dsp.workspace.toggle_special(${quote(name)})`, `togglespecialworkspace ${name}`); }
    function addr(t: var): string { const a = t?.address ?? ""; return a.startsWith("0x") ? a : "0x" + a; }
    function focusWindow(t: var): void { run(`hl.dsp.focus({ window = "address:${addr(t)}" })`, `focuswindow address:${addr(t)}`); }
    function closeWindow(t: var): void { run(`hl.dsp.window.close({ window = "address:${addr(t)}" })`, `closewindow address:${addr(t)}`); }
    function moveWindow(t: var, ws: var): void { run(`hl.dsp.window.move({ workspace = ${quote(ws)}, window = "address:${addr(t)}", follow = false })`, `movetoworkspacesilent ${ws},address:${addr(t)}`); }
    function dpms(on: bool): void { run(`hl.dsp.dpms({ action = "${on ? "on" : "off"}" })`, `dpms ${on ? "on" : "off"}`); }
    function refreshWindows(): void { if (present) { Hyprland.refreshToplevels(); Hyprland.refreshWorkspaces(); Hyprland.refreshMonitors(); } }
    function exit(): void { run("hl.dsp.exit()", "exit"); }

    // --- live look ---------------------------------------------------------------------------
    // Blur rules for Waddle's own layers are always set; gaps, rounding and borders only if you let it.
    readonly property var look: {
        const a = Config.o.appearance, s = Config.o.system, c = x => ("" + x).slice(-6);
        const alpha = Math.max(0.05, Object.values(Skins.styles).reduce((m, s) => s.opacity > 0.08 ? Math.min(m, s.opacity) : m, Theme.glassAlpha) - 0.08).toFixed(2);
        const out = [
            `hl.layer_rule({ name = "waddle-blur", match = { namespace = "^waddle-(bar|island|panel|notifications|osd|dock|menu|desk|pet|custom|sample)$" }, blur = ${a.blur}, ignore_alpha = ${alpha}, no_anim = true })`,
            `hl.layer_rule({ name = "waddle-full", match = { namespace = "^waddle-(overview|session|polkit|lyrics|radial|switcher|ring)$" }, blur = ${a.blur}, ignore_alpha = 0.05, no_anim = true })`,
            `hl.layer_rule({ name = "waddle-plain", match = { namespace = "^waddle-(wallpaper|carousel|screenshot|tip|edges|corner|saver|draw|trophy)$" }, no_anim = true })`,
            `hl.window_rule({ name = "waddle-settings", match = { class = "^org.quickshell$", title = "^Waddle Settings$" }, float = true, center = true, size = { "min(${Theme.px(940)}, monitor_w*0.94)", "min(${Theme.px(660)}, monitor_h*0.84)" } })`
        ];
        if (s.manageHyprland) {
            const w = Config.o.windows, one = `rgba(${c(Theme.pal.accent)}ff)`, two = `rgba(${c(Theme.pal.accent2)}ff)`;
            const line = w.border === "solid" ? `"${one}"` : `{ colors = { "${one}", "${two}", "${one}" }, angle = 45 }`;
            out.push(`hl.config({ general = { gaps_in = ${Math.round(a.gaps / 2)}, gaps_out = ${a.gaps}${s.hyprBorders ? `, border_size = ${s.hyprBorder}, col = { active_border = ${line}, inactive_border = "rgba(${c(Theme.pal.line)}66)" }` : ""} }, decoration = { rounding = ${Config.o.corners.window >= 0 ? Config.o.corners.window : Math.round(a.radius * 0.7)}, inactive_opacity = ${w.seeThrough.toFixed(2)}, dim_inactive = ${w.dim}, dim_strength = ${w.dimAmount.toFixed(2)}, blur = { enabled = ${a.blur}, size = ${a.blurSize}, passes = ${a.blurPasses}, popups = true }, shadow = { enabled = ${w.shadow === "soft"}, range = 24, render_power = 3, color = "rgba(00000066)" }, glow = { enabled = ${w.shadow === "glow"}, range = 16, render_power = 3, color = "rgba(${c(Theme.pal.accent)}66)", color_inactive = "rgba(00000000)" } } })`);
            out.push(...moves(w));
        }
        if (Modes.game) out.push(`hl.config({ general = { gaps_in = 0, gaps_out = 0 }, decoration = { rounding = 0, blur = { enabled = false } }, animations = { enabled = false } })`);
        else if (Modes.touched) out.push("hl.config({ animations = { enabled = true } })");
        return out.join("\n");
    }
    // Window and workspace animations. "keep" leaves the ones in your hyprland.lua alone.
    function moves(w: var): var {
        const out = [`hl.curve("waddleJelly", { type = "spring", mass = 1, stiffness = 260, damping = 17 })`, `hl.curve("waddleSoft", { type = "spring", mass = 1, stiffness = 300, damping = 30 })`,
            `hl.curve("waddleOut", { type = "bezier", points = { { 0.16, 1 }, { 0.3, 1 } } })`, `hl.curve("waddleIn", { type = "bezier", points = { { 0.5, 0 }, { 0.9, 0.4 } } })`, `hl.curve("waddleLine", { type = "bezier", points = { { 0, 0 }, { 1, 1 } } })`];
        const on = (leaf, speed, curve, style) => out.push(`hl.animation({ leaf = "${leaf}", enabled = true, speed = ${Math.max(0.5, speed / Math.max(0.2, w.speed)).toFixed(2)}, ${curve}${style ? `, style = "${style}"` : ""} })`);
        const off = leaf => out.push(`hl.animation({ leaf = "${leaf}", enabled = false })`);
        const jelly = 'spring = "waddleJelly"', soft = 'spring = "waddleSoft"', ease = 'bezier = "waddleOut"', away = 'bezier = "waddleIn"';
        const p = ({ jelly: [jelly, "popin 60%", away, "popin 75%", jelly], glide: [ease, "popin 88%", away, "popin 92%", ease], slide: [soft, "slide", away, "slide", soft], zoom: [soft, "popin 15%", away, "popin 15%", soft], fade: [ease, "popin 100%", away, "popin 100%", ease] })[w.open];
        if (p) { on("windowsIn", 5, p[0], p[1]); on("windowsOut", 2.2, p[2], p[3]); on("windowsMove", 5, p[4]); on("fadeIn", 3, ease); on("fadeOut", 2, ease); }
        else if (w.open === "none") { off("windowsIn"); off("windowsOut"); off("windowsMove"); off("fadeIn"); off("fadeOut"); }
        if (w.workspaces === "none") off("workspaces"); else if (w.workspaces !== "keep") on("workspaces", 5, soft, w.workspaces === "slidefade" ? "slidefade 25%" : w.workspaces);
        if (w.workspaces !== "keep") { if (w.workspaces === "none") off("specialWorkspace"); else on("specialWorkspace", 5, soft, "slidefadevert 40%"); }
        if (Config.o.system.hyprBorders) { on("border", 4, ease); if (w.border === "spin" && Config.o.system.hyprBorder > 0) out.push(`hl.animation({ leaf = "borderangle", enabled = true, speed = ${Math.round(w.spinTime * 10)}, bezier = "waddleLine", style = "loop" })`); else off("borderangle"); }
        return out;
    }
    // back to "keep": only a reload brings your own animations back
    readonly property string kept: Config.o.windows.open + Config.o.windows.workspaces
    property string _kept: ""
    onKeptChanged: { if (present && lua && !guest && _kept && kept.includes("keep")) Quickshell.execDetached(["hyprctl", "-q", "reload"]); _kept = kept; }
    onLookChanged: lookLater.restart()
    Timer { id: lookLater; interval: 120; running: root.present; onTriggered: root.applyLook() }
    function applyLook(): void {
        if (!present || guest) return;
        if (!lua) { if (!_warned) { _warned = true; console.info("Hyprland runs a classic config: copy the blur rules from hypr/waddle.conf by hand"); } return; }
        lookProc.command = ["hyprctl", "-q", "eval", look];
        lookProc.running = true;
    }
    function evalLua(code: string): void { if (present && lua && !guest) Quickshell.execDetached(["hyprctl", "-q", "eval", code]); }
    property bool _warned: false
    Process { id: lookProc }

    // --- keyboard ----------------------------------------------------------------------------
    property var layouts: []
    property int layoutIndex: 0
    property string layoutName: ""
    property bool capsLock: false
    property bool numLock: false
    readonly property string layoutCode: (layouts[layoutIndex] ?? layouts[0] ?? "").toUpperCase()
    signal layoutSwitched()
    signal lockKey(string which, bool on)
    property bool _kbReady: false

    function nextLayout(): void { if (present) Quickshell.execDetached(["hyprctl", "-q", "switchxkblayout", "all", "next"]); }
    function refreshKeyboard(): void { if (present) kbLater.restart(); }
    Timer { id: kbLater; interval: 60; running: root.present; onTriggered: kb.running = true }
    Process {
        id: kb
        command: ["hyprctl", "devices", "-j"]
        stdout: StdioCollector {
            onStreamFinished: {
                let boards;
                try { boards = JSON.parse(text).keyboards ?? []; } catch (e) { return; }
                const k = boards.find(b => b.main) ?? boards[0];
                if (!k) return;
                const codes = (k.layout ?? "").split(",").map(s => s.trim()).filter(s => s);
                const caps = boards.some(b => b.capsLock), num = boards.some(b => b.numLock);
                const moved = root._kbReady && k.active_layout_index !== root.layoutIndex && codes.length > 1;
                if (JSON.stringify(codes) !== JSON.stringify(root.layouts)) root.layouts = codes;
                root.layoutIndex = k.active_layout_index ?? 0;
                root.layoutName = k.active_keymap ?? "";
                if (root._kbReady && caps !== root.capsLock) root.lockKey("caps", caps);
                if (root._kbReady && num !== root.numLock) root.lockKey("num", num);
                root.capsLock = caps; root.numLock = num;
                root._kbReady = true;
                if (moved) root.layoutSwitched();
            }
        }
    }

    // --- events ------------------------------------------------------------------------------
    property string specialName: ""
    Connections {
        target: root.present ? Hyprland : null
        function onRawEvent(event) {
            switch (event.name) {
            case "activelayout": root.refreshKeyboard(); break;
            case "configreloaded": lookLater.restart(); root.refreshKeyboard(); break;
            case "activespecial": root.specialName = event.data.split(",")[0].replace("special:", ""); break;
            }
        }
    }
}

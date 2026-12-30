pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Pam
import qs.config

// Lock state, password check and logind (sleep, `loginctl lock-session`).
// Way out if something breaks: Ctrl+Alt+F3, log in, run `waddle unlock`. See README.
Singleton {
    id: root
    property bool locked: false
    property bool secure: false         // set by the lock surface once every screen is covered
    property bool checking: false
    property string message: ""
    property bool failed: false
    property int tries: 0
    property string _answer: ""
    property bool opening: false        // right password, the screen is on its way out
    signal rejected()
    Timer { id: out; interval: 430; onTriggered: root.unlock() }

    // The password rules this distro has. Quickshell only looks in /etc/pam.d, and openSUSE keeps "login" somewhere else.
    property string rules: "login"
    property bool canCheck: true
    Process {
        running: true
        command: ["sh", "-c", "for f in login system-auth common-auth; do [ -f /etc/pam.d/$f ] && { echo $f; exit; }; done"]
        stdout: StdioCollector { onStreamFinished: { root.rules = text.trim() || "login"; root.canCheck = text.trim() !== ""; } }
    }
    function lock(): void {
        // A lock nobody can open is worse than no lock
        if (!canCheck) { Quickshell.execDetached(["notify-send", "-a", "Waddle", "-u", "critical", "Not locked", "There are no password rules in /etc/pam.d (login, system-auth or common-auth), so you could not get back in."]); return; }
        cover();
    }
    function cover(): void { if (locked) { out.stop(); opening = false; return; } message = ""; failed = false; opening = false; tries = 0; locked = true; flag.running = false; flag.command = ["touch", flagFile]; flag.running = true; }
    function unlock(): void {
        if (pam.active) pam.abort();
        out.stop(); checking = false; _answer = ""; locked = false; secure = false; opening = false;
        flag.running = false; flag.command = ["rm", "-f", flagFile]; flag.running = true;
        if (Hypr.present) Hypr.dpms(true);
    }
    function submit(password: string): void {
        if (checking || opening || !locked) return;
        _answer = password; message = ""; failed = false; checking = true;
        if (!pam.start()) { checking = false; _answer = ""; failed = true; message = "Password check could not start"; }
    }
    PamContext {
        id: pam
        config: root.rules
        onPamMessage: {
            if (responseRequired) {
                // An empty answer is never sent: it would only count as a failed login.
                if (root._answer === "") { abort(); root.checking = false; }
                else { const a = root._answer; root._answer = ""; respond(a); }
            } else if (message) root.message = message;
        }
        onCompleted: result => {
            root.checking = false; root._answer = "";
            if (result === PamResult.Success) { if (Motion.moves) { root.opening = true; out.restart(); } else root.unlock(); return; }
            root.failed = true; root.tries++;
            if (!root.message) root.message = result === PamResult.MaxTries ? "Too many tries. Wait a bit." : "Nope, that's not it";
            root.rejected();
        }
    }

    // If the shell crashes while locked, Hyprland keeps the screen covered. The next start sees this flag and shows the lock again.
    readonly property string flagFile: (Quickshell.env("XDG_RUNTIME_DIR") || "/tmp") + "/waddle-locked-" + (Quickshell.env("HYPRLAND_INSTANCE_SIGNATURE") || Quickshell.env("WAYLAND_DISPLAY") || "x")
    Process { id: flag }
    Process { running: true; command: ["test", "-e", root.flagFile]; onExited: code => { if (code === 0) root.lock(); } }

    // --- logind ------------------------------------------------------------------------------
    readonly property string sessionPath: {
        const id = Quickshell.env("XDG_SESSION_ID") || "";
        let out = "";
        for (let i = 0; i < id.length; i++) { const c = id[i]; out += /[a-zA-Z]/.test(c) || (i > 0 && /[0-9]/.test(c)) ? c : "_" + c.charCodeAt(0).toString(16).padStart(2, "0"); }
        return "/org/freedesktop/login1/session/" + out;
    }
    property bool holding: true
    Process {
        running: Hypr.present
        command: ["gdbus", "monitor", "--system", "--dest", "org.freedesktop.login1"]
        stdout: SplitParser {
            onRead: line => {
                if (line.includes("Manager.PrepareForSleep")) {
                    if (line.includes("true")) { if (Config.o.idle.lockOnSleep) root.lock(); release.restart(); }
                    else { release.stop(); root.holding = true; Hypr.dpms(true); }
                } else if (line.startsWith(root.sessionPath + ":")) {
                    if (line.includes("Session.Lock ")) root.lock();
                    else if (line.includes("Session.Unlock ")) root.unlock();
                }
            }
        }
    }
    // Asks logind to wait until the lock is really on screen before sleeping
    Process {
        running: Hypr.present && Config.o.idle.lockOnSleep && root.holding
        stdinEnabled: true
        command: ["systemd-inhibit", "--what=sleep", "--mode=delay", "--who=Waddle", "--why=Lock before sleep", "cat"]
    }
    onSecureChanged: if (secure && release.running) { release.interval = 150; release.restart(); }
    Timer { id: release; interval: 2500; onTriggered: { interval = 2500; root.holding = false; } }
}

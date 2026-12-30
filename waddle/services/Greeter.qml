pragma Singleton
import QtQuick
import Quickshell
import Quickshell.Io
import Quickshell.Services.Greetd
import qs.config

// Talks to greetd: who can log in, into what, and the password check. With WADDLE_LOGIN_DEMO=1 nothing is real.
Singleton {
    id: root
    readonly property bool demo: Quickshell.env("WADDLE_LOGIN_DEMO") === "1"
    readonly property string look: Quickshell.env("WADDLE_LOGIN_LOOK") || "/var/lib/waddle-login/look"
    readonly property string run: Quickshell.env("WADDLE_LOGIN_RUN") || ""
    property var users: []
    property var sessions: []
    property int userIndex: 0
    property int sessionIndex: 0
    readonly property var user: users[userIndex] ?? null
    readonly property var session: sessions[sessionIndex] ?? null
    readonly property bool ready: users.length > 0 && sessions.length > 0 && last.done

    property string phase: "idle"       // idle | checking | asking (something other than the password) | done
    property string message: ""
    property bool failed: false
    property bool echo: false
    property string _secret: ""
    signal rejected()
    signal accepted()

    function pickUser(i: int): void {
        if (phase === "checking" || phase === "done" || i === userIndex) return;
        cancel(); userIndex = i; message = ""; failed = false; restoreSession();
    }
    function restoreSession(): void {
        const want = stored.sessions[user?.name ?? ""] ?? "";
        let i = sessions.findIndex(s => s.id === want);
        if (i < 0) i = sessions.findIndex(s => s.id === "hyprland-uwsm");
        if (i < 0) i = sessions.findIndex(s => s.id.startsWith("hyprland"));
        sessionIndex = Math.max(0, i);
    }
    function submit(text: string): void {
        if (!user || !session || phase === "checking" || phase === "done") return;
        failed = false; message = "";
        if (phase === "asking") { phase = "checking"; Greetd.respond(text); return; }
        phase = "checking";
        if (demo) { _secret = text; fake.restart(); return; }
        if (Greetd.state !== GreetdState.Inactive) Greetd.cancelSession();
        _secret = text;
        Greetd.createSession(user.name);
    }
    function cancel(): void {
        _secret = "";
        if (!demo && Greetd.state !== GreetdState.Inactive) Greetd.cancelSession();
        if (phase !== "done") phase = "idle";
    }
    function fail(why: string): void {
        _secret = ""; failed = true; phase = "idle";
        if (!message) message = why;
        if (!demo && Greetd.state !== GreetdState.Inactive) Greetd.cancelSession();
        rejected();
    }
    // Called by the view when its goodbye animation is over
    function launch(): void {
        if (demo) { Qt.quit(); return; }
        const s = session, d = s.desktops || s.name;
        const m = Object.assign({}, stored.sessions); m[user.name] = s.id;
        stored.sessions = m; stored.user = user.name; last.writeAdapter();
        if (run) flag.setText("1");
        Greetd.launch([Quickshell.shellPath("login/session") + " " + s.exec], ["XDG_SESSION_TYPE=wayland", "XDG_CURRENT_DESKTOP=" + d.replace(/;$/, "").replace(/;/g, ":"), "XDG_SESSION_DESKTOP=" + s.id, "DESKTOP_SESSION=" + s.id], true);
    }
    function power(what: string): void { if (!demo) Quickshell.execDetached(["systemctl", ...(what === "firmware" ? ["reboot", "--firmware-setup"] : [what])]); }

    Timer { id: fake; interval: 900; onTriggered: { if (root._secret === "wrong") root.fail("That's not it. Try again"); else { root.phase = "done"; root.accepted(); } root._secret = ""; } }
    Connections {
        target: Greetd
        function onAuthMessage(message, error, responseRequired, echoResponse) {
            if (!responseRequired) { if (message) root.message = message; return; }
            if (root._secret !== "" && !echoResponse) { const s = root._secret; root._secret = ""; Greetd.respond(s); return; }
            root.message = message; root.echo = echoResponse; root.phase = "asking";       // a one-time code, for example
        }
        function onAuthFailure(message) { root.fail("That's not it. Try again"); }
        function onError(error) { root.fail(error || "Something went wrong. Try again"); }
        function onReadyToLaunch() { root._secret = ""; root.phase = "done"; root.accepted(); }
    }

    FileView { id: flag; path: root.run ? root.run + "/launched" : ""; preload: false; printErrors: false; blockWrites: true }
    FileView { id: readyFlag; path: root.run ? root.run + "/ready" : ""; preload: false; printErrors: false }
    function shown(): void { if (run) readyFlag.setText("1"); }
    FileView {
        id: last
        property bool done: false
        path: Quickshell.statePath("login.json"); printErrors: false; blockWrites: true
        onLoaded: done = true
        onLoadFailed: done = true
        JsonAdapter { id: stored; property string user: ""; property var sessions: ({}) }
    }
    onReadyChanged: if (ready) { userIndex = Math.max(0, users.findIndex(u => u.name === stored.user)); restoreSession(); }

    Process {
        running: true
        command: ["sh", "-c", 'getent passwd | while IFS=: read -r n _ id _ g h s; do [ "$id" -ge 1000 ] && [ "$id" -lt 60000 ] || continue; case $s in */nologin|*/false) continue;; esac; a=; for f in "$1/avatar-$n" "/var/lib/AccountsService/icons/$n"; do [ -r "$f" ] && { a=$f; break; }; done; printf "%s\\t%s\\t%s\\n" "$n" "${g%%,*}" "$a"; done', "sh", root.look]
        stdout: StdioCollector { onStreamFinished: root.users = text.split("\n").filter(l => l).map(l => { const [name, full, face] = l.split("\t"); return { name, full: full || name, face }; }) }
    }
    Process {
        running: true
        command: ["sh", "-c", 'for f in /usr/local/share/wayland-sessions/*.desktop /usr/share/wayland-sessions/*.desktop; do [ -r "$f" ] || continue; g() { sed -n "/^\\[Desktop Entry\\]/,/^\\[/s/^$1=//p" "$f" | head -1; }; [ "$(g Hidden)" = true ] || [ "$(g NoDisplay)" = true ] && continue; t=$(g TryExec); [ -z "$t" ] || command -v "$t" >/dev/null || continue; e=$(g Exec); [ -n "$e" ] || continue; printf "%s\\t%s\\t%s\\t%s\\n" "$(basename "$f" .desktop)" "$(g Name)" "$e" "$(g DesktopNames)"; done']
        stdout: StdioCollector { onStreamFinished: root.sessions = text.split("\n").filter(l => l).map(l => { const [id, name, exec, desktops] = l.split("\t"); return { id, name: root.nice(id, name), exec, desktops, icon: /hypr/i.test(id) ? "water_drop" : /plasma-bigscreen/.test(id) ? "tv" : /plasma/.test(id) ? "widgets" : /gnome/.test(id) ? "footprint" : "desktop_windows", note: /uwsm/.test(id) ? "Managed by systemd" : /hypr/i.test(id) ? "Started directly" : /bigscreen/.test(id) ? "For the TV" : /plasma/.test(id) ? "KDE's desktop" : "" }; }) }
    }
    function nice(id: string, name: string): string { return id === "hyprland-uwsm" ? "Hyprland" : id === "hyprland" ? "Hyprland, plain" : name.replace(/ \(Wayland\)$/, ""); }
}

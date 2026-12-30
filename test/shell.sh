#!/usr/bin/env bash
# Starts the installed Waddle in a compositor without a screen, says whether it loads, and compiles every one of its files.
export XDG_RUNTIME_DIR; XDG_RUNTIME_DIR=$(mktemp -d); chmod 700 "$XDG_RUNTIME_DIR"
export WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 QT_QUICK_BACKEND=software QS_DISABLE_CRASH_HANDLER=1 LC_ALL=C.UTF-8
D=$(mktemp -d); S=$D/waddle L=$D/log; cp -r "$HOME/.config/quickshell/waddle" "$S"; cd "$S" || exit 1
files=$(find . -name '*.qml' ! -path ./shell.qml ! -path ./login.qml | sort | while read -r f; do grep -q "pragma Singleton" "$f" || printf '"%s",' "$f"; done)
t=$(cat shell.qml); printf '%s\n%s\n}\n' "${t%\}*}" "    Timer { running: true; interval: 2500; onTriggered: { const all = [$files]; let bad = 0; for (const f of all) { const c = Qt.createComponent(Qt.resolvedUrl(f)); if (c.status !== Component.Ready) { bad++; console.warn('BROKEN', c.errorString()); } } console.warn('CHECKED', all.length, 'files,', bad, 'broken'); } }" > shell.qml
printf 'output HEADLESS-1 resolution 1600x900\nexec "timeout 25 qs -p %s > %s 2>&1; swaymsg exit"\n' "$S" "$L" > "$D/sway.conf"
bus=(dbus-run-session)
if ! command -v dbus-run-session >/dev/null; then bus=()
elif [ ! -e /etc/dbus-1/session.conf ] && [ ! -e /usr/share/dbus-1/session.conf ]; then bus+=("--config-file=$(dirname "$(dirname "$(realpath "$(command -v dbus-daemon)")")")/share/dbus-1/session.conf"); fi        # Nix
timeout -k 3 40 "${bus[@]}" sway -c "$D/sway.conf" > "$D/sway.log" 2>&1
grep -E "Qt |Configuration Loaded|BROKEN|CHECKED|ERROR|is not|TypeError|ReferenceError" "$L" | cut -c1-260 | head -n 40
grep -q "Configuration Loaded" "$L" || { echo "DID NOT LOAD"; tail -5 "$D/sway.log"; exit 1; }
grep -q "CHECKED .* 0 broken" "$L" || { echo "SOME FILES ARE BROKEN"; exit 1; }
! grep -E "is not installed|is not a type|is unavailable|Failed to load|ReferenceError|TypeError|non-existent property" "$L"

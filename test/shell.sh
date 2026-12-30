#!/usr/bin/env bash
# Starts the installed Waddle in a compositor without a screen and says whether it loads.
export XDG_RUNTIME_DIR=${XDG_RUNTIME_DIR:-$(mktemp -d)} WLR_BACKENDS=headless WLR_RENDERER=pixman WLR_LIBINPUT_NO_DEVICES=1 QT_QUICK_BACKEND=software QS_DISABLE_CRASH_HANDLER=1; chmod 700 "$XDG_RUNTIME_DIR"
S=$HOME/.config/quickshell/waddle L=$(mktemp); W=$(command -v dbus-run-session || true)
printf 'output HEADLESS-1 resolution 1600x900\nexec "timeout 14 qs -p %s > %s 2>&1; swaymsg exit"\n' "$S" "$L" > "$L.conf"
timeout -k 3 30 $W sway -c "$L.conf" > "$L.sway" 2>&1
grep -vE "dbus|DBus|upower|UPower|pipewire|Hyprland|bluez" "$L" | cut -c1-220 | tail -n 25
grep -q "Configuration Loaded" "$L" || { echo "DID NOT LOAD"; tail -5 "$L.sway"; exit 1; }
! grep -E "is not installed|is not a type|is unavailable|Failed to load|ReferenceError|TypeError|non-existent property" "$L"

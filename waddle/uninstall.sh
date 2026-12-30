#!/usr/bin/env bash
# Removes Waddle and its switch line. Settings stay unless you add --purge.
CFG=${XDG_CONFIG_HOME:-$HOME/.config}; DEST=$CFG/quickshell/waddle; CONF=$CFG/waddle; BIN=$HOME/.local/bin/waddle; H=$CFG/hypr/hyprland.lua; NOW=$(date +%Y%m%d-%H%M%S)
case "$1" in ""|--purge) ;; *) sed -n '2p' "$0"; exit 1;; esac
[ -d /usr/share/waddle-login ] && { echo "The boot logo and login screen are still installed. Run this first: waddle login remove"; exit 1; }
[ -x "$BIN" ] && "$BIN" stop >/dev/null 2>&1
if grep -qs -- '-- waddle$' "$H"; then
  cp -p "$H" "$H.before-waddle-removal-$NOW"; t=$(mktemp); grep -v -- '-- waddle$' "$H" > "$t"; cat "$t" > "$H"; rm -f "$t"
  echo "Took the switch line out of $H (backup: $H.before-waddle-removal-$NOW)"
fi
C=$CFG/hypr/hyprland.conf
if grep -qsE '^source = .*waddle/waddle\.conf # waddle$' "$C"; then
  cp -p "$C" "$C.before-waddle-removal-$NOW"; t=$(mktemp); grep -vE '^source = .*waddle/waddle\.conf # waddle$' "$C" > "$t"; cat "$t" > "$C"; rm -f "$t"
  echo "Took Waddle's line out of $C (backup: $C.before-waddle-removal-$NOW)"
fi
grep -qs "waddle/kitty-colors.conf" "$CFG/kitty/kitty.conf" && [ -x "$BIN" ] && "$BIN" kitty off
rm -f "$CONF/on"
[ -L "$BIN" ] && [ "$(readlink "$BIN")" = "$DEST/bin/waddle" ] && rm -f "$BIN"
[ -f "$DEST/.waddle" ] && rm -rf "$DEST" && echo "Removed $DEST"
if [ "$1" = --purge ]; then rm -rf "$CONF" "${XDG_STATE_HOME:-$HOME/.local/state}/waddle" "${XDG_CACHE_HOME:-$HOME/.cache}/waddle"; echo "Removed settings and history too"
else echo "Your settings are still in $CONF (use --purge to remove them)"; fi

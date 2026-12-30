#!/bin/bash
# Installs Waddle for this user. Nothing of yours is changed unless you add --enable.
#   ./install.sh            copies the shell, the waddle command and its own config files
#   ./install.sh --enable   also adds one switch line to hyprland.lua (after a backup) and turns Waddle on
set -e
SRC=$(cd "$(dirname "$(realpath "$0")")" && pwd)
CFG=${XDG_CONFIG_HOME:-$HOME/.config}; DEST=$CFG/quickshell/waddle; CONF=$CFG/waddle; BIN=$HOME/.local/bin; NOW=$(date +%Y%m%d-%H%M%S)
case "$1" in ""|--enable) ;; *) sed -n '2,4p' "$0"; exit 1;; esac
missing=(); for p in qs:quickshell Hyprland:hyprland jq:jq; do command -v "${p%%:*}" >/dev/null || missing+=("${p#*:}"); done
fc-list : family | grep -q "Material Symbols Rounded" || missing+=(ttf-material-symbols-variable)
[ ${#missing[@]} = 0 ] || { echo "Missing. Install these first, then run this again:"; echo "  sudo pacman -S --needed ${missing[*]}"; exit 1; }

OLD=$(mktemp -d); trap 'rm -rf "${OLD:?}"' EXIT; [ -d "$DEST/hypr" ] && cp "$DEST"/hypr/* "$OLD/"       # what the last version came with
if [ "$SRC" != "$DEST" ]; then
  if [ -e "$DEST" ] && [ ! -f "$DEST/.waddle" ]; then mv "$DEST" "$DEST.backup-$NOW"; echo "There was another shell at $DEST, moved to $DEST.backup-$NOW"; fi
  mkdir -p "$CFG/quickshell"; rm -rf "$DEST.new"; cp -r "$SRC" "$DEST.new"; touch "$DEST.new/.waddle"
  rm -rf "$DEST"; mv "$DEST.new" "$DEST"
fi
mkdir -p "$CONF" "$BIN"
for f in hyprland.lua waddle.lua waddle.conf; do
  if [ ! -e "$CONF/$f" ]; then cp "$DEST/hypr/$f" "$CONF/$f"
  elif cmp -s "$DEST/hypr/$f" "$CONF/$f"; then :
  elif cmp -s "$OLD/$f" "$CONF/$f"; then cp "$DEST/hypr/$f" "$CONF/$f"         # never edited, so it just gets newer
  else cp "$DEST/hypr/$f" "$CONF/$f.new"; echo "Kept your $CONF/$f, the new version is next to it as $f.new"; fi
done
if [ -e "$BIN/waddle" ] && [ "$(realpath "$BIN/waddle")" != "$DEST/bin/waddle" ]; then mv "$BIN/waddle" "$BIN/waddle.backup-$NOW"; echo "Moved an older $BIN/waddle to waddle.backup-$NOW"; fi
ln -sfn "$DEST/bin/waddle" "$BIN/waddle"
if ! fc-list : family | grep -q "Bebas Neue"; then       # the big clock; not in Arch's own packages
  FONTS=${XDG_DATA_HOME:-$HOME/.local/share}/fonts/waddle; mkdir -p "$FONTS"; cp "$DEST"/login/fonts/* "$FONTS/"; fc-cache -f "$FONTS"; echo "Added the Bebas Neue font to $FONTS"
fi
echo "Installed to $DEST"

H=$CFG/hypr/hyprland.lua; C=$CFG/hypr/hyprland.conf
oldstyle(){ local t r; t=$(mktemp --suffix=.conf); printf '# a\n# b\n' > "$t"; Hyprland --verify-config -c "$t" 2>&1 | grep -q "config ok"; r=$?; rm -f "$t"; return $r; }   # Hyprland 0.57 only reads Lua
if [ "$1" = --enable ] && [ ! -e "$H" ] && [ -e "$C" ] && oldstyle; then
  # An older .conf setup. A new hyprland.lua would make Hyprland ignore all of it, so Waddle joins the .conf instead.
  if grep -qs 'waddle/waddle.conf' "$C"; then echo "Waddle is already in $C"
  else cp -p "$C" "$C.before-waddle-$NOW"; echo "Backup: $C.before-waddle-$NOW"; printf '\nsource = %s/waddle.conf # waddle\n' "$CONF" >> "$C"; echo "Added one line at the end of $C"; fi
  echo "Waddle starts with your own config the next time you log in to Hyprland. Take the line out to go back."
  echo "Turn off any other bar or notification program your config starts."
elif [ "$1" = --enable ]; then
  mkdir -p "$CFG/hypr"
  LINE='if io.open(os.getenv("HOME") .. "/.config/waddle/on") then dofile(os.getenv("HOME") .. "/.config/waddle/hyprland.lua") return end -- waddle'
  if grep -qs -- '-- waddle$' "$H"; then echo "The switch line is already in $H"
  else
    if [ -e "$H" ]; then cp -p "$H" "$H.before-waddle-$NOW"; echo "Backup: $H.before-waddle-$NOW"; fi
    t=$(mktemp); { echo "$LINE"; [ -e "$H" ] && cat "$H"; true; } > "$t"; cat "$t" > "$H"; rm -f "$t"
  fi
  touch "$CONF/on"
  echo "Waddle is on. Log in to Hyprland to see it. Go back any time with: waddle off"
else
  echo "Your Hyprland config was not touched. Turn it on with: $DEST/install.sh --enable"
  echo "Or look at it first, inside Hyprland: waddle start"
fi

#!/usr/bin/env bash
# Installs the Waddle desktop for Hyprland.
#   curl -fsSL https://raw.githubusercontent.com/kovyx/waddle/main/get.sh | bash
# Options (after `bash -s --`):
#   -y         don't ask anything
#   --no-on    install, but leave your Hyprland config alone
#   --lite     only what Waddle can't do without
# Everything is inside main(), so a download that breaks off halfway runs nothing.
set -euo pipefail
REPO=${WADDLE_REPO:-kovyx/waddle} BRANCH=${WADDLE_BRANCH:-main}

main() {
  local yes= on=1 lite= a tmp
  for a in "$@"; do case "$a" in -y|--yes) yes=1;; --no-on) on=;; --lite) lite=1;; *) echo "Unknown option $a (-y, --no-on, --lite)"; exit 1;; esac; done
  say() { printf '\n\e[1;35m>\e[0m \e[1m%s\e[0m\n' "$*"; }
  die() { printf '\e[31m%s\e[0m\n' "$*" >&2; exit 1; }
  # The script itself comes in on stdin, so questions go to the terminal
  ask() { local r=; [ -n "$yes" ] && return 0; read -rp "  $1 [Y/n] " r < /dev/tty || return 1; [[ ! $r =~ ^[Nn] ]]; }

  [ "$(id -u)" != 0 ] || die "Run this as yourself, not as root. It asks for sudo when it needs it."
  [ -n "$yes" ] || { : < /dev/tty; } 2>/dev/null || die "Nobody here to answer questions. Add -y to say yes to everything. Nothing was changed."
  command -v curl >/dev/null && command -v tar >/dev/null || die "This needs curl and tar."

  local need=(hyprland jq ttf-material-symbols-variable inter-font ttf-jetbrains-mono-nerd)
  local nice=(kitty papirus-icon-theme grim wl-clipboard cliphist brightnessctl hyprpicker hyprsunset wf-recorder swappy cava libnotify power-profiles-daemon)
  if command -v pacman >/dev/null; then
    command -v qs >/dev/null || need+=(quickshell)
    [ -n "$lite" ] || need+=("${nice[@]}")
    local miss=(); mapfile -t miss < <(pacman -T "${need[@]}" || true)
    if [ ${#miss[@]} -gt 0 ] && [ -n "${miss[0]}" ]; then
      say "Packages to install"; printf '  %s\n' "${miss[*]}"
      ask "Install them with sudo pacman?" || die "Stopped. Nothing was changed."
      if [ -n "$yes" ]; then sudo pacman -S --needed --noconfirm "${miss[@]}"; else sudo pacman -S --needed "${miss[@]}" < /dev/tty; fi ||
        die "pacman could not install them. Bring the system up to date with 'sudo pacman -Syu' and run this again. Waddle was not installed."
    fi
  else
    say "This is not Arch, so packages are up to you"
    echo "  Needed: Hyprland 0.55 or newer, Quickshell 0.3 or newer (qs), jq, and the fonts Material Symbols Rounded, Inter and JetBrainsMono Nerd Font"
  fi
  local v; v=$(Hyprland --version 2>/dev/null | grep -oE '[0-9]+\.[0-9]+' | head -1 || true)
  [ -z "$v" ] || [ "$(printf '%s\n' 0.55 "$v" | sort -V | head -1)" = 0.55 ] || die "Hyprland $v is too old, Waddle needs 0.55 or newer. Nothing was changed."

  say "Downloading"
  tmp=$(mktemp -d); trap "rm -rf '$tmp'" EXIT
  curl -fL --progress-bar "https://codeload.github.com/$REPO/tar.gz/refs/heads/$BRANCH" -o "$tmp/waddle.tar.gz" || die "The download failed. Waddle was not installed."
  tar -xzf "$tmp/waddle.tar.gz" -C "$tmp" --strip-components=1
  [ -f "$tmp/waddle/shell.qml" ] || die "The download is not complete. Waddle was not installed."

  say "Installing"
  local flag=()
  if [ -n "$on" ]; then
    echo "  Waddle can start by itself when you log in to Hyprland. That adds one line to your Hyprland config, after a backup."
    ask "Do that?" && flag=(--enable)
  fi
  bash "$tmp/waddle/install.sh" "${flag[@]}"

  say "Done"
  [ ${#flag[@]} -gt 0 ] && echo "  Log out and pick Hyprland, or run 'waddle start' if you are in it now." || echo "  Inside Hyprland: waddle start"
  echo "  Super+Shift+E changes how anything looks, Super+F1 lists the shortcuts, 'waddle doctor' checks for missing bits."
  case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) echo "  ~/.local/bin is not in your PATH yet, so for now type ~/.local/bin/waddle";; esac
}
main "$@"

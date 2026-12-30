#!/usr/bin/env bash
# Installs the Waddle desktop for Hyprland, on any distro that has Hyprland 0.55 or newer.
#   curl -fsSL https://raw.githubusercontent.com/kovyx/waddle/main/get.sh | bash
# Options (after `bash -s --`):
#   --full     the whole setup: also the boot logo, the login screen and the terminal's colours
#   -y         don't ask anything (the boot logo and login screen only together with --full)
#   --no-on    install, but leave your Hyprland config alone
#   --lite     only what Waddle can't do without
#   --check    only say what is missing and where it would come from, change nothing
# Only functions up here, and main runs on the last line, so a download that breaks off halfway runs nothing.
set -euo pipefail
REPO=${WADDLE_REPO:-kovyx/waddle} BRANCH=${WADDLE_BRANCH:-main}
HYPR_MIN=0.55 QS_MIN=0.3
yes='' full='' on=1 lite='' check='' pm='' distro='' codename='' SUDO='' TMP=''

say() { printf '\n\e[1;35m>\e[0m \e[1m%s\e[0m\n' "$*"; }
die() { printf '\e[31m%s\e[0m\n' "$*" >&2; exit 1; }
# The script itself comes in on stdin, so questions go to the terminal
sure() { local r=; [ -n "$full" ] && return 0; [ -z "$yes" ] || return 1; read -rp "  $1 [y/N] " r < /dev/tty || return 1; [[ $r =~ ^[Yy] ]]; }        # for bigger things: only a real yes counts
ask() { local r=; [ -n "$yes" ] && return 0; read -rp "  $1 [Y/n] " r < /dev/tty || return 1; [[ ! $r =~ ^[Nn] ]]; }
# Package managers ask on the terminal too, unless -y
run() { if [ -n "$yes" ]; then "$@" < /dev/null; else "$@" < /dev/tty; fi; }
newer() { [ "$(printf '%s\n' "$2" "$1" | sort -V | head -n 1)" = "$2" ]; }        # newer HAVE WANTED
cmd() { command -v "$1" >/dev/null 2>&1; }

# --- what is there already. This looks for the programs and fonts themselves, so it does not matter how they were installed
font() { local all; all=$(fc-list : family 2>/dev/null || true); grep -q "$1" <<<"$all"; }
ver() { { "$@" --version 2>/dev/null || true; } | grep -oE '[0-9]+\.[0-9]+(\.[0-9]+)?' | sed -n 1p || true; }
have() {
  local d
  case $1 in
    hyprland) cmd Hyprland;;
    quickshell) cmd qs && newer "$(ver qs)" "$QS_MIN";;
    fontconfig) cmd fc-list;;
    symbols) font "Material Symbols Rounded";;
    inter) font "Inter";;
    nerd) font "JetBrainsMono Nerd Font";;
    papirus) for d in "$HOME/.local/share" "$HOME/.nix-profile/share" /run/current-system/sw/share /usr/local/share /usr/share; do [ -d "$d/icons/Papirus" ] && return 0; done; return 1;;
    clipboard) cmd wl-copy;;
    notify) cmd notify-send;;
    power) cmd powerprofilesctl || cmd tuned-ppd || [ -x /usr/sbin/tuned-ppd ] || cmd tlp;;         # TLP and power-profiles-daemon can't live together
    # Parts of Qt that some distros pack separately
    effects) qml QtQuick/Effects;;
    shapes) qml QtQuick/Shapes;;
    video) qml QtMultimedia;;
    formats) qtfile plugins/imageformats/libqwebp.so;;
    *) cmd "$1";;
  esac
}
qtfile() { local d; for d in /usr/lib/qt6 /usr/lib64/qt6 /usr/lib/*-linux-gnu*/qt6 "$HOME/.nix-profile/lib/qt-6" /run/current-system/sw/lib/qt-6; do [ -e "$d/$1" ] && return 0; done; return 1; }
qml() { qtfile "qml/$1/qmldir"; }

# --- what it is called here. Nothing means this distro does not have it
name() {
  case $pm:$1 in
    # Hyprland itself, where it is in the normal packages
    dnf:hyprland) [ "$distro" = openmandriva ] && echo hyprland;;
    xbps:hyprland|emerge:hyprland|nix:hyprland) ;;
    zypper:quickshell) [ "$distro" = opensuse-tumbleweed ] && echo quickshell;;
    emerge:quickshell) echo gui-apps/quickshell;;
    pacman:symbols) echo ttf-material-symbols-variable;;
    *:symbols) ;;
    pacman:nerd) echo ttf-jetbrains-mono-nerd;;
    *:nerd) ;;
    pacman:inter) echo inter-font;;
    apt:inter) echo fonts-inter;;
    dnf:inter) [ "$distro" = openmandriva ] || echo rsms-inter-fonts;;
    zypper:inter) echo inter-fonts;;
    xbps:inter) echo font-inter;;
    *:inter) ;;
    emerge:jq|emerge:cliphist|emerge:brightnessctl) echo "app-misc/$1";;
    emerge:grim|emerge:wf-recorder|emerge:swappy) echo "gui-apps/$1";;
    emerge:clipboard) echo gui-apps/wl-clipboard;;
    emerge:kitty) echo x11-terms/kitty;;
    emerge:papirus) echo x11-themes/papirus-icon-theme;;
    emerge:cava) echo media-sound/cava;;
    emerge:notify) echo x11-libs/libnotify;;
    emerge:power) echo sys-power/power-profiles-daemon;;
    emerge:fontconfig) echo media-libs/fontconfig;;
    emerge:hyprpicker|emerge:hyprsunset) ;;
    apt:effects) echo qml6-module-qtquick-effects;;
    apt:shapes) echo qml6-module-qtquick-shapes;;
    apt:video) echo qml6-module-qtmultimedia;;
    apt:formats) echo qt6-image-formats-plugins;;
    pacman:video|xbps:video|eopkg:video) echo qt6-multimedia;;
    pacman:formats|xbps:formats|eopkg:formats) echo qt6-imageformats;;
    dnf:video) echo qt6-qtmultimedia;;
    dnf:formats) echo qt6-qtimageformats;;
    zypper:video) echo qt6-multimedia-imports;;
    zypper:formats) echo qt6-imageformats;;
    emerge:video) echo dev-qt/qtmultimedia;;
    emerge:formats) echo dev-qt/qtimageformats;;
    *:effects|*:shapes) ;;
    apt:notify) [ "$distro" = altlinux ] && echo libnotify || echo libnotify-bin;;
    zypper:notify) echo libnotify-tools;;
    *:notify) echo libnotify;;
    dnf:power) [ "$distro" = fedora ] && echo tuned-ppd || echo power-profiles-daemon;;
    *:power) echo power-profiles-daemon;;
    *:clipboard) echo wl-clipboard;;
    *:papirus) echo papirus-icon-theme;;
    *) echo "$1";;
  esac
  return 0
}

find_distro() {
  distro=$(. /etc/os-release 2>/dev/null; echo "${ID:-unknown}"); codename=$(. /etc/os-release 2>/dev/null; echo "${VERSION_CODENAME:-}")
  local p
  if [ -e /etc/NIXOS ] || [ "$distro" = nixos ]; then pm=nix
  elif [ -e /run/ostree-booted ]; then pm=ostree
  else for p in pacman apt-get dnf zypper xbps-install emerge eopkg; do cmd "$p" && { pm=${p%-get}; pm=${pm%-install}; break; }; done; fi
  SUDO=$(command -v sudo || command -v doas || true)
}

# Is this package really in the repositories?
offered() {
  case $pm in
    pacman) pacman -Si "$1" >/dev/null 2>&1;;
    apt) local c; c=$(LC_ALL=C apt-cache policy "$1" 2>/dev/null || true); grep -q 'Candidate: [^(]' <<<"$c";;
    dnf) [ -n "$(dnf -q repoquery --qf '%{name}\n' "$1" 2>/dev/null || true)" ];;
    zypper) zypper -n search -x "$1" >/dev/null 2>&1;;
    xbps) xbps-query -R "$1" >/dev/null 2>&1;;
    eopkg) eopkg info "$1" 2>/dev/null | grep -q .;;
    emerge) compgen -G "/var/db/repos/*/$1" >/dev/null;;
    *) return 0;;
  esac
}
refresh() {
  case $pm in
    pacman) compgen -G "/var/lib/pacman/sync/*.db" >/dev/null || $SUDO pacman -Sy;;        # only when there is no list at all, so never half an update
    apt) $SUDO apt-get update -q;;
    zypper) $SUDO zypper -n --gpg-auto-import-keys refresh;;
    xbps) $SUDO xbps-install -S;;
    eopkg) $SUDO eopkg update-repo;;
  esac
}
add() {        # packages...
  local y=(); [ $# -gt 0 ] || return 0
  case $pm in
    pacman) [ -n "$yes" ] && y=(--noconfirm); run $SUDO pacman -S --needed "${y[@]}" "$@";;
    apt) [ -n "$yes" ] && y=(-y); [ -n "${BACKPORTS:-}" ] && y+=(-t "$BACKPORTS"); run $SUDO apt-get install "${y[@]}" "$@";;
    dnf) [ -n "$yes" ] && y=(-y); run $SUDO dnf install "${y[@]}" "$@";;
    zypper) [ -n "$yes" ] && y=(-n); run $SUDO zypper "${y[@]}" install "$@";;
    xbps) [ -n "$yes" ] && y=(-y); run $SUDO xbps-install "${y[@]}" "$@";;
    eopkg) [ -n "$yes" ] && y=(-y); run $SUDO eopkg install "${y[@]}" "$@";;
    emerge) [ -n "$yes" ] || y=(--ask); run $SUDO emerge "${y[@]}" --noreplace --autounmask=y --autounmask-keep-keywords=n --autounmask-continue=y "$@";;
  esac
}

# Quickshell is not in every distro's own packages (or too old there). These are the places that have it.
extra_source() {
  case $distro:$pm in
    fedora:dnf)
      echo "  Fedora's own Quickshell is too old. The 'danklinux' COPR has a new one. It is made by the DankMaterialShell people, not by Fedora."
      ask "Turn on the COPR avengemedia/danklinux?" || return 1
      dnf copr --help >/dev/null 2>&1 || run $SUDO dnf -y install 'dnf-command(copr)'
      run $SUDO dnf -y copr enable avengemedia/danklinux;;
    opensuse-tumbleweed:zypper)
      echo "  openSUSE has no Quickshell of its own yet. The build service project 'home:AvengeMedia:danklinux' does. It is made by the DankMaterialShell people, not by openSUSE."
      ask "Add that repository?" || return 1
      $SUDO zypper -n lr danklinux >/dev/null 2>&1 || run $SUDO zypper -n addrepo -f "https://download.opensuse.org/repositories/home:/AvengeMedia:/danklinux/openSUSE_Tumbleweed/" danklinux;;
    gentoo:emerge)
      [ -d /var/db/repos/guru ] && return 0
      echo "  Quickshell is in GURU, Gentoo's repository run by its users."
      ask "Turn on GURU?" || return 1
      cmd git || run $SUDO emerge --noreplace dev-vcs/git
      cmd eselect && eselect repository list >/dev/null 2>&1 || run $SUDO emerge --noreplace app-eselect/eselect-repository
      run $SUDO eselect repository enable guru; run $SUDO emaint sync -r guru;;
    debian:apt)
      [ "$codename" = trixie ] || return 0
      echo "  Debian 13 has Hyprland and Quickshell in trixie-backports, Debian's own repository for newer packages."
      BACKPORTS=trixie-backports; local c; c=$(LC_ALL=C apt-cache policy 2>/dev/null || true); grep -q trixie-backports <<<"$c" && return 0
      ask "Turn on trixie-backports?" || return 1
      echo "deb http://deb.debian.org/debian trixie-backports main" | $SUDO tee /etc/apt/sources.list.d/trixie-backports.list >/dev/null;;
  esac
}

# Fonts some distros don't have, straight from the people who make them. Fixed versions, checked before use, only for you.
fetch() { curl -fsSL "$1" -o "$2" || die "Downloading $1 failed. Run this again to try once more."; echo "$3  $2" | sha256sum -c >/dev/null 2>&1 || die "$1 is not what it should be, so it was thrown away. Waddle was not installed."; }
fetch_fonts() {
  local dir=${XDG_DATA_HOME:-$HOME/.local/share}/fonts/waddle f; mkdir -p "$dir"
  for f in "$@"; do case $f in
    symbols) echo "  Material Symbols (15 MB)"; fetch "https://raw.githubusercontent.com/google/material-design-icons/10ecc14790612ca8fd164e3f4ffe9c16fc50d5b7/variablefont/MaterialSymbolsRounded%5BFILL%2CGRAD%2Copsz%2Cwght%5D.ttf" "$TMP/s.ttf" 7e74e36533ccee12c2b81e75bfcf3ccf123d3bb7e7e46d65d94445f23db0c97c; mv "$TMP/s.ttf" "$dir/MaterialSymbolsRounded.ttf";;
    inter) echo "  Inter (1 MB)"; fetch "https://raw.githubusercontent.com/google/fonts/dbfdcd6cf817c18d0ea706577a40d9c490f2d821/ofl/inter/Inter%5Bopsz%2Cwght%5D.ttf" "$TMP/i.ttf" 29160a80ff49ddcab2c97711247e08b1fab27a484a329ce8b813d820dc559031; mv "$TMP/i.ttf" "$dir/Inter.ttf";;
    nerd) echo "  JetBrainsMono Nerd Font (7 MB)"; fetch "https://github.com/ryanoasis/nerd-fonts/releases/download/v3.5.1/JetBrainsMono.tar.xz" "$TMP/n.tar.xz" 04d5e8f903693f9dd13e16f867e994834e681eb3c72c0d337a770dcda09010cf
      mkdir -p "$TMP/n" && tar -xJf "$TMP/n.tar.xz" -C "$TMP/n" || die "Unpacking the font needs xz. Install it and run this again."; mv "$TMP"/n/JetBrainsMonoNerdFont-*.ttf "$dir/";;
  esac; done
  fc-cache -f "$dir"
}

packages() {
  local need=(hyprland quickshell jq fontconfig symbols inter nerd) nice=(video formats kitty papirus grim clipboard cliphist brightnessctl hyprpicker hyprsunset wf-recorder swappy cava notify power)
  local t p want=() miss=() pk=() none=() fonts=()
  [ "$pm" != apt ] || need+=(effects shapes)
  [ -n "$lite" ] || need+=("${nice[@]}")
  if [ "$pm" = nix ]; then need=("${need[@]/#video/}"); need=("${need[@]/#formats/}"); fi        # Nix wires Qt up itself
  for t in "${need[@]}"; do [ -z "$t" ] || have "$t" || miss+=("$t"); done
  [ ${#miss[@]} -gt 0 ] || { echo "  Everything it needs is here already."; return 0; }
  local list=" ${miss[*]} "

  # Things to know before anything is changed
  if [[ $list == *" hyprland "* ]] && [ -z "$(name hyprland)" ]; then
    [ "$pm" = nix ] && die "Turn on Hyprland first: programs.hyprland.enable = true; in your NixOS configuration. Nothing was changed."
    die "Hyprland is not in this distro's own packages, so install it first (https://wiki.hypr.land has the ways to do that) and run this again. Nothing was changed."
  fi
  case $pm in
    ''|ostree) [ -z "$check" ] || { echo "  Missing: ${miss[*]}"; return 0; }
      local hard=(); for t in hyprland quickshell jq fontconfig; do [[ $list == *" $t "* ]] && hard+=("$t"); done
      if [ ${#hard[@]} -gt 0 ]; then
        [ "$pm" = ostree ] && die "This is an image-based system, so packages are yours to add (rpm-ostree install, or a different image). Missing: ${hard[*]}. Quickshell must be $QS_MIN or newer. Nothing was changed."
        die "Waddle doesn't know this distro's package manager. Install these yourself and run this again: ${hard[*]}. Quickshell must be $QS_MIN or newer. Nothing was changed."
      fi;;
  esac

  say "Missing"
  for t in "${miss[@]}"; do p=$(name "$t"); case $t:$p in symbols:|inter:|nerd:) fonts+=("$t");; *:) none+=("$t");; *) want+=("$t"); pk+=("$p");; esac; done
  [[ " ${none[*]} " != *" quickshell "* ]] || [ -z "$pm" ] || die "  $distro has no Quickshell. Install Quickshell $QS_MIN or newer yourself (https://quickshell.org) and run this again. Nothing was changed."
  if [ -n "$pm" ] && [ "$pm" != ostree ]; then
    [ ${#pk[@]} = 0 ] || printf '  From %s: %s\n' "$distro" "${pk[*]}"
  else none=("${want[@]}" "${none[@]}"); pk=(); want=(); fi
  [ ${#fonts[@]} = 0 ] || echo "  Fonts, downloaded for you only: ${fonts[*]}"
  [ ${#none[@]} = 0 ] || echo "  Not packaged here, so these parts of Waddle stay hidden: ${none[*]}"
  [ -z "$check" ] || return 0

  if [ "$pm" = nix ]; then
    echo "  They go into your own profile. To have them in your NixOS configuration instead, see the README."
    ask "Install them with nix profile?" || die "Stopped. Nothing was changed."
    local nx=(nix --extra-experimental-features "nix-command flakes")
    "${nx[@]}" profile install --no-write-lock-file "github:$REPO/$BRANCH" || die "Nix could not install them. Waddle was not installed."
    export PATH="$HOME/.nix-profile/bin:${XDG_STATE_HOME:-$HOME/.local/state}/nix/profile/bin:$PATH"
  elif [ ${#pk[@]} -gt 0 ]; then
    ask "Install them${SUDO:+ with ${SUDO##*/}}?" || die "Stopped. Nothing was changed."
    [ -n "$SUDO" ] || die "This needs sudo or doas to install packages. Nothing was changed."
    if [[ $list == *" quickshell "* ]] || [ "$distro:$codename" = debian:trixie ]; then extra_source || die "Without Quickshell there is no Waddle. Stopped."; fi
    refresh || die "The list of packages could not be refreshed. Waddle was not installed."
    local ok=() i; none=()
    for i in "${!pk[@]}"; do if offered "${pk[$i]}"; then ok+=("${pk[$i]}"); else case ${want[$i]} in symbols|inter|nerd) fonts+=("${want[$i]}");; *) none+=("${want[$i]}");; esac; fi; done
    for t in hyprland quickshell jq fontconfig; do [[ " ${none[*]} " == *" $t "* ]] && die "$distro has no $t in its packages. Install $t yourself and run this again. No packages were installed."; done
    if [ "$pm" = apt ] && [[ $list == *" hyprland "* ]]; then       # some releases only have an old one
      p=$(LC_ALL=C apt-cache policy hyprland | sed -n 's/^ *Candidate: *\([0-9]*:\)\{0,1\}//p'); [ -n "${BACKPORTS:-}" ] || newer "$p" "$HYPR_MIN" || die "This release has Hyprland $p, and Waddle needs $HYPR_MIN or newer. A newer release of $distro has it. No packages were installed."
    fi
    [ ${#none[@]} = 0 ] || echo "  Not packaged here, so these parts of Waddle stay hidden: ${none[*]}"
    add "${ok[@]}" || die "The packages could not be installed (the reason is above). Often it helps to bring the system up to date first. Waddle was not installed."
  fi
  [ ${#fonts[@]} = 0 ] || { say "Fonts"; fetch_fonts "${fonts[@]}"; }
}

# The parts outside the shell itself. Whatever happens here, Waddle is installed already
extras() {
  local dest=${XDG_CONFIG_HOME:-$HOME/.config}/quickshell/waddle conf=${XDG_CONFIG_HOME:-$HOME/.config}/kitty/kitty.conf can='' r=0 miss=()
  if cmd kitty && ! grep -qs 'waddle/kitty-colors.conf' "$conf"; then
    say "Terminal"; if ask "Let the kitty terminal use your wallpaper's colours?"; then bash "$dest/bin/waddle" kitty on || true; fi
  fi
  if [ -d /usr/share/waddle-login ]; then
    say "Boot logo and login screen"
    if ask "Update them too?"; then run $SUDO bash "$dest/login/setup.sh" update || echo "  They were not updated. Later: waddle login update"; fi
    return 0
  fi
  if [ "$pm" != pacman ] || ! cmd systemctl; then [ -z "$full" ] || { say "Boot logo and login screen"; echo "  Left out: they only work on Arch and its relatives so far. Everything else is installed."; }; return 0; fi
  if [ -n "$yes" ] && [ -z "$full" ]; then return 0; fi
  say "Boot logo and login screen"
  echo "  This changes how your computer starts: an animated logo instead of the GRUB menu and boot text, and Waddle's login screen."
  echo "  It checks your computer first, keeps your old boot image in the menu (tap F4), and 'waddle login remove' puts everything back."
  sure "Do you want that too?" || { echo "  Left out. Later: waddle login install"; return 0; }
  can=$(run $SUDO bash "$dest/login/setup.sh" can) || r=$?
  case $r in 0|2) echo "  Your computer can have: $can.";; *) echo "  Left out: ${can:-the check did not run}"; return 0;; esac
  cmd greetd || miss+=(greetd); if [ "$r" = 0 ]; then cmd plymouth || miss+=(plymouth); cmd objcopy || miss+=(binutils); fi
  if [ ${#miss[@]} -gt 0 ]; then echo "  Needs: ${miss[*]}"; add "${miss[@]}" || { echo "  Left out: the packages could not be installed."; return 0; }; fi
  run $SUDO bash "$dest/login/setup.sh" install || echo "  That did not work, the reason is above. Waddle itself is installed."
}

main() {
  local a v
  for a in "$@"; do case "$a" in --full) full=1;; -y|--yes) yes=1;; --no-on) on=;; --lite) lite=1;; --check) check=1;; *) echo "Unknown option $a (--full, -y, --no-on, --lite, --check)"; exit 1;; esac; done
  [ "$(id -u)" != 0 ] || die "Run this as yourself, not as root. It asks for sudo when it needs it."
  [ -n "$yes$check" ] || { : < /dev/tty; } 2>/dev/null || die "Nobody here to answer questions. Add -y to say yes to everything. Nothing was changed."
  cmd curl && cmd tar || die "This needs curl and tar."
  find_distro
  v=$(ver Hyprland); [ -z "$v" ] || newer "$v" "$HYPR_MIN" || die "Hyprland $v is too old, Waddle needs $HYPR_MIN or newer. Nothing was changed."
  TMP=$(mktemp -d); trap 'rm -rf "${TMP:?}"' EXIT

  packages
  [ -z "$check" ] || return 0
  v=$(ver Hyprland); [ -z "$v" ] || newer "$v" "$HYPR_MIN" || die "This distro's Hyprland is $v, and Waddle needs $HYPR_MIN or newer. Waddle was not installed."
  v=$(ver qs); have quickshell || die "Quickshell $QS_MIN or newer is needed, and this is ${v:-missing}. Waddle was not installed."

  say "Downloading"
  curl -fsSL "https://codeload.github.com/$REPO/tar.gz/$BRANCH" -o "$TMP/waddle.tar.gz" || die "The download failed. Waddle was not installed."
  tar -xzf "$TMP/waddle.tar.gz" -C "$TMP" --strip-components=1
  [ -f "$TMP/waddle/shell.qml" ] || die "The download is not complete. Waddle was not installed."

  say "Installing"
  local flag=()
  if [ -n "$on" ]; then
    echo "  Waddle can start by itself when you log in to Hyprland. That adds one line to your Hyprland config, after a backup."
    ask "Do that?" && flag=(--enable)
  fi
  bash "$TMP/waddle/install.sh" "${flag[@]}"
  extras

  say "Done"
  [ ${#flag[@]} -gt 0 ] && echo "  Log out and pick Hyprland, or run 'waddle start' if you are in it now." || echo "  Inside Hyprland: waddle start"
  echo "  Super+Shift+E changes how anything looks, Super+F1 lists the shortcuts, 'waddle doctor' checks for missing bits."
  case ":$PATH:" in *":$HOME/.local/bin:"*) ;; *) echo "  ~/.local/bin is not in your PATH yet, so for now type ~/.local/bin/waddle";; esac
}
main "$@"

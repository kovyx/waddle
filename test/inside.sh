#!/usr/bin/env bash
# Runs as root inside a distro's container (see distro.sh): get the basics, become an ordinary user, run the real installer.
set -e; . /etc/os-release; echo "== $PRETTY_NAME"
stub() { printf '#!/usr/bin/env bash\ncase $1 in --version) echo "Hyprland 0.57.2";; *) echo "config ok";; esac\n' > /usr/bin/Hyprland; chmod 755 /usr/bin/Hyprland; echo "(this distro doesn't package Hyprland, so it gets a pretend one)"; }
case $1 in
  pacman) pacman -Syu --noconfirm --needed sudo gcc sway dbus >/dev/null;;
  apt) export DEBIAN_FRONTEND=noninteractive; apt-get update -q >/dev/null; apt-get install -y sudo curl xz-utils gcc libpam0g-dev sway dbus-daemon login ca-certificates >/dev/null;;
  dnf) dnf -y install sudo curl tar xz gcc pam-devel sway dbus-daemon util-linux >/dev/null; stub;;
  zypper) zypper -n install sudo curl tar xz gzip gcc pam-devel sway dbus-1 util-linux findutils gawk >/dev/null;;
  xbps) xbps-install -Syu xbps >/dev/null; xbps-install -Syu sudo curl tar xz bash gcc pam-devel sway dbus shadow util-linux >/dev/null; stub;;
esac
useradd -m tux 2>/dev/null || true; echo "tux:right-one" | chpasswd; mkdir -p /etc/sudoers.d; echo "tux ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/tux; chmod 440 /etc/sudoers.d/tux
cp "$(command -v sway)" /usr/local/bin/sway        # a copy without its real-time right, which containers refuse
gcc -o /tmp/pam /w/test/pam.c -lpam; chmod 755 /tmp/pam
as() { su tux -s /bin/bash -c "cd; export PATH=\$HOME/.local/bin:/usr/local/bin:/usr/bin:/usr/sbin; export WADDLE_REPO='$WADDLE_REPO' WADDLE_BRANCH='$WADDLE_BRANCH'; $1"; }
as "bash /w/get.sh --check"
as "bash -s -- -y < /w/get.sh" > /tmp/log 2>&1 || { tail -40 /tmp/log; echo "INSTALLER FAILED"; exit 1; }
grep -vE "^(Get|Unpacking|Selecting|Preparing|Setting up|Processing)|^\(|%" /tmp/log | tail -22
echo "== versions"; as "qs --version; Hyprland --version | sed -n 1p; waddle doctor || true; waddle updates; waddle _packages; waddle _sound complete || true"
echo "== again"; as "bash -s -- -y < /w/get.sh" | tail -8
echo "== lock"; R=; for f in login system-auth common-auth; do [ -f /etc/pam.d/$f ] && { R=$f; break; }; done; echo "rules: $R"
a=$(as "/tmp/pam '$R' tux right-one" || true); b=$(as "/tmp/pam '$R' tux wrong-one" || true); echo "right password: $a, wrong password: $b"; [ "$a $b" = "open closed" ]
echo "== shell"; as "bash /w/test/shell.sh"
echo "== uninstall"; as "~/.config/quickshell/waddle/uninstall.sh --purge; ls ~/.config/quickshell"; echo "ALL GOOD"

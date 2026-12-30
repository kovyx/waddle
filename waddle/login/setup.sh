#!/usr/bin/env bash
# Waddle's boot and login screen.
#   sudo ./setup.sh install     hide GRUB, show the animated logo, use Waddle's login screen
#   sudo ./setup.sh remove      put everything back
#   sudo ./setup.sh update      only refresh the login screen's files
#   sudo ./setup.sh can         say what would work on this computer, change nothing
# Everything is added as separate files. The few files that have to change are backed up first, in /var/lib/waddle-login/undo.
set -u
SRC=$(dirname "$(dirname "$(realpath "$0")")"); APP=/usr/share/waddle-login; VAR=/var/lib/waddle-login; UNDO=$VAR/undo; THEME=/usr/share/plymouth/themes/waddle-arch
WHO=${SUDO_USER:-${DOAS_USER:-}}; OLD=/boot/EFI/waddle/arch-before.efi
say(){ printf '\e[1m%s\e[0m\n' "$*"; }; die(){ printf '\e[31m%s\e[0m\n' "$*" >&2; exit 1; }
[ "$(id -u)" = 0 ] || die "Run this with sudo."
preset(){ local p; for p in /etc/mkinitcpio.d/*.preset; do [ -f "$p" ] && { echo "$p"; return; }; done; return 1; }
uki(){ ( . "$1"; echo "${default_uki:-}" ); }
keep(){ mkdir -p "$UNDO$(dirname "$1")"; [ -e "$UNDO$1" ] || cp -p "$1" "$UNDO$1"; }        # first version only, so a second install never overwrites the original
back(){ [ -e "$UNDO$1" ] && cp -p "$UNDO$1" "$1"; }
section(){ objcopy -O binary --only-section="$2" "$1" /dev/stdout 2>/dev/null | tr -d '\0'; }

inside(){ local f; f=$(mktemp); objcopy -O binary --only-section=.initrd "$1" "$f" 2>/dev/null; lsinitcpio "$f" 2>/dev/null; rm -f "$f"; }      # files in a boot image

# Why the login screen can't go on this computer. Says nothing if it can.
no_login(){
  command -v pacman >/dev/null && command -v systemctl >/dev/null || { echo "The login screen only works on Arch and its relatives with systemd so far."; return; }
  local c; for c in Hyprland start-hyprland qs jq runuser; do command -v $c >/dev/null || { echo "$c is missing."; return; }; done
  [ -n "$WHO" ] && [ "$WHO" != root ] || echo "Start this with sudo from your own account."
}
# Why the boot logo can't. It only goes on computers that start in a way this script knows and can check.
no_boot(){
  local c P U size free fs
  for c in mkinitcpio lsinitcpio grub-mkconfig grub-script-check grub-probe; do command -v $c >/dev/null || { echo "it needs GRUB and mkinitcpio, and $c is not there"; return; }; done
  P=$(preset) || { echo "there is no mkinitcpio preset"; return; }
  U=$(uki "$P"); [ -n "$U" ] && [ -f "$U" ] || { echo "it needs one bundled kernel file (UKI), and this computer starts another way"; return; }
  fs=$(findmnt -no FSTYPE /boot); [[ $U == /boot/* && $fs == vfat ]] || { echo "the kernel file is not on an EFI partition at /boot"; return; }
  [ -f /boot/grub/grub.cfg ] || { echo "there is no /boot/grub/grub.cfg"; return; }
  # Without this file the boot settings come from the running system, and adding ours would lose the disk to start from
  grep -qsE '(^| )root=' /etc/kernel/cmdline || { echo "the disk to start from (root=) is not in /etc/kernel/cmdline"; return; }
  grep -qE '^[^#]*(cmdline=|--cmdline)' "$P" && { echo "$P has its own boot settings"; return; }
  [ "$(od -An -tu1 -j4 -N1 /sys/firmware/efi/efivars/SecureBoot-* 2>/dev/null | tr -d ' ')" != 1 ] || { echo "Secure Boot is on"; return; }
  size=$(stat -c %s "$U"); free=$(df --output=avail -B1 /boot | tail -1)
  [ "$free" -gt $((size * 2 + 50000000)) ] || echo "there is not enough room on /boot"
}
BOOT=
check(){
  say "Checking"; local why
  why=$(no_login); [ -z "$why" ] || die "$why Nothing was changed."
  command -v greetd >/dev/null && getent passwd greeter >/dev/null || die "greetd is missing. Nothing was changed."
  why=$(no_boot)
  if [ -z "$why" ]; then command -v plymouth >/dev/null && command -v objcopy >/dev/null || why="plymouth or binutils is missing"; fi
  if [ -z "$why" ]; then BOOT=1; else echo "  Only the login screen: the boot logo is left out, because $why."; fi
}
files(){
  rm -rf "${APP:?}.new"; cp -r --no-preserve=ownership "$SRC" "$APP.new"; chown -R root:root "$APP.new"; chmod -R u=rwX,go=rX "$APP.new"; chmod 755 "$APP.new"/login/{setup.sh,greeter,sync,session}
  local f; for f in login.qml login/greeter login/session login/hyprland.lua login/sync login/splash.bmp login/plymouth/waddle-arch/loop-0.png config/Config.qml; do [ -s "$APP.new/$f" ] || die "Copying the files failed ($f is missing). Nothing was switched over."; done
  rm -rf "${APP:?}"; mv "$APP.new" "$APP" || die "Copying the files failed. Nothing was switched over."
  mkdir -p "$VAR/look" "$VAR/home"; chown "$WHO": "$VAR/look"; chown greeter:greeter "$VAR/home"; chmod 755 "$VAR" "$VAR/look"; chmod 700 "$VAR/home"
}
grubcfg(){       # writes a new menu, and only uses it if it is sound
  local new=/boot/grub/grub.cfg.waddle-new
  grub-mkconfig -o "$new" >/dev/null 2>&1 && grub-script-check "$new" || { rm -f "$new"; return 1; }
  if [ "$1" = on ]; then grep -q "waddle-arch" "$new" && grep -q "timeout_style=hidden" "$new" || { rm -f "$new"; return 1; }; fi
  mv "$new" /boot/grub/grub.cfg
}
image(){         # builds the boot image and checks it before trusting it
  local U=$1 want=$2 tmp r
  mkinitcpio -P >"$VAR/build.log" 2>&1 || return 1
  [ "$(stat -c %s "$U")" -gt 15000000 ] || return 1
  local w now; now=" $(section "$U" .cmdline | tr -s '\n' ' ') "; [[ $now == *" root="* ]] || return 1
  [ "$want" = logo ] || return 0
  for w in $(section "$OLD" .cmdline); do [[ $now == *" $w "* ]] || return 1; done       # every boot setting that worked is still there
  [[ $now == *" splash "* ]] || return 1
  tmp=$(mktemp); inside "$U" > "$tmp"; r=0
  grep -q "plymouthd$" "$tmp" && grep -q "waddle-arch/loop-0.png" "$tmp" || r=1
  # every disk, file system and keyboard driver of the old image has to be in the new one too
  local need='kernel/(fs|drivers/(ata|scsi|nvme|mmc|hid|md|input|usb/(host|storage)))/'
  [ -z "$(comm -23 <(inside "$OLD" | grep -E "$need" | sort -u) <(sort -u "$tmp"))" ] || r=1
  rm -f "$tmp"; return $r
}
bootfiles_off(){
  rm -f /etc/cmdline.d/waddle.conf /etc/mkinitcpio.conf.d/waddle.conf; rmdir /etc/cmdline.d 2>/dev/null
  back "$(preset)"; back /etc/plymouth/plymouthd.conf; rm -rf "${THEME:?}"
}
boot_on(){
  local P U id; P=$(preset); U=$(uki "$P")
  say "Boot screen"
  keep "$P" && keep /etc/plymouth/plymouthd.conf && keep /boot/grub/grub.cfg || die "Could not back up the boot settings. The boot screen was not changed."
  mkdir -p /boot/EFI/waddle
  # the image that boots right now, unless it already is one of ours
  [ -e /etc/cmdline.d/waddle.conf ] && [ -f "$OLD" ] || cp "$U" "$OLD" || die "Could not back up the boot image. The boot screen was not changed."
  rm -rf "${THEME:?}"; cp -r "$APP/login/plymouth/waddle-arch" "$THEME"
  printf '[Daemon]\nTheme=waddle-arch\nShowDelay=0\nDeviceTimeout=8\n' > /etc/plymouth/plymouthd.conf
  mkdir -p /etc/cmdline.d /etc/mkinitcpio.conf.d /etc/default/grub.d
  echo "quiet splash loglevel=3 rd.udev.log_level=3 systemd.show_status=auto" > /etc/cmdline.d/waddle.conf
  cat > /etc/mkinitcpio.conf.d/waddle.conf <<'X'
# Waddle: start the boot logo as early as possible (right after udev or systemd)
if [[ " ${HOOKS[*]} " != *" plymouth "* ]]; then
  _w=(); for _h in "${HOOKS[@]}"; do _w+=("$_h"); [[ $_h == udev || $_h == systemd ]] && _w+=(plymouth); done
  HOOKS=("${_w[@]}"); unset _w _h
fi
X
  if grep -q -- '--splash' "$P"; then sed -i "s#--splash [^\" ]*#--splash $APP/login/splash.bmp#" "$P"
  elif ! grep -q '^default_options=' "$P"; then echo "default_options=\"--splash $APP/login/splash.bmp\"" >> "$P"; fi
  echo "  building the boot image, this takes a minute"
  if ! image "$U" logo; then
    cp "$OLD" "$U"; bootfiles_off; die "The new boot image did not pass its checks, so your old one was put back. Details: $VAR/build.log"
  fi
  say "GRUB"
  id=$(grub-probe --target=fs_uuid /boot)
  cat > /etc/default/grub.d/waddle.cfg <<X
# Waddle: no menu. Tap F4 right after the maker logo to see it.
GRUB_TIMEOUT=1
GRUB_TIMEOUT_STYLE=hidden
GRUB_DEFAULT=waddle-arch
X
  cat > /etc/grub.d/06_waddle <<X
#!/bin/sh
cat <<'M'
menuentry 'Arch Linux' --class arch --id waddle-arch {
  insmod part_gpt
  insmod fat
  insmod chain
  search --no-floppy --fs-uuid --set=root $id
  chainloader ${U#/boot}
}
menuentry 'Arch Linux, the way it was before the boot logo' --class arch --id waddle-before {
  insmod part_gpt
  insmod fat
  insmod chain
  search --no-floppy --fs-uuid --set=root $id
  chainloader ${OLD#/boot}
}
M
X
  chmod 755 /etc/grub.d/06_waddle
  if ! grubcfg on; then rm -f /etc/default/grub.d/waddle.cfg /etc/grub.d/06_waddle; echo "  The new menu did not pass its checks, so GRUB was left as it was."; fi
}
boot_off(){
  local P U; P=$(preset); U=$(uki "$P")
  [ -d "$UNDO/etc/mkinitcpio.d" ] || return 0      # the boot part was never set up
  say "Boot screen"; rm -f /etc/default/grub.d/waddle.cfg /etc/grub.d/06_waddle; rmdir /etc/default/grub.d 2>/dev/null
  bootfiles_off
  echo "  building the boot image, this takes a minute"
  image "$U" plain || { [ -f "$OLD" ] && cp "$OLD" "$U"; echo "  Building failed, your saved boot image was put back instead."; }
  grubcfg off || back /boot/grub/grub.cfg
  rm -f "$OLD"; rmdir /boot/EFI/waddle 2>/dev/null
}
login_on(){
  say "Login screen"
  keep /etc/greetd/config.toml && keep /etc/pam.d/greetd || die "Could not back up the login settings. Nothing was switched over."
  if [ ! -e "$UNDO/units" ]; then
    readlink -f /etc/systemd/system/display-manager.service > "$UNDO/dm"
    ls /etc/systemd/system/*.wants 2>/dev/null | grep -E '^ly(@.+)?\.service$' | sort -u > "$UNDO/units"
  fi
  cat > /etc/greetd/config.toml <<X
# Waddle's login screen. "waddle login remove" puts the old file back.
[terminal]
vt = 1

[default_session]
command = "$APP/login/greeter"
user = "greeter"
X
  # ly unlocked the KDE wallet at login, so this does too
  if ! grep -q kwallet /etc/pam.d/greetd && [ -e /usr/lib/security/pam_kwallet5.so ]; then
    printf '%s\n' '-auth       optional     pam_kwallet5.so' '-session    optional     pam_kwallet5.so auto_start' >> /etc/pam.d/greetd
  fi
  mkdir -p /etc/systemd/system/plymouth-quit.service.d
  printf '# Waddle: leave the logo on the screen until the login screen is there\n[Service]\nExecStart=\nExecStart=-/usr/bin/plymouth quit --retain-splash\n' > /etc/systemd/system/plymouth-quit.service.d/waddle.conf
  local u; while read -r u; do systemctl disable "$u" >/dev/null 2>&1; done < "$UNDO/units"
  systemctl enable --force greetd.service >/dev/null 2>&1
  systemctl daemon-reload 2>/dev/null
  if [ "$(basename "$(readlink -f /etc/systemd/system/display-manager.service)")" != greetd.service ]; then login_off; die "greetd could not be enabled, so your old login was put back."; fi
}
login_off(){
  say "Login screen"; back /etc/greetd/config.toml; back /etc/pam.d/greetd
  rm -f /etc/systemd/system/plymouth-quit.service.d/waddle.conf; rmdir /etc/systemd/system/plymouth-quit.service.d 2>/dev/null
  local u d; d=$(basename "$(cat "$UNDO/dm" 2>/dev/null)" 2>/dev/null)
  # "display-manager.service" itself means there was none before
  case $d in greetd.service) ;; ''|display-manager.service) systemctl disable greetd.service >/dev/null 2>&1;; *) systemctl disable greetd.service >/dev/null 2>&1; systemctl enable --force "$d" >/dev/null 2>&1;; esac
  [ -e "$UNDO/units" ] && while read -r u; do systemctl enable "$u" >/dev/null 2>&1; done < "$UNDO/units"
  systemctl daemon-reload 2>/dev/null
}
sync_look(){ runuser -u "$WHO" -- "$APP/login/sync" || echo "  Your wallpaper will be copied the next time Waddle starts."; }

case ${1:-} in
install) check; say "Files"; files; sync_look; login_on; [ -z "$BOOT" ] || boot_on; say "Done. Restart to see it."; echo "Undo: waddle login remove${BOOT:+      Boot menu: tap F4 right after the maker logo}";;
can) why=$(no_login); [ -z "$why" ] || { echo "$why"; exit 1; }; why=$(no_boot); [ -z "$why" ] && echo "boot logo and login screen" || { echo "only the login screen, because $why"; exit 2; };;
update) [ -d "$APP" ] || die "Not installed yet."; [ -n "$WHO" ] || die "Start this with sudo from your own account."; files; sync_look; say "The login screen was updated.";;
remove) [ -d "$UNDO" ] || die "Waddle's login screen is not installed."; login_off; boot_off; rm -rf "${APP:?}" "${VAR:?}"; say "Everything is back to how it was. Restart to see it.";;
*) sed -n '2,7p' "$0"; exit 1;;
esac

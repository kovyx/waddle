#!/usr/bin/env bash
# Gentoo builds from source, which takes hours here. So: the real repositories, and Portage has to agree to the whole list.
set -e; emerge-webrsync -q >/dev/null 2>&1 || emerge --sync -q >/dev/null; getuto >/dev/null 2>&1 || true
FEATURES="getbinpkg -sandbox -usersandbox -ipc-sandbox -network-sandbox -pid-sandbox" emerge -q --noreplace app-admin/sudo dev-vcs/git app-eselect/eselect-repository media-libs/fontconfig >/dev/null 2>&1 || { echo "could not get the basics"; exit 1; }
printf '#!/usr/bin/env bash\ncase $1 in --version) echo "Hyprland 0.57.2";; *) echo "config ok";; esac\n' > /usr/bin/Hyprland; chmod 755 /usr/bin/Hyprland
useradd -m tux; usermod -p "$(openssl passwd -6 right-one)" tux; mkdir -p /etc/sudoers.d; echo "tux ALL=(ALL) NOPASSWD: ALL" > /etc/sudoers.d/tux
# the same emerge, but only planning
mkdir -p /opt/b; printf '#!/usr/bin/env bash\ncase " $* " in *" --autounmask=y "*) exec /usr/bin/emerge --pretend "$@";; *) exec /usr/bin/emerge "$@";; esac\n' > /opt/b/emerge; chmod 755 /opt/b/emerge; echo 'Defaults secure_path="/opt/b:/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin"' >> /etc/sudoers.d/tux; grep -q '^@includedir /etc/sudoers.d' /etc/sudoers || echo '@includedir /etc/sudoers.d' >> /etc/sudoers
su tux -c "cd; export WADDLE_REPO='$WADDLE_REPO' WADDLE_BRANCH='$WADDLE_BRANCH'; bash /w/get.sh --check; bash -s -- -y < /w/get.sh" 2>&1 | tee /tmp/log | tail -60 || true
grep -E "gui-apps/quickshell-[0-9]" /tmp/log; ! grep -qE "there are no ebuilds|unmet requirements|Multiple package instances" /tmp/log
gcc -o /tmp/pam /w/test/pam.c -lpam; chmod 755 /tmp/pam; a=$(su tux -c "/tmp/pam login tux right-one" || true); b=$(su tux -c "/tmp/pam login tux wrong-one" || true); echo "right password: $a, wrong password: $b"; [ "$a $b" = "open closed" ]; echo "PLAN IS GOOD"

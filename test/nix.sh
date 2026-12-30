#!/usr/bin/env bash
# In the nixos/nix container, dressed up as NixOS: the installer, the module, and the shell. There is only root here, so `id` is told to say otherwise.
set -e; export NIX_CONFIG="experimental-features = nix-command flakes" HOME=/root
[ -n "$READY" ] || READY=1 exec nix shell nixpkgs#gnused nixpkgs#gawk nixpkgs#procps nixpkgs#diffutils nixpkgs#util-linux nixpkgs#gnugrep nixpkgs#gnutar nixpkgs#gzip nixpkgs#curl nixpkgs#findutils -c bash "$0"
 F="github:$WADDLE_REPO/$WADDLE_BRANCH"
touch /etc/NIXOS; mkdir -p /tmp/b; export PATH=/tmp/b:$HOME/.nix-profile/bin:$HOME/.local/bin:$PATH
printf '#!/usr/bin/env bash\necho 1000\n' > /tmp/b/id; printf '#!/usr/bin/env bash\ncase $1 in --version) echo "Hyprland 0.57.2";; *) echo "config ok";; esac\n' > /tmp/b/Hyprland; chmod +x /tmp/b/*
bash /w/get.sh --check; bash -s -- -y < /w/get.sh 2>&1 | tail -25
echo "== versions"; qs --version; waddle doctor || true
echo "== again"; bash -s -- -y < /w/get.sh 2>&1 | tail -6
echo "== module"; nix eval --impure --raw --expr "let f = builtins.getFlake \"$F\"; s = f.inputs.nixpkgs.lib.nixosSystem { system = \"x86_64-linux\"; modules = [ f.nixosModules.default { programs.waddle.enable = true; boot.isContainer = true; system.stateVersion = \"26.11\"; } ]; }; in s.config.system.build.toplevel.drvPath"; echo
echo "== waddle-setup"; waddle-setup --enable | tail -3; [ -w ~/.config/quickshell/waddle/shell.qml ]
echo "== shell"; nix shell nixpkgs#sway nixpkgs#dbus nixpkgs#procps -c bash /w/test/shell.sh; echo "ALL GOOD"

# Waddle

A whole desktop for Hyprland, made with Quickshell. Bar with a living island, control centre, launcher, dashboard, lyrics, lock screen, games, and a mode where you **click anything on the screen and change how it looks**.

![The desktop with the control centre open](pictures/desk.webp)

## Install

```bash
curl -fsSL https://raw.githubusercontent.com/kovyx/waddle/main/get.sh | bash
```

That is the shell. On Arch it then asks if you want the **boot logo and login screen** too. To say yes to the whole setup right away:

```bash
curl -fsSL https://raw.githubusercontent.com/kovyx/waddle/main/get.sh | bash -s -- --full
```

Works on every distro that has Hyprland 0.55 or newer. It finds out what you use, shows what is missing and asks before installing it, and asks before it touches your Hyprland config (one line, after a backup). Run the same line again to update; your settings stay.

| Add this to the end | |
|---|---|
| `-s -- --full` | the whole setup: also the boot logo, the login screen and the terminal's colours |
| `-s -- -y` | ask nothing (boot logo and login screen only together with `--full`) |
| `-s -- --no-on` | leave my Hyprland config alone |
| `-s -- --lite` | only the packages it can't do without |
| `-s -- --check` | only say what is missing, change nothing |

Then log out and pick Hyprland. `waddle off` goes back to your own config at the next login.

### Your distro

| | |
|---|---|
| **Arch**, Manjaro, EndeavourOS, CachyOS… | everything from the normal packages |
| **Debian** testing/unstable, **Ubuntu** 26.10 and newer | everything from the normal packages; two fonts are downloaded for you |
| **Debian 13** | the same, with trixie-backports turned on (it asks) |
| **openSUSE Tumbleweed** | Quickshell comes from the build service project `home:AvengeMedia:danklinux` (it asks) |
| **Fedora** | install Hyprland first. Quickshell comes from the COPR `avengemedia/danklinux` (it asks) |
| **Void** | install Hyprland first. The rest is in the normal packages |
| **Gentoo** | install Hyprland first. Quickshell comes from GURU (it asks) and gets compiled, so bring tea |
| **NixOS** | turn on Hyprland first (`programs.hyprland.enable`), or use the module below |
| Something else | install Hyprland, Quickshell 0.3 or newer and `jq` yourself, then run the line. Fonts are taken care of |

Too old for it right now: Ubuntu 26.04 and Alpine, because their Hyprland is older than 0.55. `-s -- --check` tells you what would happen on your computer and changes nothing.

Every change is [tried out](.github/workflows/distros.yml) on Arch, Manjaro, Debian, Ubuntu, Fedora, openSUSE, Void and Nix: install, update, lock screen password, start, uninstall. For Gentoo only the plan is checked, not the compiling. On NixOS the lock screen password has not been tried yet, so test `waddle lock` once while you know the way out: Ctrl+Alt+F3, log in, `waddle unlock`. The boot logo and login screen get installed, started, logged in to and removed again in a virtual Arch computer.

### Boot logo and login screen

Only on Arch and its relatives so far. Your computer is checked first, and if something doesn't fit, that part is left out and it says why:

| | Login screen | Boot logo, hidden GRUB menu |
|---|---|---|
| Arch with GRUB and one bundled kernel file (UKI) | yes | yes |
| Arch that starts any other way | yes | not yet, your boot files are not touched |
| Other distros | not yet | not yet |

Your old boot image stays in the menu (tap F4 right after the maker's logo), and `waddle login remove` puts everything back. Look first without changing anything: `waddle login preview`.

<details><summary><b>NixOS module</b></summary>

```nix
# flake.nix
inputs.waddle.url = "github:kovyx/waddle";
inputs.waddle.inputs.nixpkgs.follows = "nixpkgs";

# in your configuration
imports = [ inputs.waddle.nixosModules.default ];
programs.waddle.enable = true;
```

After `nixos-rebuild switch`, run this once as yourself, and again after an update. It puts the shell in `~/.config`, where you can edit it:

```bash
waddle-setup --enable
```

If Home Manager makes your `hyprland.lua`, it is read-only. `waddle-setup` then prints the line to add instead of adding it.

</details>

**Rather read it first?** Good habit:

```bash
git clone https://github.com/kovyx/waddle && cd waddle && cat get.sh waddle/install.sh && waddle/install.sh --enable
```

## Pictures

| | |
|---|---|
| ![Customise mode](pictures/custom.webp) **Customise mode**: Super+Shift+E, then click what you want to change | ![Dashboard](pictures/dash.webp) **Dashboard**: Super+G |
| ![Launcher](pictures/launcher.webp) **Launcher**: tap Super | ![The control centre in eight styles](pictures/styles.webp) **Ready-made styles**, for one thing or for everything |

## More

- [Everything it does, all shortcuts and settings](waddle/README.md)
- Every shortcut on screen: Super+F1
- Something missing? `waddle doctor`
- Stuck on the lock screen? Ctrl+Alt+F3, log in, `waddle unlock`
- Remove: `~/.config/quickshell/waddle/uninstall.sh`

Weather and lyrics are the only things that go online, and both are off until you turn them on. The boot logo and login screen are optional: [more about them](waddle/README.md#boot-logo-and-login-screen).

[Credits](CREDITS.md)

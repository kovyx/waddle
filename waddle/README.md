# Waddle

A Quickshell desktop for Hyprland: bouncy panels, frosted glass if you like it, and everything can be restyled.

## Newest

- **Customise mode**: click anything on the screen and change how it looks, right there. See [Make it yours](#make-it-yours).
- **Living island**: the middle of the bar is one shape that turns into the clock, the song and its lyrics, volume, notifications, the charger or a whole player. Point at it to open it, wheel for volume, middle click for play/pause, right click for the calendar. Settings > Bar.
- **Wallpaper carousel**: big slanted cards over a full-size preview. Type to search, arrows to move, Enter to use. The old grid is one button away.
- **Lock screen** in the style of the login screen, three layouts. If the new one ever fails to load, the plain one takes over. Settings > Lock and power.
- **Windows page**: how windows open, how workspaces slide, spinning two-colour borders, glow or shadow. "My config" leaves your own `hyprland.lua` animations alone.

## Install

```bash
./install.sh
```

This copies the shell to `~/.config/quickshell/waddle`, puts a `waddle` command in `~/.local/bin`, and writes its Hyprland files to `~/.config/waddle`. Your own Hyprland config is not touched. Anything already in those places is backed up.

To try it, run `waddle start` inside Hyprland (stop any other bar or notification daemon first). To use it from login on:

```bash
~/.config/quickshell/waddle/install.sh --enable
```

That backs up `hyprland.lua`, then adds **one** line at the top. While Waddle is on, that line loads `~/.config/waddle/hyprland.lua` instead of the rest of your config. `waddle off` goes back at the next login.

Prefer to keep your own config? Leave `--enable` out and add this to it:

```lua
dofile(os.getenv("HOME") .. "/.config/waddle/waddle.lua")
```

It brings the shortcuts and autostart. For a Hyprland that still reads `.conf` files there is `waddle.conf` (0.57 only reads Lua). `waddle doctor` checks for missing programs and fonts.

## Stuck on the lock screen?

1. Press **Ctrl+Alt+F3** and log in there.
2. Run `waddle unlock`.
3. Go back with **Ctrl+Alt+F1** or **F2**.

This works even if Waddle has crashed. Without Waddle's command: `hyprctl --instance 0 eval 'hl.clear_crashed_lockscreen()'`.
If the shell crashes while locked, the screen stays locked and the lock comes back when it restarts. Your password goes through the system's normal login check, so several wrong tries can lock you out for a few minutes, same as at login.

## Shortcuts

| Keys | |
|---|---|
| Super (tap), Super+Space | Apps and search |
| Super+Tab | All windows and workspaces |
| Super+N / A | Control centre / notifications |
| Super+V / . | Clipboard history / emoji |
| Super+D / M | Calendar / media |
| Super+W / I | Wallpapers / settings |
| Super+Shift+S, Print | Screenshot or recording |
| Super+L / Esc | Lock / power menu |
| Super+Shift+C / R | Pick a colour / restart Waddle |
| Super+G / T | Dashboard / notes and to-do |
| Super+Y | Full-screen lyrics |
| Super+R | Radial menu |
| Super+S | Find files |
| Alt+Tab | Window switcher |
| Super+` | Drop-down terminal |
| Super+= / - | Zoom the screen |
| Super+Shift+A / D / T | Arcade / draw on the screen / copy text from the screen |
| **Super+Shift+E** | **Customise anything** |
| Super+Shift+W | Move and add desktop widgets |
| Super+Shift+G / L | Game mode / screensaver |
| Ctrl+Shift+Esc | Task manager |
| **Super+F1** | **Every shortcut, including your own** |

In the launcher, the first character picks a mode: `=` sums, `;` clipboard, `:` emoji, `>` command, `/` actions, `?` web. Tab goes through them. Sums also work without the `=`.
In the overview, drag windows between workspaces and middle-click to close them. In the screenshot view, drag an area, click a window, or press Enter for the whole screen; `V` switches to video, `E` opens the editor after.

## Make it yours

Super+Shift+E, the brush in the control centre, right-click on the desktop, or Settings > Customise.

- **Click** a panel, a block, a tile, a button or something on the bar. What you change applies to that thing only. Pick "Everything" to change the lot.
- **Look**: 12 ready-made styles, every colour, gradients, pictures, patterns, edges that run around, glow that follows the music, roundness, size, fonts. "Surprise me" makes one up.
- **Layout**: drag tiles, buttons, blocks and bar items around. The cross takes one off, the arrows change its width, and Layout has everything you can add, including desktop widgets inside the control centre. Panels have their own width, position and way of opening.
- **Buttons etc.**: colour, edge and roundness of tiles, buttons, sliders, switches and text boxes.
- Undo and redo at the top. "Reset this" puts one thing back. "Save look" keeps the whole lot under a name.

A text colour that would be unreadable on your background is adjusted by itself, unless you picked it.

```bash
waddle ipc call custom ready controls Neon # a ready-made style on the control centre
waddle set skins.styles '{}'              # all own styles gone
```

## What is in it

- **Desktop widgets**: 19 kinds, most in several styles. Right-click the desktop or press Super+Shift+W, then drag and scroll.
- **Tux** walks along the screen and your windows, naps, dances to music and can be thrown.
- **Effects**: rain, snow, petals, fireflies, aurora and more over the wallpaper, 7 live wallpapers, video wallpapers, edges that glow with the music, screen filters, screensaver, hot corners.
- **Dashboard**: music, weather, to-do and sticky notes, focus timer, alarms, world clock, noise, task manager, screen time, 20 trophies.
- **Lyrics** on the bar, on the desktop or full screen, in time with the song.
- **Arcade**: Flappy Tux, Snake, 2048, Ice Breaker, Minefield, Fast Fingers.
- **Looks**: eleven ready-made ones in Settings, one click to try and one to go back. You can save your own.
- **Launcher**: `~` files, `#` windows, `+` to-do, `@` timer, `=` sums (also "5 km in miles"), `;` clipboard, `:` emoji, `>` command, `/` actions, `?` web.

Only two things go online, and both are off until you set them up. Weather sends the name of your city to open-meteo.com. Lyrics send the title, artist and length of the song to lrclib.net. Notes, screen time and the rest stay on your computer.

Extras that need a program: `cava` for the music bars, `tesseract` with a language for copying text from the screen, `qt6-multimedia` for video wallpapers, `ffmpeg` for noise.

## Settings

Super+I. Everything applies at once and is saved in `~/.config/waddle/settings.json`; editing that file works too. A setting you changed gets a small arrow that puts it back. System > Backup has export, import and reset.

From a script:

```bash
waddle set appearance.radius 12
waddle set corners.dock 0        # square dock; -1 = auto, 999 = fully round
waddle set dock.enabled false    # no dock
```

**Corners.** Settings > Corners has a radius for every kind of element. Parts on auto follow the base radius. "Set all of them" makes everything square or round, then you change the odd ones out.

**Dock.** Settings > Dock turns it off, moves it, and edits the pinned apps. You can also right-click the dock and pick "Remove the dock". To get it back, use Settings > Dock or search "dock" in the launcher.

**Terminal.** `waddle kitty on` adds one line to your `kitty.conf` (after a backup), and kitty then follows the wallpaper and light/dark mode, live. The background and text colours come from the picture's main colours. Settings > System has "Always dark" and "Off". `waddle kitty off` takes the line out.

`waddle help` lists the rest. Every panel can be opened with `waddle open <panel>`.

If it feels heavy: turn off Blur (Look), set Motion to Reduced, and leave Clock > Seconds off.

## Boot logo and login screen

Only for Arch and its relatives. The login screen works on any of them, the boot logo only with GRUB and one bundled kernel file (UKI). It checks first, and what does not fit is left out.

```bash
waddle login preview    # look at it first, nothing is changed
waddle login install    # asks for your sudo password
waddle login remove     # puts everything back
```

After installing you get no GRUB menu and no boot text, just the white Arch logo drawing itself. It then flies into the corner and the login screen opens. Settings > Login screen has three styles, weather, the picture, layouts and which buttons to show. Wallpaper, colours and corners follow your desktop by themselves.

What it changes: a new boot image with Plymouth, a hidden GRUB menu, and greetd instead of ly. It needs GRUB and one bundled kernel file (UKI), and stops before changing anything if they are not there. A new boot image or menu is checked before it is used.

**If something goes wrong**

- Tap F4 (Fn+F4 on some laptops) right after the maker's logo for the GRUB menu. Esc works too, but press it only once: a second time closes the menu and leaves you at `grub>`, where typing `normal` brings it back. "Arch Linux, the way it was before the boot logo" starts your old boot image.
- If the login screen fails twice, a plain text login takes over.
- What your desktop prints while starting is in `~/.local/state/waddle/session.log`.
- Ctrl+Alt+F2 always gives a text console. Log in there and run `~/.local/bin/waddle login remove`.

The maker's logo before all this comes from the BIOS and stays.

## Remove

```bash
~/.config/quickshell/waddle/uninstall.sh
```

Takes the line out of `hyprland.lua` again (with a backup) and keeps your settings. Add `--purge` to delete those too. If you installed the login screen, run `waddle login remove` first.

## Good to know

- If Waddle stops by itself it comes back within a second, and `~/.local/state/waddle/restarts.log` says when and why. `waddle stop` really stops it.
- The password dialog only appears if no other polkit agent (such as KDE's) is running in the session.
- Notifications and the tray need Waddle to be the only one offering them. In a Plasma session Plasma keeps both.
- With a `.conf` Hyprland config, blur, gaps and border colours can't be changed from the settings app.

Tux after the original by Larry Ewing (lewing@isc.tamu.edu) and The GIMP, outline from Font Logos. Emoji names from Unicode.

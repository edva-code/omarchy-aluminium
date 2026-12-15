# Aluminium for Omarchy

Make [Omarchy](https://omarchy.org) look and feel like macOS: a Mac-style menu bar with real app menus, page-dot desktops, a Mac battery, traffic-light title bars, squircle windows with soft shadows, frosted glass, Apple-like motion, MacTahoe icons, the Inter font and the macOS cursor. One script installs it, one script removes it, and everything it changes is backed up first.

![Aluminium desktop](screenshots/desktop.jpg)

| App menus for the focused app | Finder-style files and tiled windows |
|---|---|
| ![App menus](screenshots/app-menus.jpg) | ![Windows](screenshots/windows.jpg) |

**Menu bar, left:** Omarchy menu, the app's name in bold, then its menus

![Menu bar left](screenshots/menu-bar-left.png)

**Menu bar, right:** status icons spaced evenly, the battery with its level inside, and a Mac clock

![Menu bar right](screenshots/menu-bar-right.png)

| Desktops as page dots | Dock |
|---|---|
| ![Dots](screenshots/desktop-dots.png) | ![Dock](screenshots/dock.png) |

**Floating windows:** red, yellow and green traffic lights on the left of the title bar

![Floating window with traffic lights](screenshots/floating-window.jpg)

The colours and wallpapers come from the companion theme, [omarchy-aluminium-theme](https://github.com/edva-code/omarchy-aluminium-theme), which the installer adds for you.

## Contents

- [Install](#install)
- [What you get](#what-you-get)
- [Using it](#using-it)
- [Claude Code status](#claude-code-status)
- [Update](#update)
- [Uninstall](#uninstall)
- [What it changes, file by file](#what-it-changes-file-by-file)
- [Troubleshooting](#troubleshooting)
- [FAQ](#faq)
- [Credits](#credits)

## Install

**You need:** Omarchy 4.6 or newer (check with `omarchy version`; update with `omarchy update`), an internet connection, and about 250 MB of disk space (mostly icons).

Open a terminal (Super+Return) and run:

```bash
git clone https://github.com/edva-code/omarchy-aluminium
cd omarchy-aluminium
./install.sh
```

Before it changes anything, the installer:

1. checks your Omarchy version, your config files and your internet connection, and stops with a plain explanation if something is missing;
2. lists everything it's about to do and asks you to confirm.

It then asks for your password once, to install three packages. The rest happens in your home folder. When it's done, it checks its own work and ticks off each part:

```
==> Checking the install
  ✓ Menu bar plugins
  ✓ Bar switched to the Aluminium bar
  ✓ Hyprland loads aluminium.lua
  ✓ Traffic-light titlebars
  ✓ MacTahoe icons and macOS cursor
  ✓ Aluminium theme
```

**Log out and back in once** afterwards, so every app picks up the Inter font and the macOS cursor.

If anything fails halfway (no internet, a download that times out), it tells you which step stopped. Running `./install.sh` again picks up where it left off, and `./uninstall.sh` puts everything back.

To install without the confirmation question (for scripts), use `./install.sh --yes`.

## What you get

### Menu bar
- **Transparent bar** laid out like a Mac's: the Omarchy menu, the focused app's name in bold and its menus on the left; your desktops in the middle; status icons and the clock (`Mon 14 Dec 10:42`) on the right.
- **App menus** (File, Edit, View, …, Window, Help) for whatever app is focused, with extra menus for browsers (History, Bookmarks), terminals (Shell) and file managers (Go). Each item shows its shortcut in Mac symbols: ⌘ is Super, ⌥ is Alt, ⌃ is Ctrl, ⇧ is Shift. Once one menu is open, sliding the mouse along the bar opens the next, as on a Mac.
- **Page-dot desktops:** a faint dot for an empty desktop, a brighter dot for one with windows, and a white pill for the one you're on. The pill slides when you switch.
- **Claude Code status on the dots** (optional): with [ai_dots](https://github.com/Dabu333/omarchy-workspace-dots) installed, a desktop running a Claude Code session lights its dot: white and pulsing while Claude works, yellow and pulsing when it needs your answer, green when it's finished and red when it failed. Hover the dot to see which. Without ai_dots the dots stay plain. See [Claude Code status](#claude-code-status).
- **Mac battery:** a horizontal battery whose fill follows the exact level, with the percentage inside. It turns red at 20% on battery and shows a bolt when plugged in. Right-click it to show or hide the number.
- **Even spacing:** every item is measured so the visible gaps match, and all text and icons sit on one centre line. Text is Inter Medium, and an open menu gets a soft pill highlight instead of Omarchy's accent underline.

### Windows and motion
- **Traffic lights:** on a floating desktop, every window's title bar gets macOS's close, minimise and zoom buttons on the left, with the title centred. The ×, − and + glyphs appear when the pointer is over them, and the buttons turn grey on windows that aren't focused. Floating windows also get a hairline outline.
- 14 px squircle corners, a hairline border, a wide soft shadow under the focused window, and a lighter one under the others.
- Frosted blur behind the bar, dock, menus, notifications and the launcher.
- Spring-like animations with no bounce: windows pop in from 95%, desktops slide, and menus fade in quickly.
- A three-finger swipe moves between desktops and follows your fingers; you can reverse it halfway.

### Look
- [MacTahoe icons](https://github.com/vinceliuice/MacTahoe-icon-theme) for apps and folders, switching between light and dark to match your theme. Omarchy's own apps (calculator, terminal, editor, …) get Mac-style equivalents, and Firefox's icon has no white tile.
- The [macOS cursor](https://github.com/ful1e5/apple_cursor).
- [Inter](https://rsms.me/inter/), the closest free match to Apple's SF Pro, as the interface font, with grayscale smoothing like macOS.
- Dock at the bottom with a glass background, shown while a desktop is empty.

### Finder
- **Nautilus** replaces Folio as the file manager: on Super+Shift+F, Super+Alt+Shift+F (opens in the terminal's folder), and whenever an app opens a folder.
- **Quick Look:** select a file and press Space to preview it.
- Finder-style defaults: 64 px icons, and folders sorted together with files.

## Using it

| Do this | To |
|---|---|
| Click File, Edit, … | Open that menu (a click elsewhere closes it) |
| Middle-click the app's name | Close that window |
| Click a desktop dot | Go to that desktop |
| Click the white pill | Switch the layout: tiling, scrolling or floating |
| Red / yellow / green on a floating window | Close / minimise / zoom (fill the screen; click again to restore) |
| Hover a lit desktop dot | See what that desktop's Claude Code session is doing |
| Scroll over the dots, or three-finger swipe | Move one desktop left or right |
| Right-click the battery | Show or hide the percentage |
| Click the battery | Open Omarchy's power panel |
| Super+Space | Search apps (like Spotlight) |
| Super+Shift+F | Open Finder (Nautilus) |
| Space on a selected file in Nautilus | Quick Look |
| Super+Ctrl+Q | Lock the screen (as on a Mac) |
| Super+Alt+Esc | Force-quit the focused app |
| Super+Q, Super+C/V/X/A | Close the window, and copy, paste, cut, select all (Omarchy's own) |

## Claude Code status

The desktop dots can show what your [Claude Code](https://claude.com/claude-code) sessions are doing. This comes from [ai_dots](https://github.com/Dabu333/omarchy-workspace-dots) by Dabu333, which tracks sessions through Claude Code's hooks; Aluminium only draws its state on the page dots. Install it inside your Omarchy session, then run Aluminium's installer again so the dots stay in Aluminium's bar:

```bash
omarchy plugin add https://github.com/Dabu333/omarchy-workspace-dots
~/.config/omarchy/plugins/dabu333.workspace-dots/install.sh
cd omarchy-aluminium && ./install.sh
```

ai_dots asks once before it adds its hooks to Claude Code's settings, and it plays a sound when a session finishes, fails or needs you. Its [README](https://github.com/Dabu333/omarchy-workspace-dots#readme) explains the states, the sounds and how to remove it.

| Dot | Means |
|---|---|
| white, slow pulse | Claude is working |
| yellow, fast pulse | Claude needs you: a permission prompt, a question or a plan to approve |
| green | Claude finished; clears once you've looked at that desktop and left it |
| red | The turn failed (API error, rate limit, network) |

## Update

```bash
cd omarchy-aluminium
git pull
./install.sh
```

Running the installer again is safe. It keeps the backup from your first install, so uninstalling still takes you back to how things were before Aluminium.

## Uninstall

```bash
cd omarchy-aluminium
./uninstall.sh          # remove Aluminium, keep the downloaded icons, cursor and theme
./uninstall.sh --all    # also delete those, and offer to remove the packages
```

The uninstaller:

- restores the files it backed up (your bar layout, `hyprland.lua` and default apps), exactly as they were;
- switches back to the theme and app icons you had before;
- resets the font, cursor and icon settings to your old values;
- deletes everything Aluminium added: its Hyprland files, plugins, theme hook, font settings and the menu-font variable.

With `--all` it also deletes:

- the MacTahoe icons, the macOS cursor, the Aluminium theme and the Aluminium icon set;
- the packages `inter-font`, `nautilus` and `sushi`, but only if you say yes. Folders then open in Folio again.

Log out and back in once afterwards.

If you deleted the `omarchy-aluminium` folder, clone it again to get `uninstall.sh`; your backups are kept outside it, in `~/.local/state/omarchy-aluminium`.

## What it changes, file by file

| Where | What | Backed up? |
|---|---|---|
| `~/.config/hypr/hyprland.lua` | Two lines added: `require("hypr.aluminium-titlebars")` just above Omarchy's toggles, and `require("hypr.aluminium")` at the end | yes |
| `~/.config/hypr/aluminium.lua` | New: corners, shadows, blur, animations, gestures, shortcuts, Nautilus keys | new file |
| `~/.config/hypr/aluminium-titlebars.lua` | New: traffic-light buttons on floating windows' title bars | new file |
| `~/.config/omarchy/shell.json` | Bar: plugin, layout, transparent background, clock format. Dock: position, visibility, glass, pins Nautilus | yes |
| `~/.config/omarchy/plugins/aluminium.*` | New: bar, app name, app menus, page dots, battery | new files |
| `~/.config/omarchy/hooks/theme-set.d/aluminium-icons.sh` | New: puts MacTahoe icons back after every theme change (Omarchy resets them) | new file |
| `~/.config/omarchy/icons/aluminium/` | New: Mac-style icons for Omarchy's own apps | new files |
| `~/.config/omarchy/themes/aluminium/` | The Aluminium theme | new files |
| `~/.config/fontconfig/conf.d/60-aluminium-ui.conf` | New: Inter as the system UI font, grayscale smoothing | new file |
| `~/.config/uwsm/env.d/60-aluminium-menu-font` | New: Inter for Omarchy's menus | new file |
| `~/.config/mimeapps.list` | Folders open in Nautilus | yes |
| `~/.local/share/icons/MacTahoe*`, `macOS` | Downloaded icons and cursor | new files |
| GNOME settings (gsettings) | Font, smoothing, accent, cursor, icon theme, Nautilus icon size and sorting | old values saved |
| Packages | `inter-font`, `nautilus`, `sushi` | removable with `--all` |

Nothing in `/usr/share/omarchy` is touched, so `omarchy update` keeps working as usual.

## Troubleshooting

**The bar didn't change.** Restart the shell: `omarchy restart shell`. If it still shows Omarchy's bar, run `./install.sh` again and check the ticks at the end.

**Apps still use the old font or cursor.** Log out and back in. Some apps only read these at startup.

**The installer says Hyprland rejected Aluminium's Hyprland files.** It has already switched them off, so your desktop is unaffected. This usually means your Hyprland is older or newer than the kit was written for. Please [open an issue](https://github.com/edva-code/omarchy-aluminium/issues) with the error it printed.

**A menu item does nothing.** Hyprland has no global-menu protocol, so the menus work by sending the app its usual keyboard shortcut (for example Ctrl+Z for Undo). If an app uses different shortcuts, its menu item won't work there. Use the app's own shortcut, or open an issue naming the app.

**There are no traffic lights.** Title bars only appear on floating desktops: click the white pill until it says floating. Apps that draw their own title bar (Chromium-based browsers, for example) keep theirs. The traffic lights need the `require("hypr.aluminium-titlebars")` line to sit above `require("default.hypr.toggles")` in `hyprland.lua`; run `./install.sh` again to put it back.

**The desktop dots don't show Claude Code status.** Check ai_dots is installed (`ls ~/.config/omarchy/plugins/dabu333.workspace-dots`) and that you ran its `install.sh`, then restart the shell: `omarchy restart shell`. If ai_dots' own workspace widget appeared on the bar, run Aluminium's `./install.sh` again to remove it.

**There's no battery on the bar.** It only appears on devices with a battery.

**The icons went back to Adwaita after changing theme.** The `aluminium-icons` hook fixes this a few seconds after every theme change. If it doesn't, check the hook exists: `ls ~/.config/omarchy/hooks/theme-set.d/`.

**"Install stopped during: …"** Usually a download failed. Check your connection and run `./install.sh` again.

**Something else looks wrong.** Run `./uninstall.sh` to go back to how things were, then [open an issue](https://github.com/edva-code/omarchy-aluminium/issues) with a screenshot.

## FAQ

**Can I use it with another theme?** Yes. Only the colours and wallpapers come from the theme; the menu bar, motion, icons, fonts and cursor stay with any theme. On a light theme the icons switch to MacTahoe's light set automatically.

**Can I keep my own bar widgets?** Yes. The installer keeps every widget you had: it moves them to the right side, keeps your hidden tray drawer, and only swaps Omarchy's workspaces and battery widgets for Aluminium's. Add, remove or rearrange widgets as usual with `omarchy bar` or by dragging.

**Why are Omarchy's corner and glass toggles not working any more?** `aluminium.lua` loads last on purpose, so it wins over them. To change the corners, blur or animations, edit `~/.config/hypr/aluminium.lua`.

**Can I have Omarchy's own title-bar buttons back?** Delete the `require("hypr.aluminium-titlebars")` line from `~/.config/hypr/hyprland.lua` and run `hyprctl reload`. Re-running `./install.sh` adds it again.

**Will Omarchy updates break it?** Aluminium never edits Omarchy's own files, so updates install normally. The bar, app-name, desktops and battery plugins are modified copies of Omarchy's, so they won't pick up Omarchy's future changes to those widgets until this repo is updated. Pull and re-run `./install.sh` from time to time.

**Is it safe?** Read `install.sh` first; it's plain bash. It only writes inside your home folder, apart from the three packages it installs through Omarchy's own `omarchy pkg add`. Shell plugins run inside Omarchy's shell, so only install plugins you trust; these are short QML files you can read in `plugins/`.

**Are the menus in other languages?** Not yet; the app menus are in English.

## Credits

- [Omarchy](https://github.com/omacom/omarchy) (MIT), whose bar, active-window, workspaces and power plugins these are based on.
- [MacTahoe icon theme](https://github.com/vinceliuice/MacTahoe-icon-theme) by vinceliuice (GPL-3.0), downloaded at install time.
- [ai_dots](https://github.com/Dabu333/omarchy-workspace-dots) by Dabu333 (MIT), optional, for Claude Code status on the desktop dots.
- [apple_cursor](https://github.com/ful1e5/apple_cursor) by ful1e5 (GPL-3.0), downloaded at install time.
- [Inter](https://rsms.me/inter/) by Rasmus Andersson (OFL), from the Arch repos.

Licence: MIT, see [LICENSE](LICENSE). Not affiliated with Apple. macOS is a trademark of Apple Inc.

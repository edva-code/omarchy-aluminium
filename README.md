# Aluminium for Omarchy

Make [Omarchy](https://omarchy.org) look and feel like macOS: a Mac-style menu bar with app menus, page-dot desktops, squircle windows with soft shadows, frosted glass, Apple-like motion, MacTahoe icons, the Inter font and the macOS cursor.

![Aluminium desktop](screenshots/desktop.jpg)

![Menu bar](screenshots/menu-bar.png)

The colours and wallpapers come from the companion theme, [omarchy-aluminium-theme](https://github.com/edva-code/omarchy-aluminium-theme), which the installer adds for you.

## Install

Needs Omarchy 4.6 or newer (Lua Hyprland config). Run from a terminal, since it asks for your password once to install packages:

```bash
git clone https://github.com/edva-code/omarchy-aluminium
cd omarchy-aluminium
./install.sh
```

Then log out and back in once, so the menu font and cursor reach every app.

## What you get

**Menu bar**
- Transparent bar. On the left: the Omarchy menu, the focused app's name in bold, and its **File / Edit / View / … / Window / Help** menus. In the middle: your desktops as dots. On the right: status icons, then a Mac-style clock (`Mon 14 Dec 10:42`).
- The app menus are tailored to browsers (History, Bookmarks), terminals (Shell) and file managers (Go). Each item shows its shortcut with Mac symbols (⌘ = Super). Hyprland has no global-menu protocol, so the menus work by sending the app its own keyboard shortcuts.
- Desktops as page dots: faint = empty, brighter = has windows, a white pill = the one you're on. The pill slides when you switch. Click a dot to switch; click the pill to change the layout.
- Proportional Inter Medium text, everything on one centre line, and a soft pill highlight under an open menu instead of Omarchy's accent underline.

**Windows and motion** (`~/.config/hypr/aluminium.lua`)
- 14 px squircle corners, hairline borders, a wide soft shadow on the focused window, and blur behind the bar, dock, menus and notifications.
- Spring-like animations (cubic-bezier 0.32, 0.72, 0, 1): windows pop in from 95%, desktops slide, and a three-finger swipe follows your fingers.
- Extra Mac shortcuts: Super+Ctrl+Q locks, Super+Alt+Esc force-quits.

**Look**
- [MacTahoe icons](https://github.com/vinceliuice/MacTahoe-icon-theme) for apps and folders, light or dark to match the theme. Omarchy's own apps get MacTahoe equivalents, and Firefox loses its white tile.
- The [macOS cursor](https://github.com/ful1e5/apple_cursor).
- Inter (the closest free match to SF Pro) as the interface font, with grayscale smoothing.
- Dock at the bottom with a glass background, shown while a desktop is empty.

**Finder**
- Nautilus replaces Folio, on Super+Shift+F and for opening folders, with Space for Quick Look (sushi), 64 px icons, and folders sorted with files.

## Uninstall

```bash
./uninstall.sh
```

This puts back the files the installer backed up (your bar layout, `hyprland.lua`, default apps) and removes what it added. The packages, icons, cursor and theme stay installed. Pick a different theme and icon set from the Omarchy menu.

## Notes

- `aluminium.lua` loads last, so Omarchy's corner and glass toggles no longer change anything. Edit the file instead.
- The bar, active-window and workspaces plugins are modified copies of Omarchy's own, so they won't get Omarchy's future updates to those widgets. Re-run `./install.sh` after updating this repo.
- The app menus are in English only.

## Credits

- [Omarchy](https://github.com/omacom/omarchy) (MIT), for the bar, active-window and workspaces plugins these are based on.
- [MacTahoe icon theme](https://github.com/vinceliuice/MacTahoe-icon-theme) by vinceliuice (GPL-3.0), downloaded at install time.
- [apple_cursor](https://github.com/ful1e5/apple_cursor) by ful1e5 (GPL-3.0), downloaded at install time.
- [Inter](https://rsms.me/inter/) by Rasmus Andersson (OFL), from the Arch repos.

Licence: MIT, see [LICENSE](LICENSE). Not affiliated with Apple. macOS is a trademark of Apple Inc.

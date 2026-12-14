#!/bin/bash
# Aluminium: a macOS-style look for Omarchy. Run from a terminal: ./install.sh
# Every file it changes is backed up first; ./uninstall.sh puts them back.
set -euo pipefail

KIT=$(cd "$(dirname "$0")" && pwd)
THEME_REPO=https://github.com/edva-code/omarchy-aluminium-theme
CFG=${XDG_CONFIG_HOME:-$HOME/.config}
ICONS=$HOME/.local/share/icons
STATE=$HOME/.local/state/omarchy-aluminium
# The first run's backup is kept, so uninstall returns to the pre-Aluminium state.
BACKUP=$(cat "$STATE/last-backup" 2>/dev/null || echo "$STATE/backup-$(date +%Y%m%d-%H%M%S)")
TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

step() { printf '\n\e[1m==> %s\e[0m\n' "$*"; }
backup() { [[ -e $1 && ! -e $BACKUP$1 ]] && mkdir -p "$BACKUP$(dirname "$1")" && cp -a "$1" "$BACKUP$1" || true; }

command -v omarchy >/dev/null || { echo "Omarchy not found." >&2; exit 1; }
[[ -f $CFG/hypr/hyprland.lua ]] || { echo "Needs Omarchy 4.6+ (Lua Hyprland config)." >&2; exit 1; }
[[ $EUID -ne 0 ]] || { echo "Run as your user, not root." >&2; exit 1; }
mkdir -p "$BACKUP"
echo "$BACKUP" > "$STATE/last-backup"

step "Packages: Inter font, Nautilus, Quick Look (sushi)"
omarchy pkg add inter-font nautilus sushi

step "MacTahoe icons (vinceliuice/MacTahoe-icon-theme, GPL-3.0)"
git clone -q --depth 1 https://github.com/vinceliuice/MacTahoe-icon-theme "$TMP/mactahoe"
(cd "$TMP/mactahoe" && ./install.sh >/dev/null)

step "macOS cursor (ful1e5/apple_cursor, GPL-3.0)"
curl -fsSL https://github.com/ful1e5/apple_cursor/releases/download/v2.0.1/macOS.tar.xz | tar -xJ -C "$TMP"
rm -rf "$ICONS/macOS" && mv "$TMP/macOS" "$ICONS/macOS"

step "Omarchy app icons from MacTahoe"
set_dir=$CFG/omarchy/icons/aluminium
mkdir -p "$set_dir"
while read -r name src; do
  cp -L "$ICONS/MacTahoe/apps/scalable/$src.svg" "$set_dir/$name.svg"
done <<'EOF'
folio file-manager
org.gnome.Nautilus file-manager
omarchy-browser firefox
omarchy-terminal terminal
omarchy-terminal-logo terminal
omacalc accessories-calculator
omawrite accessories-text-editor
plain accessories-text-editor
omaview image-viewer
imv image-viewer
cliamp multimedia-audio-player
omarchy-spotify spotify
omarchy-discord discord
claude-desktop claude
omarchy-game-vibes applications-games
omasnap applets-screenshooter
microsoft-word ms-word
microsoft-teams teams
zoom Zoom
google-maps maps
google-photos photos
google-contacts contacts
hey mail-client
btop-logo utilities-system-monitor
com.notion.app.desktop.notion notion
com.libretro.RetroArch retroarch
EOF
# Firefox without MacTahoe's white tile: drop the tile, its outline and shadow,
# and enlarge the logo to fill the space.
ff=$(readlink -f "$ICONS/MacTahoe/apps/scalable/firefox.svg")
[[ -e $ff.orig ]] || cp "$ff" "$ff.orig"
perl -0pe 's{<rect [^>]*/>}{}g; s{<path d="M18 4C10\.244[^>]*/>}{}g;
  s{</defs>}{</defs><g transform="translate(8.4665 8.4665) scale(1.22) translate(-8.4665 -8.4665)">};
  s{</svg>\s*\z}{</g></svg>}' "$ff.orig" > "$ff"
cp "$ff" "$set_dir/omarchy-browser.svg"
for t in MacTahoe MacTahoe-dark MacTahoe-light; do gtk-update-icon-cache -f -q "$ICONS/$t" 2>/dev/null || true; done
omarchy icons set aluminium

step "Fonts: Inter for the interface, grayscale smoothing"
mkdir -p "$CFG/fontconfig/conf.d" "$CFG/uwsm/env.d"
cp "$KIT/fontconfig/60-aluminium-ui.conf" "$CFG/fontconfig/conf.d/"
echo 'export OMARCHY_MENU_FONT=Inter' > "$CFG/uwsm/env.d/60-aluminium-menu-font"
fc-cache -f >/dev/null
gsettings set org.gnome.desktop.interface font-name 'Inter 10'
gsettings set org.gnome.desktop.interface font-antialiasing grayscale
gsettings set org.gnome.desktop.interface font-hinting slight
gsettings set org.gnome.desktop.interface accent-color blue
gsettings set org.gnome.desktop.interface cursor-theme macOS

step "Hyprland: corners, shadows, blur, motion, gestures, shortcuts"
backup "$CFG/hypr/hyprland.lua"
cp "$KIT/hypr/aluminium.lua" "$CFG/hypr/aluminium.lua"
grep -q 'require("hypr.aluminium")' "$CFG/hypr/hyprland.lua" ||
  printf '\n-- Aluminium (macOS look); keep last so it wins over the toggles.\nrequire("hypr.aluminium")\n' >> "$CFG/hypr/hyprland.lua"
omarchy hyprland window transparency opaque >/dev/null 2>&1 || true

step "Theme hook: MacTahoe icons survive theme changes"
mkdir -p "$CFG/omarchy/hooks/theme-set.d"
install -m 0755 "$KIT/hooks/aluminium-icons.sh" "$CFG/omarchy/hooks/theme-set.d/aluminium-icons.sh"

step "Shell plugins: menu bar, app menus, page-dot desktops"
mkdir -p "$CFG/omarchy/plugins"
for p in "$KIT"/plugins/*/; do
  id=$(basename "$p")
  backup "$CFG/omarchy/plugins/$id"
  rm -rf "$CFG/omarchy/plugins/$id" && cp -a "$p" "$CFG/omarchy/plugins/$id"
done
chmod +x "$CFG/omarchy/plugins/aluminium.app-menus/menu-action"
omarchy-shell shell rescanPlugins >/dev/null 2>&1 || true

step "Bar and dock layout"
shell=$CFG/omarchy/shell.json
backup "$shell"
# macOS menu bar: Apple menu, app name and its menus on the left; desktops in
# the middle; every status widget on the right, clock last. The tray drawer is kept.
jq '
  (.bar.layout // {}) as $l
  | ([$l.left, $l.centerBegin, $l.center, $l.centerEnd, $l.right] | map(. // []) | add) as $all
  | ($all | map(select(.id == "omarchy.clock"))) as $clock
  | .bar.id = "aluminium.bar" | .bar.background = "none" | .bar.centerAnchor = "aluminium.workspaces"
  | .bar.layout.left = [{id: "omarchy.menu"}, {id: "aluminium.active-window"}, {id: "aluminium.app-menus"}]
  | .bar.layout.centerBegin = [] | .bar.layout.centerEnd = []
  | .bar.layout.center = [{id: "aluminium.workspaces"}]
  | .bar.layout.right = ($all | map(select(.id | IN("omarchy.menu", "omarchy.clock") or test("[.](workspaces|active-window|app-menus)$") or startswith("aluminium.") | not))) + ((if $clock == [] then [{id: "omarchy.clock"}] else $clock end) | map(.format = "ddd d MMM HH:mm"))
  | .dock.position = "bottom" | .dock.visibility = "first-app" | .dock.background = "glassy"
  | .dock.pinned = ((.dock.pinned // []) | map(if . == "folio" then "org.gnome.Nautilus" else . end))
' "$shell" > "$TMP/shell.json" && mv "$TMP/shell.json" "$shell"

step "Finder: Nautilus opens folders, Finder-style defaults"
backup "$CFG/mimeapps.list"
xdg-mime default org.gnome.Nautilus.desktop inode/directory
gsettings set org.gnome.nautilus.icon-view default-zoom-level 'small-plus'
gsettings set org.gtk.gtk4.Settings.FileChooser sort-directories-first false

step "Theme: Aluminium"
if [[ -d $CFG/omarchy/themes/aluminium ]]; then omarchy theme set aluminium; else omarchy theme install "$THEME_REPO"; fi

hyprctl reload >/dev/null 2>&1 || true
omarchy restart shell >/dev/null 2>&1 || true
step "Done. Log out and back in once so the menu font and cursor reach every app."
echo "Backups: $BACKUP"

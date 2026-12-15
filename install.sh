#!/bin/bash
# Aluminium: a macOS-style look for Omarchy. Run from a terminal: ./install.sh
# Every file it changes is backed up first; ./uninstall.sh puts them back.
# Safe to run again (to update or repair): the first backup is always kept.
set -euo pipefail

KIT=$(cd "$(dirname "$0")" && pwd)
THEME_REPO=https://github.com/edva-code/omarchy-aluminium-theme
CFG=${XDG_CONFIG_HOME:-$HOME/.config}
ICONS=$HOME/.local/share/icons
STATE=$HOME/.local/state/omarchy-aluminium
ASSUME_YES=0
STEP="starting"

for arg in "$@"; do
  case $arg in
  -y | --yes) ASSUME_YES=1 ;;
  -h | --help)
    echo "Usage: ./install.sh [--yes]"
    echo "Installs the Aluminium macOS-style look. --yes skips the confirmation."
    exit 0 ;;
  *) echo "Unknown option: $arg (try --help)" >&2; exit 1 ;;
  esac
done

bold() { printf '\e[1m%s\e[0m\n' "$*"; }
step() { STEP=$*; printf '\n\e[1;34m==>\e[0m \e[1m%s\e[0m\n' "$*"; }
die() { printf '\n\e[1;31mError:\e[0m %s\n' "$*" >&2; exit 1; }
on_error() {
  printf '\n\e[1;31mInstall stopped during: %s\e[0m\n' "$STEP" >&2
  echo "Everything changed so far was backed up. To fix it, either:" >&2
  echo "  - run ./install.sh again (it picks up where it left off), or" >&2
  echo "  - run ./uninstall.sh to put everything back as it was." >&2
}

# --- Checks before anything is changed -------------------------------------

[[ $EUID -ne 0 ]] || die "Run this as your normal user, not with sudo. It asks for your password when it needs it."
command -v omarchy >/dev/null || die "Omarchy isn't installed (no 'omarchy' command). This kit is for Omarchy only: https://omarchy.org"
ver=$(omarchy version 2>/dev/null | grep -oE '^[0-9]+\.[0-9]+' || true)
[[ -n $ver ]] || die "Couldn't read the Omarchy version."
printf '%s\n4.6\n' "$ver" | sort -V -C 2>/dev/null && [[ $ver != 4.6 ]] && die "Omarchy $ver is too old; Aluminium needs 4.6 or newer. Run 'omarchy update' first."
[[ -f $CFG/hypr/hyprland.lua ]] || die "No ~/.config/hypr/hyprland.lua. Aluminium needs Omarchy's Lua Hyprland config (4.6+)."
[[ -f $CFG/omarchy/shell.json ]] || die "No ~/.config/omarchy/shell.json. Is this an Omarchy 4.6+ desktop?"
for c in git curl jq perl gsettings hyprctl; do command -v $c >/dev/null || die "Missing the '$c' command."; done
jq -e . "$CFG/omarchy/shell.json" >/dev/null 2>&1 || die "~/.config/omarchy/shell.json isn't valid JSON; fix it (or run 'omarchy refresh shell') and try again."
curl -fsI --max-time 10 https://github.com >/dev/null || die "Can't reach github.com. Check your internet connection."

cat <<EOF

$(bold "Aluminium will:")
  - install the packages inter-font, nautilus and sushi (asks for your password)
  - download MacTahoe icons and the macOS cursor into ~/.local/share/icons
  - add ~/.config/hypr/aluminium.lua (corners, shadows, blur, animations, shortcuts)
  - add ~/.config/hypr/aluminium-titlebars.lua (traffic lights on floating windows)
  - replace the bar with a Mac-style menu bar and battery, and move the dock to the bottom
  - make Nautilus your file manager and Inter your interface font
  - install and switch to the Aluminium theme

Files it changes are backed up to ~/.local/state/omarchy-aluminium.
Undo at any time with ./uninstall.sh

EOF
if (( ! ASSUME_YES )); then
  [[ -t 0 ]] || die "Not running in a terminal. Re-run with --yes to install without the question."
  if command -v gum >/dev/null; then gum confirm "Install Aluminium?" || { echo "Cancelled; nothing changed."; exit 0; }
  else read -rp "Install Aluminium? [y/N] " a; [[ $a == [yY]* ]] || { echo "Cancelled; nothing changed."; exit 0; }; fi
fi
trap on_error ERR

# --- Backups and the previous look (kept from the first run) ----------------

mkdir -p "$STATE"
BACKUP=$(cat "$STATE/last-backup" 2>/dev/null || echo "$STATE/backup-$(date +%Y%m%d-%H%M%S)")
mkdir -p "$BACKUP"
echo "$BACKUP" > "$STATE/last-backup"
backup() { [[ -e $1 && ! -e $BACKUP$1 ]] && mkdir -p "$BACKUP$(dirname "$1")" && cp -a "$1" "$BACKUP$1" || true; }

if [[ ! -f $STATE/previous.env ]]; then
  gs() { gsettings get "$1" "$2" 2>/dev/null || echo "''"; }
  {
    printf 'PREV_THEME=%q\n' "$(omarchy theme current 2>/dev/null)"
    printf 'PREV_ICONS=%q\n' "$(omarchy icons current --id 2>/dev/null)"
    for k in font-name font-antialiasing font-hinting accent-color cursor-theme icon-theme; do
      printf 'PREV_%s=%q\n' "${k//-/_}" "$(gs org.gnome.desktop.interface $k)"
    done
    printf 'PREV_nautilus_zoom=%q\n' "$(gs org.gnome.nautilus.icon-view default-zoom-level)"
    printf 'PREV_dirs_first=%q\n' "$(gs org.gtk.gtk4.Settings.FileChooser sort-directories-first)"
  } > "$STATE/previous.env"
fi

TMP=$(mktemp -d)
trap 'rm -rf "$TMP"' EXIT

# --- Install ----------------------------------------------------------------

step "Packages: Inter font, Nautilus, Quick Look (sushi)"
omarchy pkg add inter-font nautilus sushi

step "MacTahoe icons (vinceliuice/MacTahoe-icon-theme, GPL-3.0)"
git clone -q --depth 1 https://github.com/vinceliuice/MacTahoe-icon-theme "$TMP/mactahoe"
(cd "$TMP/mactahoe" && ./install.sh >/dev/null)
[[ -d $ICONS/MacTahoe-dark ]] || die "MacTahoe icons didn't install."

step "macOS cursor (ful1e5/apple_cursor, GPL-3.0)"
curl -fsSL --retry 3 https://github.com/ful1e5/apple_cursor/releases/download/v2.0.1/macOS.tar.xz | tar -xJ -C "$TMP"
rm -rf "$ICONS/macOS" && mv "$TMP/macOS" "$ICONS/macOS"

step "Omarchy app icons from MacTahoe"
set_dir=$CFG/omarchy/icons/aluminium
mkdir -p "$set_dir"
while read -r name src; do
  [[ -e $ICONS/MacTahoe/apps/scalable/$src.svg ]] && cp -L "$ICONS/MacTahoe/apps/scalable/$src.svg" "$set_dir/$name.svg"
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
# and enlarge the logo to fill the space. The original is kept as .orig.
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
cp "$KIT/hypr/aluminium.lua" "$KIT/hypr/aluminium-titlebars.lua" "$CFG/hypr/"
grep -q 'require("hypr.aluminium")' "$CFG/hypr/hyprland.lua" ||
  printf '\n-- Aluminium (macOS look); keep last so it wins over the toggles.\nrequire("hypr.aluminium")\n' >> "$CFG/hypr/hyprland.lua"
# Titlebars must load before Omarchy's toggles, which add the titlebar buttons.
grep -q 'require("hypr.aluminium-titlebars")' "$CFG/hypr/hyprland.lua" ||
  sed -i '/require("default.hypr.toggles")/i -- Aluminium traffic lights; must stay above the toggles.\nrequire("hypr.aluminium-titlebars")' "$CFG/hypr/hyprland.lua"
omarchy hyprland window transparency opaque >/dev/null 2>&1 || true
if hyprctl reload >/dev/null 2>&1; then
  errs=$(hyprctl configerrors 2>/dev/null | grep -v '^\s*$' || true)
  if grep -qi aluminium <<<"$errs"; then
    sed -i '/require("hypr.aluminium\(-titlebars\)\?")/d; /-- Aluminium (macOS look)/d; /-- Aluminium traffic lights/d' "$CFG/hypr/hyprland.lua"
    hyprctl reload >/dev/null 2>&1 || true
    echo "Hyprland rejected Aluminium's Hyprland files, so they were switched off again:" >&2
    echo "$errs" >&2
    echo "Please report this at https://github.com/edva-code/omarchy-aluminium/issues" >&2
  fi
fi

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
  | .bar.layout.right = ($all | map(select(.id | IN("omarchy.menu", "omarchy.clock") or test("[.](workspaces|workspace-dots|active-window|app-menus)$") or startswith("aluminium.") | not))) + ((if $clock == [] then [{id: "omarchy.clock"}] else $clock end) | map(.format = "ddd d MMM HH:mm"))
  | .bar.layout |= with_entries(.value |= map(if .id == "omarchy.power" then .id = "aluminium.power" else . end))
  | .dock.position = "bottom" | .dock.visibility = "first-app" | .dock.background = "glassy"
  | .dock.pinned = ((.dock.pinned // []) | map(if . == "folio" then "org.gnome.Nautilus" else . end))
' "$shell" > "$TMP/shell.json"
jq -e '.bar.id == "aluminium.bar"' "$TMP/shell.json" >/dev/null && mv "$TMP/shell.json" "$shell"

step "Finder: Nautilus opens folders, Finder-style defaults"
backup "$CFG/mimeapps.list"
xdg-mime default org.gnome.Nautilus.desktop inode/directory
gsettings set org.gnome.nautilus.icon-view default-zoom-level 'small-plus'
gsettings set org.gtk.gtk4.Settings.FileChooser sort-directories-first false

step "Theme: Aluminium"
if [[ -d $CFG/omarchy/themes/aluminium ]]; then omarchy theme set aluminium; else omarchy theme install "$THEME_REPO"; fi

step "Restarting the shell"
omarchy restart shell >/dev/null 2>&1 || true

# --- Check the result -------------------------------------------------------

trap - ERR
ok=1
check() { if eval "$2"; then printf '  \e[32m✓\e[0m %s\n' "$1"; else printf '  \e[31m✗\e[0m %s\n' "$1"; ok=0; fi; }
step "Checking the install"
check "Menu bar plugins" '[[ -f $CFG/omarchy/plugins/aluminium.bar/manifest.json && -f $CFG/omarchy/plugins/aluminium.app-menus/manifest.json ]]'
check "Bar switched to the Aluminium bar" 'jq -e ".bar.id == \"aluminium.bar\"" "$CFG/omarchy/shell.json" >/dev/null'
check "Hyprland loads aluminium.lua" 'grep -q "require(\"hypr.aluminium\")" "$CFG/hypr/hyprland.lua"'
check "Traffic-light titlebars" 'grep -q "require(\"hypr.aluminium-titlebars\")" "$CFG/hypr/hyprland.lua"'
check "MacTahoe icons and macOS cursor" '[[ -d $ICONS/MacTahoe-dark && -d $ICONS/macOS ]]'
check "Aluminium theme" '[[ -d $CFG/omarchy/themes/aluminium ]]'

echo
if (( ok )); then
  bold "Done. Log out and back in once so the menu font and cursor reach every app."
else
  bold "Installed with problems (marked ✗ above). Run ./install.sh again, or ./uninstall.sh to undo."
fi
echo "Backups: $BACKUP"

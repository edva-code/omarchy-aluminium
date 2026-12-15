#!/bin/bash
# Undo install.sh: put back the files it backed up, your previous theme, icons
# and font settings, and remove everything it added.
#   ./uninstall.sh         keep downloaded icons, cursor, theme and packages
#   ./uninstall.sh --all   remove those too (asks before removing packages)
set -uo pipefail

CFG=${XDG_CONFIG_HOME:-$HOME/.config}
ICONS=$HOME/.local/share/icons
STATE=$HOME/.local/state/omarchy-aluminium
ALL=0
ASSUME_YES=0

for arg in "$@"; do
  case $arg in
  --all) ALL=1 ;;
  -y | --yes) ASSUME_YES=1 ;;
  -h | --help) sed -n '2,5p' "$0" | sed 's/^# \{0,1\}//'; exit 0 ;;
  *) echo "Unknown option: $arg (try --help)" >&2; exit 1 ;;
  esac
done

bold() { printf '\e[1m%s\e[0m\n' "$*"; }
step() { printf '\n\e[1;34m==>\e[0m \e[1m%s\e[0m\n' "$*"; }
ask() {
  (( ASSUME_YES )) && return 0
  [[ -t 0 ]] || return 1
  if command -v gum >/dev/null; then gum confirm "$1"; else read -rp "$1 [y/N] " a; [[ $a == [yY]* ]]; fi
}

[[ $EUID -ne 0 ]] || { echo "Run this as your normal user, not with sudo." >&2; exit 1; }

echo
bold "This removes Aluminium and puts your desktop back as it was before."
(( ALL )) && echo "With --all it also deletes the MacTahoe icons, the macOS cursor and the Aluminium theme."
ask "Remove Aluminium?" || { echo "Cancelled; nothing changed."; exit 0; }

BACKUP=$(cat "$STATE/last-backup" 2>/dev/null || true)
PREV_THEME="" PREV_ICONS=""
[[ -f $STATE/previous.env ]] && source "$STATE/previous.env"

step "Restoring your backed-up files"
if [[ -n $BACKUP && -d $BACKUP ]]; then
  (cd "$BACKUP" && find . -type f -print0) | while IFS= read -r -d '' f; do
    f=${f#./}
    mkdir -p "$(dirname "/$f")" && cp -a "$BACKUP/$f" "/$f"
  done
  echo "Restored bar layout, hyprland.lua and default apps from $BACKUP"
else
  echo "No backup found; switching the bar back to Omarchy's."
  shell=$CFG/omarchy/shell.json
  [[ -f $shell ]] && jq '
    .bar.id = "omarchy.bar" | .bar.centerAnchor = null
    | .bar.layout |= with_entries(.value |= (map(if .id == "aluminium.power" then .id = "omarchy.power" elif .id == "aluminium.workspaces" then .id = "omarchy.workspaces" else . end) | map(select(.id | startswith("aluminium.") | not))))
  ' "$shell" > "$shell.tmp" && mv "$shell.tmp" "$shell"
fi

step "Removing Aluminium's files"
sed -i '/require("hypr.aluminium\(-titlebars\)\?")/d; /-- Aluminium (macOS look)/d; /-- Aluminium traffic lights/d' "$CFG/hypr/hyprland.lua" 2>/dev/null
rm -f "$CFG/hypr/aluminium.lua" "$CFG/hypr/aluminium-titlebars.lua" \
  "$CFG/fontconfig/conf.d/60-aluminium-ui.conf" \
  "$CFG/uwsm/env.d/60-aluminium-menu-font" \
  "$CFG/omarchy/hooks/theme-set.d/aluminium-icons.sh"
rm -rf "$CFG/omarchy/plugins"/aluminium.*
fc-cache -f >/dev/null 2>&1

step "Restoring your theme, icons and fonts"
if [[ $(omarchy theme current 2>/dev/null) == Aluminium ]]; then
  if [[ -n $PREV_THEME && $PREV_THEME != Aluminium ]]; then omarchy theme set "$PREV_THEME" >/dev/null 2>&1 && echo "Theme: $PREV_THEME"
  elif (( ALL )); then omarchy theme set "Tokyo Night" >/dev/null 2>&1 && echo "Theme: Tokyo Night"; fi
fi
if [[ $(omarchy icons current --id 2>/dev/null) == aluminium ]]; then
  omarchy icons set "${PREV_ICONS:-papercraft}" >/dev/null 2>&1 && echo "App icons: ${PREV_ICONS:-papercraft}"
fi
restore() {  # schema key saved-value
  if [[ -n $3 && $3 != "''" ]]; then gsettings set "$1" "$2" "$3" 2>/dev/null; else gsettings reset "$1" "$2" 2>/dev/null; fi
}
for k in font-name font-antialiasing font-hinting accent-color cursor-theme icon-theme; do
  v=PREV_${k//-/_}
  restore org.gnome.desktop.interface "$k" "${!v:-}"
done
restore org.gnome.nautilus.icon-view default-zoom-level "${PREV_nautilus_zoom:-}"
restore org.gtk.gtk4.Settings.FileChooser sort-directories-first "${PREV_dirs_first:-}"

if (( ALL )); then
  step "Deleting downloaded icons, cursor and theme"
  rm -rf "$ICONS/MacTahoe" "$ICONS/MacTahoe-dark" "$ICONS/MacTahoe-light" "$ICONS/macOS" "$CFG/omarchy/icons/aluminium"
  [[ $(omarchy theme current 2>/dev/null) == Aluminium ]] || rm -rf "$CFG/omarchy/themes/aluminium"
  echo "Done."
  if ask "Also uninstall the packages inter-font, nautilus and sushi?"; then
    xdg-mime default folio.desktop inode/directory 2>/dev/null
    omarchy pkg drop nautilus sushi inter-font
  fi
fi

rm -rf "$STATE"
hyprctl reload >/dev/null 2>&1 || true
omarchy restart shell >/dev/null 2>&1 || true

echo
bold "Aluminium is removed. Log out and back in once so every app drops the Inter font and macOS cursor."
(( ALL )) || echo "The downloaded icons, cursor and theme are still there; run ./uninstall.sh --all to delete them too."

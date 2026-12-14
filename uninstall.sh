#!/bin/bash
# Undo install.sh: restore the files it backed up and remove what it added.
# Packages (inter-font, nautilus, sushi), MacTahoe icons, the cursor and the
# Aluminium theme stay installed; switch theme/icons in Omarchy's menu.
set -euo pipefail

CFG=${XDG_CONFIG_HOME:-$HOME/.config}
STATE=$HOME/.local/state/omarchy-aluminium
BACKUP=$(cat "$STATE/last-backup" 2>/dev/null || true)

# Restore every file the installer backed up (shell.json, hyprland.lua, mimeapps.list, plugins).
if [[ -d $BACKUP ]]; then
  (cd "$BACKUP" && find . -type f -print0) | while IFS= read -r -d '' f; do
    mkdir -p "$(dirname "/${f#./}")" && cp -a "$BACKUP/${f#./}" "/${f#./}"
  done
  echo "Restored files from $BACKUP"
  rm -f "$STATE/last-backup"
else
  echo "No backup found; removing Aluminium's own files only."
  jq '.bar.id = "omarchy.bar" | .bar.layout.left = ([{id: "omarchy.menu"}, {id: "omarchy.workspaces"}] + ((.bar.layout.left // []) | map(select(.id | startswith("aluminium.") or . == "omarchy.menu" | not)))) | .bar.layout.center = ((.bar.layout.center // []) | map(select(.id | startswith("aluminium.") | not))) | .bar.centerAnchor = null' \
    "$CFG/omarchy/shell.json" > "$CFG/omarchy/shell.json.tmp" && mv "$CFG/omarchy/shell.json.tmp" "$CFG/omarchy/shell.json"
fi

sed -i '/require("hypr.aluminium")/d; /-- Aluminium (macOS look)/d' "$CFG/hypr/hyprland.lua"
rm -f "$CFG/hypr/aluminium.lua" \
  "$CFG/fontconfig/conf.d/60-aluminium-ui.conf" \
  "$CFG/uwsm/env.d/60-aluminium-menu-font" \
  "$CFG/omarchy/hooks/theme-set.d/aluminium-icons.sh"
rm -rf "$CFG/omarchy/plugins"/aluminium.*
fc-cache -f >/dev/null
gsettings reset org.gnome.desktop.interface font-name
gsettings reset org.gnome.desktop.interface cursor-theme

hyprctl reload >/dev/null 2>&1 || true
omarchy restart shell >/dev/null 2>&1 || true
echo "Aluminium removed. Pick another theme and icon set from the Omarchy menu if you like."

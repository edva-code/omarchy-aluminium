#!/bin/bash
# Aluminium: Omarchy resets GTK/Qt icons to Adwaita on every theme change.
# Put MacTahoe icons (light/dark to match the theme) and the Inter UI font back.
mode=$(omarchy-theme-color --file "$HOME/.local/state/omarchy/current/theme/colors.toml" mode 2>/dev/null)
[[ $mode == light ]] && icons=MacTahoe-light || icons=MacTahoe-dark
[[ -d $HOME/.local/share/icons/$icons ]] || exit 0

gsettings set org.gnome.desktop.interface icon-theme "$icons"

cfg="${XDG_CONFIG_HOME:-$HOME/.config}/qtengine/config.json"
if [[ -f $cfg ]]; then
  real=$(realpath "$cfg")
  jq --arg i "$icons" '.theme.iconTheme = $i | .theme.font.family = "Inter" | .theme.font.size = 10' "$real" >"$real.tmp" && mv "$real.tmp" "$real"
fi

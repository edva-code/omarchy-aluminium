-- Aluminium: macOS-style look and feel for Omarchy.
-- Loaded last in hyprland.lua so it wins over Omarchy's corner/glass toggles
-- (so `omarchy hyprland corners ...` no longer changes anything; edit here).

hl.config({
  general = {
    -- macOS 15 tiling "with margins": small even gaps, hairline outline.
    gaps_in = 4,
    gaps_out = 8,
    border_size = 1,
    -- Hairline outline, like a macOS window edge (any theme).
    col = { active_border = "rgba(ffffff26)", inactive_border = "rgba(ffffff10)" },
  },

  decoration = {
    -- Large continuous-curvature (squircle) corners; power 4 ~ Apple's curve.
    rounding = 14,
    rounding_power = 4.0,

    -- Focused window "lifted" by a wide soft shadow; inactive ones flatter.
    shadow = {
      enabled = true,
      range = 40,
      render_power = 3,
      offset = { 0, 12 },
      color = "rgba(00000070)",
      color_inactive = "rgba(00000035)",
    },

    -- Frosted glass behind the bar, dock, menus and notifications.
    blur = {
      enabled = true,
      size = 10,
      passes = 3,
      new_optimizations = true,
      xray = false,
      contrast = 1.0,
      brightness = 0.85,
      noise = 0.01,
      vibrancy = 0.2,
      vibrancy_darkness = 0.2,
      popups = true,
    },
  },
})

-- Glass surfaces: blur whatever is behind the shell's translucent layers.
hl.layer_rule({
  match = { namespace = "^omarchy-(menu|notifications|osd|dock|dock-apps|dock-preview|clipboard|emojis|keyboard-panel|reminders)$" },
  blur = true,
  ignore_alpha = 0.3,
})

-- Motion: fast-out, soft settle, no bounce (Apple springs at critical damping).
-- Speed is in tenths of a second.
hl.curve("macSpring", { type = "bezier", points = { { 0.32, 0.72 }, { 0, 1 } } })
hl.curve("macPop", { type = "bezier", points = { { 0.2, 0.9 }, { 0.1, 1.0 } } })
hl.curve("macOut", { type = "bezier", points = { { 0.4, 0 }, { 1, 1 } } })

hl.animation({ leaf = "global", enabled = true, speed = 4, bezier = "macSpring" })
hl.animation({ leaf = "border", enabled = true, speed = 3, bezier = "macSpring" })
hl.animation({ leaf = "windows", enabled = true, speed = 3.5, bezier = "macSpring" })
-- New window: fade in while scaling 95% -> 100% (~0.2 s). Close: quick shrink.
hl.animation({ leaf = "windowsIn", enabled = true, speed = 2.5, bezier = "macPop", style = "popin 95%" })
hl.animation({ leaf = "windowsOut", enabled = true, speed = 1.5, bezier = "macOut", style = "popin 95%" })
hl.animation({ leaf = "windowsMove", enabled = true, speed = 3.5, bezier = "macSpring" })
hl.animation({ leaf = "fade", enabled = true, speed = 2, bezier = "macSpring" })
hl.animation({ leaf = "fadeIn", enabled = true, speed = 2, bezier = "macSpring" })
hl.animation({ leaf = "fadeOut", enabled = true, speed = 1.5, bezier = "macOut" })
-- Menus/popovers appear almost instantly with a short fade.
hl.animation({ leaf = "layersIn", enabled = true, speed = 1.5, bezier = "macSpring", style = "fade" })
hl.animation({ leaf = "layersOut", enabled = true, speed = 1.2, bezier = "macOut", style = "fade" })
-- Spaces: the whole screen slides sideways (~0.4 s), and follows the fingers.
hl.animation({ leaf = "workspaces", enabled = true, speed = 4, bezier = "macSpring", style = "slide" })
hl.animation({ leaf = "specialWorkspace", enabled = true, speed = 3.5, bezier = "macSpring", style = "slidevert" })

-- Trackpad: 3-finger swipe drags between Spaces 1:1 and can be reversed mid-way
-- (replaces Omarchy's jump-at-the-end left/right gestures).
hl.gesture({ fingers = 3, direction = "left", action = "unset" })
hl.gesture({ fingers = 3, direction = "right", action = "unset" })
hl.gesture({ fingers = 3, direction = "horizontal", action = "workspace" })

-- macOS shortcuts Omarchy doesn't already cover (Super = Cmd; Super+C/V/X/A,
-- Super+Q close, Super+M minimize and Super+Space launcher exist already).
o.bind("SUPER + CTRL + Q", "Lock screen (Ctrl+Cmd+Q)", "omarchy-system-lock")
o.bind("SUPER + ALT + ESCAPE", "Force quit (Cmd+Opt+Esc)", "hyprctl kill")

-- macOS pointer (black arrow, white outline) from ful1e5/apple_cursor,
-- installed by install.sh in ~/.local/share/icons/macOS.
hl.env("XCURSOR_THEME", "macOS")

-- Finder: Nautilus instead of Folio.
o.rebind("SUPER + SHIFT + F", "File manager", { launch = "nautilus --new-window" })
o.rebind("SUPER + ALT + SHIFT + F", "File manager (cwd)", 'uwsm-app -- nautilus --new-window "$(omarchy-cmd-terminal-cwd)"')

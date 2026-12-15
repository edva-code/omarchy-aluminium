-- macOS traffic lights on the titlebars Omarchy draws for floating windows.
-- Must load before default.hypr.toggles: Omarchy loads the titlebar plugin and
-- adds its own right-hand buttons there, and the plugin can't remove a button,
-- so its add_button is swapped for one that adds the three dots instead.
-- Aluminium's install.sh requires this file just before default.hypr.toggles.

local window = [[window = "address:%WINDOW%"]]
local real_load = hl.plugin.load

hl.plugin.load = function(...)
  local result = real_load(...)
  local hyprbars = hl.plugin.hyprbars
  if not hyprbars or hyprbars.mac_lights then
    return result
  end

  local add_button = hyprbars.add_button
  hyprbars.mac_lights = true
  hyprbars.add_button = function(button)
    -- Omarchy adds close first; the rest of its buttons are dropped.
    if button.shape ~= "close" then
      return
    end

    -- Runs after Omarchy's own titlebar config, so these settings win.
    hl.config({
      plugin = {
        hyprbars = {
          bar_buttons_alignment = "left",
          bar_text_align = "center",
          bar_padding = 12,
          bar_button_padding = 8,
          button_rounding = -1, -- circular dots
          icon_on_hover = true, -- ×, −, + appear only under the pointer
          inactive_button_color = "rgba(ffffff26)", -- gray dots on unfocused windows
        },
      },
    })

    -- Left-aligned buttons go left to right in the order added.
    for _, light in ipairs({
      { color = "rgb(ff5f57)", glyph = "rgb(4d0000)", icon = "×", shape = "close",
        action = "hyprctl dispatch 'hl.dsp.window.close({ " .. window .. " })'" },
      { color = "rgb(febc2e)", glyph = "rgb(5c3b00)", icon = "−", shape = "minimize",
        action = "omarchy-hyprland-window-minimize %WINDOW%" },
      { color = "rgb(28c840)", glyph = "rgb(0a4d14)", icon = "+", shape = "maximize",
        action = "hyprctl dispatch 'hl.dsp.window.fullscreen({ mode = \"maximized\", action = \"toggle\", " .. window .. " })'" },
    }) do
      add_button({
        bg_color = light.color,
        fg_color = light.glyph,
        size = 12,
        icon = light.icon,
        shape = light.shape,
        action = light.action,
      })
    end
  end

  return result
end

-- Hairline outline like macOS, on windows in a floating workspace.
o.window({ tag = "omarchy-floating-workspace" }, { border_color = "rgba(ffffff33) rgba(ffffff1a)" })

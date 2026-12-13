require("config-sections.monitors")
require("config-sections.autostart")
require("config-sections.environment")
require("config-sections.permissions")
require("config-sections.look-and-feel")
require("config-sections.animations")
require("config-sections.misc")
require("config-sections.input")
require("config-sections.keybindings")
require("config-sections.windows-and-workspaces")


-- Apply the generated Noctalia palette without adding it to the config watcher.
-- Wallpaper changes update the same palette via hyprctl eval, not a full reload.
local configHome = os.getenv("XDG_CONFIG_HOME") or os.getenv("HOME") .. "/.config"
local palettePath = configHome .. "/noctalia/hyprland-live.lua"
local paletteFile = io.open(palettePath, "r")
if paletteFile then
  local source = paletteFile:read("*a")
  paletteFile:close()
  local ok, palette = pcall(function()
    return assert(load(source, "@" .. palettePath))()
  end)
  if ok then
    palette.apply_theme()
  end
end

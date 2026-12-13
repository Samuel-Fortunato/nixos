---------------------
---- MY PROGRAMS ----
---------------------

-- Commands shared by the keybinding configuration
local M            = {}

M.terminal         = "kitty"
M.fileManager      = "kitty --class yazi -e yazi"
M.guiFileManager   = "thunar"
M.browser          = "google-chrome-stable"
M.chatgpt          = os.getenv("HYPRLAND_CHATGPT_COMMAND") or "chatgpt --new-window"
M.calculator       = "gnome-calculator"
M.noctalia         = "noctalia"

return M

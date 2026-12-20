---------------------
---- MY PROGRAMS ----
---------------------

-- Commands shared by the keybinding configuration
local M            = {}

M.terminal         = "kitty"
-- The dedicated explorer has its own identity, independent of ordinary Yazi sessions.
M.fileManagerClass = "file-explorer"
M.fileManager      = "kitty --class " .. M.fileManagerClass .. " -e env YAZI_EXPLORER_WORKSPACE=E yazi"
M.guiFileManager   = "thunar"
M.browser          = "google-chrome-stable"
M.whatsappClass    = "chrome-hnpfjngllnobngcgfapefoaidbinmjnm-Default"
M.whatsapp         = M.browser .. " --profile-directory=Default --app-id=hnpfjngllnobngcgfapefoaidbinmjnm"
M.spotify          = "spotify"
M.chatgpt          = os.getenv("HYPRLAND_CHATGPT_COMMAND") or "chatgpt --new-window"
M.calculator       = "gnome-calculator"
M.noctalia         = "noctalia"

return M

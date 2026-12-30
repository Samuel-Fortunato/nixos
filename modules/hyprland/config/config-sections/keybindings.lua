-- Keybindings
local prog = require("config-sections.programs")
local specialWorkspaces = require("config-sections.special-workspaces")

local mainMod = "SUPER"
local noctalia = "noctalia msg "

-- Window management
hl.bind(mainMod .. " + Q", function()
	-- Hide the persistent explorer; keep normal close behavior everywhere else.
	if not specialWorkspaces.hide_explorer() then
		hl.dispatch(hl.dsp.window.close())
	end
end)
local shutdownHyprlandBind = hl.bind(mainMod .. " + M",
	hl.dsp.exec_cmd("command -v hyprshutdown >/dev/null 2>&1 && hyprshutdown || hyprctl dispatch 'hl.dsp.exit()'"))
shutdownHyprlandBind:set_enabled(false)

hl.bind(mainMod .. " + D", hl.dsp.window.float())
hl.bind(mainMod .. " + SHIFT + D", hl.dsp.window.pin())
-- Workspaces 1–4 use scrolling during the daily trial (see workspace rules).
-- Keep existing maximization/split shortcuts for dwindle and floating windows.
local function scrolling_tiled()
	local win = hl.get_active_window()
	local ws = win and win.workspace
	return win and not win.floating and ws and not ws.special
		and ws.id and ws.id >= 1 and ws.id <= 4
end

hl.bind(mainMod .. " + F", function()
	if scrolling_tiled() then
		hl.dispatch(hl.dsp.layout("colresize +conf"))
	else
		hl.dispatch(hl.dsp.window.fullscreen({ mode = "maximized" }))
	end
end)
hl.bind(mainMod .. " + X", function()
	if scrolling_tiled() then
		hl.dispatch(hl.dsp.layout("consume_or_expel next"))
	else
		hl.dispatch(hl.dsp.layout("togglesplit"))
	end
end)
hl.bind(mainMod .. " + SHIFT + X", function()
	if scrolling_tiled() then
		hl.dispatch(hl.dsp.layout("consume_or_expel prev"))
	end
end)
-- Move entire columns without changing the existing individual-window moves.
hl.bind(mainMod .. " + ALT + h", function()
	if scrolling_tiled() then
		hl.dispatch(hl.dsp.layout("swapcol l"))
	end
end)
hl.bind(mainMod .. " + ALT + l", function()
	if scrolling_tiled() then
		hl.dispatch(hl.dsp.layout("swapcol r"))
	end
end)
hl.bind(mainMod .. " + SHIFT + F", hl.dsp.window.fullscreen({ mode = "fullscreen" }))
hl.bind(mainMod .. " + CTRL + F",
	hl.dsp.window.fullscreen_state({
		internal = 0,
		client = 2,
		action = "toggle",
	}))

-- Window focus (Vim directions)
hl.bind(mainMod .. " + h", hl.dsp.focus({ direction = "left" }))
hl.bind(mainMod .. " + l", hl.dsp.focus({ direction = "right" }))
hl.bind(mainMod .. " + k", hl.dsp.focus({ direction = "up" }))
hl.bind(mainMod .. " + j", hl.dsp.focus({ direction = "down" }))

-- Move tiled windows by direction or floating windows by pixels
local function move_window(direction, dx, dy)
	return function()
		local win = hl.get_active_window()
		if win == nil then return end

		if win.floating then
			hl.dispatch(hl.dsp.window.move({
				x = dx,
				y = dy,
				relative = true
			}))
		else
			hl.dispatch(hl.dsp.window.move({
				direction = direction
			}))
		end
	end
end

hl.bind(mainMod .. " + SHIFT + h", move_window("left", -30, 0), { repeating = true })
hl.bind(mainMod .. " + SHIFT + l", move_window("right", 30, 0), { repeating = true })
hl.bind(mainMod .. " + SHIFT + k", move_window("up", 0, -30), { repeating = true })
hl.bind(mainMod .. " + SHIFT + j", move_window("down", 0, 30), { repeating = true })

-- Resize windows
hl.bind(mainMod .. " + CTRL + h", hl.dsp.window.resize({ x = -30, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + l", hl.dsp.window.resize({ x = 30, y = 0, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + k", hl.dsp.window.resize({ x = 0, y = -30, relative = true }), { repeating = true })
hl.bind(mainMod .. " + CTRL + j", hl.dsp.window.resize({ x = 0, y = 30, relative = true }), { repeating = true })

-- Numbered workspaces: switch or move the active window
for i = 1, 10 do
	local key = i % 10 -- 10 maps to key 0

	hl.bind(mainMod .. " + " .. key,
		hl.dsp.focus({ workspace = i, on_current_monitor = true }))
	hl.bind(mainMod .. " + SHIFT + " .. key,
		hl.dsp.window.move({ workspace = i }))
end

-- Toggle between the two most recently used workspaces
hl.config({ binds = { allow_workspace_cycles = true } })
hl.bind(mainMod .. " + Tab", hl.dsp.focus({ workspace = "previous" }))

-- Next empty workspace
hl.bind(mainMod .. " + apostrophe",
	hl.dsp.focus({ workspace = "emptym" }))
hl.bind(mainMod .. " + SHIFT + apostrophe",
	hl.dsp.window.move({ workspace = "emptym" }))

-- Dedicated apps and generic scratchpad share the same movement convention.
specialWorkspaces.bind(mainMod)
hl.bind(mainMod .. "+UP", hl.dsp.window.move({ workspace = "special:A", follow = false }))
hl.bind(mainMod .. "+DOWN", hl.dsp.window.move({ workspace = "+0" }))

-- Scroll through existing workspaces with mainMod + scroll
hl.bind(mainMod .. " + mouse_down",
	hl.dsp.focus({ workspace = "m+1" }))
hl.bind(mainMod .. " + mouse_up",
	hl.dsp.focus({ workspace = "m-1" }))

-- Move/resize windows with mainMod + LMB/RMB and dragging
hl.bind(mainMod .. " + mouse:272", hl.dsp.window.drag(), { mouse = true })
hl.bind(mainMod .. " + SHIFT + mouse:272", hl.dsp.window.resize(), { mouse = true })
hl.bind(mainMod .. " + mouse:273", hl.dsp.window.resize(), { mouse = true })

-- Volume controls
hl.bind("XF86AudioRaiseVolume", hl.dsp.exec_cmd(noctalia .. "volume-up 2"), { locked = true, repeating = true })
hl.bind("XF86AudioLowerVolume", hl.dsp.exec_cmd(noctalia .. "volume-down 2"), { locked = true, repeating = true })
hl.bind("XF86AudioMute", hl.dsp.exec_cmd(noctalia .. "volume-mute"), { locked = true })

-- Independent monitor brightness: internal backlight or external DDC/CI
local brightness = "brightnessctl -c backlight -e3 --min-value=1 -m set "

-- Shared custom brightness OSD
local brightnessOsd = [[
 | jq -Rc '
  rtrimstr("%") | tonumber | {
    icon: (if . < 40 then "brightness-low" else "brightness-high" end),
    value: "\(.)%",
    progress: (. / 100)
  }' | while IFS= read -r payload; do
    noctalia msg osd-show "$payload"
  done
]]

local function adjust_brightness(up)
	return function()
		local monitor = hl.get_active_monitor()
		if not monitor then return end

		if monitor.name:match("^eDP%-") or monitor.name:match("^LVDS%-") or monitor.name:match("^DSI%-") then
			local step = up and "5%+" or "5%-"

			hl.exec_cmd(
				brightness .. step
				.. " | cut -d, -f4"
				.. brightnessOsd
			)
		else
			local step = up and 5 or -5
			hl.exec_cmd(string.format("hypr-ddc-brightness %q %d", monitor.name, step))
		end
	end
end

hl.bind("XF86MonBrightnessUp", adjust_brightness(true),
	{ locked = true, repeating = true })

hl.bind("XF86MonBrightnessDown", adjust_brightness(false),
	{ locked = true, repeating = true })

-- Media playback via Noctalia
hl.bind("XF86AudioNext", hl.dsp.exec_cmd(noctalia .. "media next"), { locked = true })
hl.bind("XF86AudioPlay", hl.dsp.exec_cmd(noctalia .. "media toggle"), { locked = true })
hl.bind("XF86AudioStop", hl.dsp.exec_cmd(noctalia .. "media next-player"), { locked = true })
hl.bind("XF86AudioPrev", hl.dsp.exec_cmd(noctalia .. "media previous"), { locked = true })

-- Temporarily rotate the focused monitor using Hyprland directly.
for key, transform in pairs({ Down = 0, Right = 1, Up = 2, Left = 3 }) do
	hl.bind(mainMod .. " + SHIFT + " .. key, function()
		local monitor = hl.get_active_monitor()
		hl.monitor({
			output = monitor.name,
			mode = string.format(
				"%dx%d@%.3f",
				monitor.mode.width,
				monitor.mode.height,
				monitor.mode.refresh_rate
			),
			position = string.format("%dx%d", monitor.x, monitor.y),
			scale = monitor.scale,
			transform = transform,
		})
	end)
end

-- Application launchers and screenshots
hl.bind(mainMod .. " + BACKSPACE", hl.dsp.exec_cmd(prog.terminal))
hl.bind(mainMod .. " + RETURN", hl.dsp.exec_cmd(prog.chatgpt))
hl.bind(mainMod .. " + SHIFT + RETURN", hl.dsp.exec_cmd(prog.browser))
hl.bind("XF86Calculator", hl.dsp.exec_cmd(prog.calculator))
hl.bind("PRINT", hl.dsp.exec_cmd(noctalia .. "screenshot-region"))
hl.bind("CTRL + PRINT", hl.dsp.exec_cmd(noctalia .. "screenshot-fullscreen pick"))
hl.bind("SHIFT + PRINT", hl.dsp.exec_cmd(noctalia .. "screenshot-annotate"))
hl.bind(mainMod .. " + CTRL + E", hl.dsp.exec_cmd(prog.guiFileManager))

-- Noctalia panels
hl.bind(mainMod .. "+DELETE", hl.dsp.exec_cmd(noctalia .. "panel-toggle session"))
hl.bind(mainMod .. "+V", hl.dsp.exec_cmd(noctalia .. "panel-toggle clipboard"))
hl.bind(mainMod .. "+T", hl.dsp.exec_cmd(noctalia .. "panel-toggle ashur-d/wallpaper-widget:hub"))
hl.bind(mainMod .. "+P", hl.dsp.exec_cmd(noctalia .. "panel-toggle omerfuyar/screen-control:panel"))

-- Notifications
hl.bind(mainMod .. "+PERIOD", hl.dsp.exec_cmd(noctalia .. "notification-clear-active"))
hl.bind(mainMod .. "+SHIFT+PERIOD", hl.dsp.exec_cmd(noctalia .. "notification-invoke-latest"))
hl.bind(mainMod .. "+CTRL+PERIOD", hl.dsp.exec_cmd(noctalia .. "notification-dnd-toggle"))
hl.bind(mainMod .. "+N", hl.dsp.exec_cmd(noctalia .. "panel-toggle control-center notifications"))

-- Launcher, settings, window switcher and bar
hl.bind(mainMod .. "+Space", hl.dsp.exec_cmd(noctalia .. "panel-toggle launcher"))
hl.bind(mainMod .. "+comma", hl.dsp.exec_cmd(noctalia .. "settings-toggle"))

hl.bind("ALT + Tab", hl.dsp.exec_cmd(noctalia .. "window-switcher hold"))
hl.bind("CTRL + ESCAPE", hl.dsp.exec_cmd(noctalia .. "panel-toggle control-center system"))
-- Ordered Super, manual bar visibility, and fullscreen transitions.
require("config-sections.bar-peek")

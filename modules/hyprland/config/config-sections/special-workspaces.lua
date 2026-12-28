-- Dedicated special workspaces launch their application only when needed.
-- A remains a generic scratchpad; all four retain Super+Shift+letter for moves.
local prog = require("config-sections.programs")
local M = {}

local dedicated = {
	W = { command = prog.whatsapp, class = prog.whatsappClass },
	S = { command = prog.spotify, class = "Spotify" },
	E = { command = prog.fileManager, class = prog.fileManagerClass },
}
local pending = {}
local opening_from_explorer = {}

local function workspace_name(w)
	return w and w.workspace and w.workspace.addressable_name
end

local function matches(w, spec)
	return w and (w.class == spec.class or w.initial_class == spec.class)
end

local function is_visible(letter, monitor)
	local ws = hl.get_active_special_workspace(monitor)
	return ws ~= nil and ws.addressable_name == "special:" .. letter
end

local function find_app(letter)
	local fallback
	for _, w in ipairs(hl.get_windows()) do
		if w.mapped and matches(w, dedicated[letter]) then
			if workspace_name(w) == "special:" .. letter then return w end
			fallback = fallback or w
		end
	end
	return fallback
end

local function show(letter)
	if not is_visible(letter) then
		hl.dispatch(hl.dsp.workspace.toggle_special(letter))
	end
end

local function toggle(letter)
	local app = find_app(letter)
	if app then
		if workspace_name(app) ~= "special:" .. letter then
			hl.dispatch(hl.dsp.window.move({ window = app, workspace = "special:" .. letter, follow = false }))
			show(letter)
		else
			hl.dispatch(hl.dsp.workspace.toggle_special(letter))
		end
		return
	end

	if pending[letter] then return end
	local monitor = hl.get_active_monitor()
	if not monitor then return end

	-- The app may take a moment to map (or reuse a running process). Do not
	-- launch duplicates when the shortcut is pressed repeatedly in that time.
	local request = { monitor = monitor.id }
	pending[letter] = request
	hl.exec_cmd(dedicated[letter].command, { workspace = "special:" .. letter .. " silent" })
	hl.timer(function()
		if pending[letter] ~= request then return end
		pending[letter] = nil
		hl.notification.create({ text = "Could not open special workspace " .. letter .. ". Press the shortcut to retry.", timeout = 3000 })
	end, { timeout = 12000, type = "oneshot" })
end

-- Capture the underlying workspace before Hyprland applies new window rules.
-- This also handles apps which open directly on the normal workspace.
hl.on("window.open_early", function(w)
	local monitor = hl.get_active_monitor()
	local active = hl.get_active_window()
	if not monitor or not is_visible("E", monitor) or not matches(active, dedicated.E)
		 or workspace_name(active) ~= "special:E" then
		return
	end
	local normal = hl.get_active_workspace(monitor)
	if normal and not normal.special then
		opening_from_explorer[w.address] = { monitor = monitor.id, workspace = normal.addressable_name }
	end
end)

hl.on("window.open", function(w)
	local origin = opening_from_explorer[w.address]
	opening_from_explorer[w.address] = nil

	-- A dedicated app can be started by its own launcher (e.g. a Chrome PWA)
	-- as well as by the workspace shortcut. Its class rule handles both paths.
	for letter, spec in pairs(dedicated) do
		if matches(w, spec) then
			local request = pending[letter]
			if request then
				pending[letter] = nil
				local monitor = hl.get_active_monitor()
				if monitor and monitor.id == request.monitor then show(letter) end
			end
			return
		end
	end

	local monitor = w.monitor
	if not monitor or not w.workspace then return end
	local destination = workspace_name(w)
	local normal = hl.get_active_workspace(monitor)
	if not normal or normal.special then return end

	-- Applications launched while E is visible should not accumulate inside it.
	-- Manual moves to E are unaffected: this handler runs only on new windows.
	if destination == "special:E" then
		local target = normal.addressable_name
		if origin and origin.monitor == monitor.id then
			target = origin.workspace
		end
		hl.dispatch(hl.dsp.window.move({ window = w, workspace = target, follow = false }))
	elseif not origin or origin.monitor ~= monitor.id or destination ~= origin.workspace then
		return
	end

	-- Hide E only on the currently focused monitor, and only after a real
	-- external window has opened. Never switch monitors/workspaces unexpectedly.
	local focused = hl.get_active_monitor()
	if focused and focused.id == monitor.id and is_visible("E", monitor)
		 and workspace_name(w) == normal.addressable_name then
		hl.dispatch(hl.dsp.workspace.toggle_special("E"))
		if w.accepts_input then hl.dispatch(hl.dsp.focus({ window = w })) end
	end
end)

-- Avoid retaining the origin of a window which is destroyed before mapping.
hl.on("window.destroy", function(w)
	opening_from_explorer[w.address] = nil
end)

-- Only intercept a close request for the dedicated explorer itself.
function M.hide_explorer()
	local active = hl.get_active_window()
	local monitor = hl.get_active_monitor()
	if not monitor or not matches(active, dedicated.E)
		 or workspace_name(active) ~= "special:E" or not is_visible("E", monitor) then
		return false
	end

	hl.dispatch(hl.dsp.workspace.toggle_special("E"))
	return true
end

function M.bind(mod)
	for _, letter in ipairs({ "W", "S", "E", "A" }) do
		local key = letter
		local spec = dedicated[key]
		if spec then
			-- A class rule also covers applications that reuse an existing process.
			-- Escape classes such as org.example.App before constructing a regex.
			local pattern = "^" .. spec.class:gsub("([^%w_%-])", "\\%1") .. "$"
			hl.window_rule({ name = "special-" .. key, match = { class = pattern }, workspace = "special:" ..
			key .. " silent" })
			hl.bind(mod .. " + " .. key, function() toggle(key) end)
		else
			hl.bind(mod .. " + " .. key, hl.dsp.workspace.toggle_special(key))
		end
		hl.bind(mod .. " + SHIFT + " .. key, hl.dsp.window.move({ workspace = "special:" .. key, follow = false }))
	end
end

return M

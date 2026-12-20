--- @sync entry
local function entry()
	-- Only the dedicated explorer's top-level Yazi session hides E.
	-- A synchronous entry avoids counting this plugin as an unfinished task
	-- when passing a normal quit request to Yazi.
	if os.getenv("YAZI_EXPLORER_WORKSPACE") ~= "E" or os.getenv("YAZI_LEVEL") ~= "1" then
		return ya.emit("quit", {})
	end

	ya.emit("shell", { [[hyprctl eval 'local ws = hl.get_active_special_workspace(); if ws and ws.addressable_name == "special:E" then hl.dispatch(hl.dsp.workspace.toggle_special("E")) end']], orphan = true })
end

return { entry = entry }

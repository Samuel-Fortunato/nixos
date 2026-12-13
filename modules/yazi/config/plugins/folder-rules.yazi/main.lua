local function setup()
	-- Apply the default only when entering Downloads, not on subsequent sorts.
	ps.sub("cd", function()
		if cx.active.current.cwd:ends_with("Downloads") then
			ya.emit("sort", { "mtime", reverse = true, dir_first = false })
		end
	end)
end

return { setup = setup }

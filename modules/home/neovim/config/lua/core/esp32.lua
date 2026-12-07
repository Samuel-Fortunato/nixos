-- ESP-IDF commands use the project's devShell; no SDK installation logic here.
local M = {}
local ports = {}

-- Discover applications even before sdkconfig or a compilation database exists.
-- Do not descend into generated output, dependency trees, or hidden folders.
function M.projects(base)
	local clangd = require("lsp_config.clangd")
	local candidates = {}
	local function visit(dir)
		if clangd.is_project(dir) then
			table.insert(candidates, dir)
			return
		end
		local scan = vim.uv.fs_scandir(dir)
		if not scan then return end
		while true do
			local name, kind = vim.uv.fs_scandir_next(scan)
			if not name then break end
			if kind == "directory" and not name:match("^%.")
				and name ~= "build" and not name:match("^build%.")
				and not name:match("^cmake%-build%-")
				and name ~= "managed_components" and name ~= "CMakeFiles"
			then
				visit(dir .. "/" .. name)
			end
		end
	end
	visit(vim.fs.normalize(base))
	table.sort(candidates)
	return candidates
end

function M.with_project(callback)
	if vim.fn.executable("idf.py") ~= 1 then
		vim.notify("ESP-IDF: start Neovim inside the development environment.", vim.log.levels.WARN)
		return
	end
	local clangd = require("lsp_config.clangd")
	local root = clangd.buffer_project(0)
	if vim.api.nvim_buf_get_name(0) == "" or vim.bo.buftype ~= "" then
		root = root or clangd.project_root(vim.fn.getcwd())
	end
	if root then
		callback(root)
		return
	end
	-- Shared components belong to multiple applications. Ask instead of guessing.
	local base = vim.fs.root(0, { ".clangd", ".git" }) or vim.fn.getcwd()
	local candidates = M.projects(base)
	if #candidates == 0 then
		vim.notify("ESP-IDF: no application found.", vim.log.levels.WARN)
		return
	end
	vim.ui.select(candidates, { prompt = "ESP-IDF project:", format_item = function(path)
		return vim.fn.fnamemodify(path, ":~:.")
	end }, function(choice)
		if choice then callback(choice) end
	end)
end

local function command(root, actions, opts)
	opts = opts or {}
	local argv = { "idf.py" }
	if opts.serial and ports[root] then
		vim.list_extend(argv, { "-p", ports[root] })
	end
	vim.list_extend(argv, actions)
	if actions[1] == "menuconfig" then
		vim.list_extend(argv, { "--style", vim.env.MENUCONFIG_STYLE or "monochrome" })
	end
	return argv
end

function M.task(actions)
	if type(actions) == "string" then
		actions = { actions }
	end
	local action = table.concat(actions, " ")
	local monitor = vim.tbl_contains(actions, "monitor")
	local serial = monitor or vim.tbl_contains(actions, "flash") or vim.tbl_contains(actions, "app-flash")
	M.with_project(function(root)
		local refresh = action == "reconfigure"
			or (action == "build" and not vim.uv.fs_stat(root .. "/build/compile_commands.json"))
		local overseer = require("overseer")
		local task = overseer.new_task({
			name = "ESP-IDF: " .. action .. " (" .. vim.fs.basename(root) .. ")",
			cmd = command(root, actions, { serial = serial }),
			-- Keep the same interactive terminal and its scrollback on watcher restarts.
			strategy = monitor and { "jobstart", use_terminal = true, preserve_output = true } or nil,
			cwd = root,
			components = {
				{ "on_output_quickfix", open = false },
				{ "open_output", on_start = "never", on_complete = "failure", focus = false },
				"default",
			},
		})
		if refresh then
			task:subscribe("on_complete", function(_, status)
				if status == "SUCCESS" then
					vim.schedule(function()
						vim.cmd.checktime()
						require("lsp_config.clangd").restart(root)
					end)
				end
			end)
		end
		-- Keep the monitor visible in a regular split without interrupting editing.
		-- Watcher restarts reuse this buffer and do not open additional windows.
		if task:start() and monitor then
			local editor = vim.api.nvim_get_current_win()
			local width = vim.api.nvim_win_get_width(editor)
			local height = vim.api.nvim_win_get_height(editor)
			-- Terminal cells are roughly twice as tall as they are wide.
			-- Use a side split only when both panes will have enough columns.
			if width >= 150 and width >= 3 * height then
				task:open_output("vertical")
				vim.api.nvim_win_set_width(0, math.floor(width / 3))
			else
				task:open_output("horizontal")
				vim.api.nvim_win_set_height(0, math.max(1, math.floor(height / 3)))
			end
			vim.api.nvim_set_current_win(editor)
		end
	end)
end

function M.terminal(actions, serial)
	M.with_project(function(root)
		-- Serial monitor and menuconfig require a real interactive terminal.
		require("snacks").terminal.toggle(command(root, actions, { serial = serial }), {
			cwd = root,
			auto_close = true,
		})
	end)
end

function M.select_port()
	M.with_project(function(root)
		local choices = { { label = "Automatic (idf.py chooses)" } }
		local scan = vim.uv.fs_scandir("/dev")
		if scan then
			while true do
				local name = vim.uv.fs_scandir_next(scan)
				if not name then break end
				if name:match("^ttyACM%d+$") or name:match("^ttyUSB%d+$") then
					table.insert(choices, { label = "/dev/" .. name, path = "/dev/" .. name })
				end
			end
		end
		vim.ui.select(choices, {
			prompt = "ESP-IDF serial port:",
			format_item = function(item)
				return item.label .. (item.path == ports[root] and " (current)" or "")
			end,
		}, function(choice)
			if choice then ports[root] = choice.path end
		end)
	end)
end

return M

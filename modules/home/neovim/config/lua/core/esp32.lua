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

local function with_project(callback)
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

function M.task(action)
	with_project(function(root)
		local refresh = action == "reconfigure"
			or (action == "build" and not vim.uv.fs_stat(root .. "/build/compile_commands.json"))
		local overseer = require("overseer")
		local task = overseer.new_task({
			name = "ESP-IDF: " .. action .. " (" .. vim.fs.basename(root) .. ")",
			cmd = command(root, { action }, { serial = action == "flash" }),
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
		task:start()
	end)
end

function M.terminal(actions, serial)
	with_project(function(root)
		-- Serial monitor and menuconfig require a real interactive terminal.
		require("snacks").terminal.toggle(command(root, actions, { serial = serial }), {
			cwd = root,
			auto_close = true,
		})
	end)
end

function M.select_port()
	with_project(function(root)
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

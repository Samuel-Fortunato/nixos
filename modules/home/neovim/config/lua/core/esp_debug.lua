local M = {}

local function warn(message)
	vim.notify("ESP-IDF debug: " .. message, vim.log.levels.WARN)
end

function M.configuration(root)
	for _, cmd in ipairs({ "cdtDebugTargetAdapter", "riscv32-esp-elf-gdb", "openocd" }) do
		if vim.fn.executable(cmd) ~= 1 then
			return nil, cmd .. " not found; reload the SEA development environment."
		end
	end

	local build = root .. "/build"
	local metadata = build .. "/project_description.json"
	if vim.fn.filereadable(metadata) ~= 1 then
		return nil, "Build and flash the application first."
	end
	local ok, project = pcall(vim.json.decode, table.concat(vim.fn.readfile(metadata), "\n"))
	if not ok or type(project) ~= "table" or project.target ~= "esp32c6" then
		return nil, "Expected ESP32-C6 build metadata."
	end
	if type(project.app_elf) ~= "string" then
		return nil, "Build metadata has no application ELF."
	end
	local elf = vim.fs.joinpath(build, project.app_elf)
	if vim.fn.filereadable(elf) ~= 1 then
		return nil, "Application ELF is missing; build and flash first."
	end

	-- CDT launches and owns OpenOCD. No imageFileName means no flashing.
	local reset = { "monitor reset halt", "maintenance flush register-cache", "thbreak app_main" }
	local config = {
		name = "ESP32-C6: " .. vim.fs.basename(root),
		type = "esp32-cdt",
		request = "launch",
		cwd = root,
		program = elf,
		gdb = vim.fn.exepath("riscv32-esp-elf-gdb"),
		preConnectCommands = { "set remotetimeout 10", "set remote hardware-watchpoint-limit 4" },
		initCommands = reset,
		customResetCommands = reset,
		run = "all",
		target = {
			host = "127.0.0.1",
			server = vim.fn.exepath("openocd"),
			serverParameters = { "-f", "board/esp32c6-builtin.cfg" },
			serverPortRegExp = "Listening on port ([0-9]+) for gdb connections",
			portDetectionTimeout = 10000,
			automaticallyKillServer = true,
		},
	}
	return config
end

function M.start()
	require("core.esp32").with_project(function(root)
		local config, err = M.configuration(root)
		if not config then
			warn(err)
			return
		end
		-- Never silently attach to an unrelated OpenOCD or replace its process.
		vim.system({ "ss", "-ltnH", "sport", "=", ":3333" }, { text = true }, function(result)
			vim.schedule(function()
				if result.code == 0 and result.stdout:match("%S") then
					warn("Port 3333 is already in use; close the existing OpenOCD session.")
					return
				end
				require("dap").run(config)
			end)
		end)
	end)
end

return M

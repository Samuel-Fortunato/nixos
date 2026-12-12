local M = {}

-- Recognise the application, not the CMakeLists.txt of a component.
function M.is_project(path)
	if vim.uv.fs_stat(path .. "/sdkconfig") or vim.uv.fs_stat(path .. "/sdkconfig.defaults") then
		return true
	end
	local cmake = path .. "/CMakeLists.txt"
	if vim.fn.filereadable(cmake) == 1 then
		for _, line in ipairs(vim.fn.readfile(cmake, "", 100)) do
			if not line:match("^%s*#") and line:find("tools/cmake/project.cmake", 1, true) then
				return true
			end
		end
	end
	return false
end

function M.project_root(path)
	while path and path ~= "" do
		if M.is_project(path) then
			return path
		end
		local parent = vim.fs.dirname(path)
		if parent == path then
			break
		end
		path = parent
	end
	return nil
end

function M.buffer_project(bufnr)
	local name = vim.api.nvim_buf_get_name(bufnr)
	if name ~= "" and vim.bo[bufnr].buftype == "" then
		return M.project_root(vim.fs.dirname(name))
	end
end

local function framework_buffer(bufnr)
	local idf = vim.env.IDF_PATH
	if not idf then
		return false
	end
	local name = vim.api.nvim_buf_get_name(bufnr)
	local prefix = vim.fs.normalize(idf) .. "/components/"
	return name:sub(1, #prefix) == prefix
end

local function framework_root()
	-- Jumping into ESP-IDF headers should keep the originating application.
	local previous = vim.fn.bufnr("#")
	if previous > 0 then
		for _, client in ipairs(vim.lsp.get_clients({ name = "clangd", bufnr = previous })) do
			if client.root_dir and M.project_root(client.root_dir) == client.root_dir then
				return client.root_dir
			end
		end
	end
	local roots = {}
	for _, client in ipairs(vim.lsp.get_clients({ name = "clangd" })) do
		if client.root_dir and M.project_root(client.root_dir) == client.root_dir then
			roots[client.root_dir] = true
		end
	end
	local candidates = vim.tbl_keys(roots)
	return #candidates == 1 and candidates[1] or nil
end

function M.setup()
	-- nvim-lspconfig also advertises unused compound Doxygen filetypes.
	-- Doxygen documentation is independent of the buffer filetype.
	vim.lsp.config("clangd", { filetypes = { "c", "cpp", "objc", "objcpp", "cuda" } })
	if vim.fn.executable("idf.py") ~= 1 then
		return
	end

	-- Only allow clangd to execute the cross-compilers supplied by the devShell.
	local drivers = {}
	for _, prefix in ipairs({
		"riscv32-esp-elf", "xtensa-esp-elf",
		"xtensa-esp32-elf", "xtensa-esp32s2-elf", "xtensa-esp32s3-elf",
	}) do
		for _, suffix in ipairs({ "-gcc", "-g++" }) do
			local path = vim.fn.exepath(prefix .. suffix)
			if path ~= "" then
				table.insert(drivers, path)
			end
		end
	end

	local default_markers = vim.lsp.config.clangd.root_markers
	vim.lsp.config("clangd", {
		root_dir = function(bufnr, on_dir)
			if framework_buffer(bufnr) then
				local root = framework_root()
				if root then
					on_dir(root)
				end
				return
			end
			on_dir(M.buffer_project(bufnr) or vim.fs.root(bufnr, default_markers))
		end,
		cmd = function(dispatchers, config)
			local root = config.root_dir
			local cmd = { "clangd" }
			-- Shared components use the project .clangd to locate their database,
			-- but need the same cross-compiler include paths as applications.
			if #drivers > 0 then
				table.insert(cmd, "--query-driver=" .. table.concat(drivers, ","))
			end
			if root and M.project_root(root) == root then
				local esp_config = vim.api.nvim_get_runtime_file("lua/lsp_config/clangd/esp-idf.yaml", false)[1]
				if esp_config then
					table.insert(cmd, "--custom-config-file=" .. esp_config)
				end
				vim.list_extend(cmd, {
					"--compile-commands-dir=" .. root .. "/build",
					"--background-index",
					"--clang-tidy",
					"--header-insertion=iwyu",
					"--completion-style=detailed",
					"--function-arg-placeholders=true",
					"--fallback-style=llvm",
				})
			end
			return vim.lsp.rpc.start(cmd, dispatchers, {
				cwd = config.cmd_cwd or root,
				env = config.cmd_env,
				detached = config.detached,
			})
		end,
	})

	local warned = {}
	vim.api.nvim_create_autocmd("LspAttach", {
		group = vim.api.nvim_create_augroup("EspClangdDatabase", { clear = true }),
		callback = function(event)
			local client = vim.lsp.get_client_by_id(event.data.client_id)
			local root = client and client.root_dir
			if client and client.name == "clangd" and root and M.project_root(root) == root
				and not warned[root] and not vim.uv.fs_stat(root .. "/build/compile_commands.json")
			then
				warned[root] = true
				vim.notify("ESP-IDF: missing build compilation database. Run <leader>Eg to reconfigure.", vim.log.levels.WARN)
			end
		end,
	})
end

-- Restart only the affected clangd clients after a successful reconfigure.
function M.restart(root)
	for _, client in ipairs(vim.lsp.get_clients({ name = "clangd" })) do
		local client_root = client.root_dir
		if client_root and (client_root == root or root:sub(1, #client_root + 1) == client_root .. "/") then
			local buffers = vim.tbl_keys(client.attached_buffers)
			local config = client.config
			client:stop()
			local attempts = 0
			local function restart()
				if not client:is_stopped() then
					attempts = attempts + 1
					if attempts < 50 then
						vim.defer_fn(restart, 100)
					else
						vim.notify("clangd did not stop; restart it manually.", vim.log.levels.WARN)
					end
					return
				end
				for _, bufnr in ipairs(buffers) do
					if vim.api.nvim_buf_is_valid(bufnr) and vim.api.nvim_buf_is_loaded(bufnr) then
						vim.lsp.start(config, { bufnr = bufnr })
					end
				end
			end
			vim.defer_fn(restart, 100)
		end
	end
end

return M

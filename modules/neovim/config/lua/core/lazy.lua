-- Use the packaged plugin manager when running the Nix-wrapped editor.
local nix = vim.g.nix_info_plugin_name and require(vim.g.nix_info_plugin_name)
local managed = nix and nix.plugins.lazy["lazy.nvim"] ~= nil
local lazypath = managed and (nix.opt_dir .. "/lazy.nvim") or vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not (vim.uv or vim.loop).fs_stat(lazypath) then
	local lazyrepo = "https://github.com/folke/lazy.nvim.git"
	local out = vim.fn.system({ "git", "clone", "--filter=blob:none", "--branch=stable", lazyrepo, lazypath })
	if vim.v.shell_error ~= 0 then
		vim.api.nvim_echo({
			{ "Failed to clone lazy.nvim:\n", "ErrorMsg" },
			{ out,                            "WarningMsg" },
			{ "\nPress any key to exit..." },
		}, true, {})
		vim.fn.getchar()
		os.exit(1)
	end
end
vim.opt.rtp:prepend(lazypath)

-- Use Nix-provided plugin paths instead of cloning or building them.
local specs = { { import = "plugins" } }
if nix then
	-- The wrapper collates grammar libraries and queries into one start plugin.
	-- lazy.nvim resets packpath and does not source normal start packages.
	for _, path in pairs(nix.plugins.start) do
		vim.opt.rtp:prepend(path)
	end
	-- lazy.nvim identifies a module's owning plugin by its directory basename.
	-- The wrapper's named package symlinks preserve that name, unlike store paths.
	for name in pairs(nix.plugins.lazy) do
		table.insert(specs, { name = name, dir = nix.opt_dir .. "/" .. name, build = false })
	end
end

-- Setup lazy.nvim
require("lazy").setup({
	spec = specs,
	defaults = { lazy = true },
	-- Keep the wrapper's immutable config directory on the runtimepath.
	performance = { rtp = { reset = not vim.g.nix_info_plugin_name } },
	checker = { enabled = not managed },
	install = { missing = not managed },
	local_spec = not managed,
	pkg = { enabled = not managed },
	-- Keep the old mutable installation and lockfile intact during migration.
	root = vim.fn.stdpath("data") .. (managed and "/lazy-nix" or "/lazy"),

	rocks = {
		enabled = false
	},

	ui = {
		border = "rounded",
		title = " LAZY.NVIM - NEOVIM PLUGIN MANAGER ",
	},
	lockfile = vim.fn.stdpath("state") .. (managed and "/lazy-nix-lock.json" or "/lazy-lock.json"),
})

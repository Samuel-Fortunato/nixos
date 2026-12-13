return {
	"RRethy/base16-nvim",
	lazy = false,
	priority = 1000,
	config = function()
		-- The palette is mutable data, independent of the packaged Lua configuration.
		local path = (vim.env.XDG_CONFIG_HOME or (vim.env.HOME .. "/.config")) .. "/nvim/base16.json"

		local function apply()
			local ok, palette = pcall(function()
				return vim.json.decode(table.concat(vim.fn.readfile(path), "\n"))
			end)
			if not ok or type(palette) ~= "table" then
				return false
			end
			for i = 0, 15 do
				local color = palette[string.format("base%02X", i)]
				if type(color) ~= "string" or not color:match("^#%x%x%x%x%x%x$") then
					return false
				end
			end

			require("base16-colorscheme").setup(palette)
			local highlights = {
				TelescopeNormal = { fg = palette.base05, bg = palette.base00 },
				TelescopeBorder = { fg = palette.base03, bg = palette.base00 },
				TelescopePromptNormal = { fg = palette.base05, bg = palette.base00 },
				TelescopePromptBorder = { fg = palette.base03, bg = palette.base00 },
				TelescopePromptPrefix = { fg = palette.base0B, bg = palette.base00 },
				TelescopePromptCounter = { fg = palette.base04, bg = palette.base00 },
				TelescopePromptTitle = { fg = palette.base00, bg = palette.base0B },
				TelescopePreviewTitle = { fg = palette.base00, bg = palette.base0A },
				TelescopeResultsTitle = { fg = palette.base00, bg = palette.base09 },
				TelescopeSelection = { fg = palette.base05, bg = palette.base02 },
				TelescopeSelectionCaret = { fg = palette.base0B, bg = palette.base02 },
				TelescopeMatching = { fg = palette.base0B, bold = true },
				MiniPickNormal = { fg = palette.base05, bg = palette.base00 },
				MiniPickBorder = { fg = palette.base03, bg = palette.base00 },
				MiniPickPrompt = { fg = palette.base05, bg = palette.base00 },
				MiniPickPromptPrefix = { fg = palette.base0B, bg = palette.base00 },
				MiniPickBorderText = { fg = palette.base00, bg = palette.base0B },
				MiniPickMatchCurrent = { fg = palette.base05, bg = palette.base02 },
				MiniPickPromptCaret = { fg = palette.base0B, bg = palette.base02 },
				MiniPickMatchRanges = { fg = palette.base0B, bold = true },
			}
			for group, opts in pairs(highlights) do
				vim.api.nvim_set_hl(0, group, opts)
			end
			return true
		end

		if not apply() then
			vim.cmd.colorscheme("habamax")
		end
		vim.api.nvim_create_autocmd("Signal", {
			group = vim.api.nvim_create_augroup("Base16Palette", { clear = true }),
			pattern = "SIGUSR1",
			callback = function()
				apply()
			end,
		})
	end,
}

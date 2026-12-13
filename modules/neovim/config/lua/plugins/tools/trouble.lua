local function lsp_position()
	return vim.o.columns >= 180 and "right" or "bottom"
end

return {
	"folke/trouble.nvim",
	opts = {
		modes = {
			lsp = { mode = "lsp_base" },
			lsp_base = {
				config = function(opts)
					opts.win.position = lsp_position()
				end,
				win = {
					type = "split",
					relative = "editor",
					size = {
						width = 0.4,
						height = 0.3,
					},
					wo = {
						wrap = true,
						linebreak = true,
						breakindent = true,
					},
				},
				groups = {
					{
						"filename",
						format = "{file_icon} {basename:Title} {dirname:Comment} {count}",
					},
				},
				format = "{text:ts}",
				focus = true,
			},
		},
	},
	init = function()
		vim.api.nvim_create_autocmd("VimResized", {
			group = vim.api.nvim_create_augroup("TroubleResize", { clear = true }),
			callback = function()
				local views = package.loaded["trouble.view"]
				if not views then
					return
				end

				local position = lsp_position()
				for _, entry in ipairs(views.get({ open = true })) do
					local view = entry.view
					local win = view.win.win
					local opts = view.win.opts
					if entry.is_open
						 and vim.api.nvim_win_get_tabpage(win) == vim.api.nvim_get_current_tabpage()
						 and entry.mode:match("^lsp")
						 and entry.mode ~= "lsp_document_symbols"
						 and opts.type == "split"
						 and opts.position ~= position
					then
						vim.api.nvim_win_set_config(win, {
							split = position == "right" and "right" or "below",
							win = -1,
						})
						if position == "right" then
							vim.api.nvim_win_set_width(win, math.floor(vim.o.columns * opts.size.width))
						else
							vim.api.nvim_win_set_height(win, math.floor(vim.o.lines * opts.size.height))
						end
						opts.position = position
						local metadata = vim.w[win].trouble
						metadata.position = position
						vim.w[win].trouble = metadata
					end
				end
			end,
		})
	end,
	cmd = "Trouble",
	keys = {
		{
			"<leader>xx",
			"<cmd>Trouble diagnostics toggle<cr>",
			desc = "Project Diagnostics",
		},
		{
			"<leader>xd",
			"<cmd>Trouble diagnostics toggle filter.buf=0<cr>",
			desc = "Buffer Diagnostics",
		},
		{
			"<leader>ls",
			"<cmd>Trouble symbols toggle focus=false<cr>",
			desc = "Symbols",
		},
		{
			"<leader>ll",
			"<cmd>Trouble lsp toggle focus=false<cr>",
			desc = "LSP Navigation and References",
		},
		{
			"<leader>xl",
			"<cmd>Trouble loclist toggle<cr>",
			desc = "Location List",
		},
		{
			"<leader>xq",
			"<cmd>Trouble qflist toggle<cr>",
			desc = "Quickfix List",
		},
	},
}

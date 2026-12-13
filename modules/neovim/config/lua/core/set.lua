-- Appearance and viewport
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.scrolloff = 5
vim.opt.showmode = false
vim.opt.signcolumn = "yes"
vim.opt.winborder = "rounded"

-- Visible whitespace
vim.opt.list = true
vim.opt.listchars = {
	tab = '» ',
	trail = '·',
	nbsp = '␣',
}

-- Persistent undo history
vim.opt.undofile = true

-- Window layout
vim.opt.splitbelow = true
vim.opt.splitright = true

-- Case-sensitive search only when uppercase is used
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- Indentation and wrapped lines
vim.opt.tabstop = 3
vim.opt.softtabstop = 0
vim.opt.shiftwidth = 0
vim.opt.expandtab = false
vim.opt.breakindent = true

-- Confirm before discarding unsaved changes
vim.opt.confirm = true

-- Folding and concealment
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevel = 99
vim.opt.foldcolumn = "1"
vim.g.vimtex_fold_enabled = 1
vim.opt.conceallevel = 2

-- Autocommands

-- Do not automatically continue comments with o/O.
vim.api.nvim_create_autocmd("FileType", {
	pattern = "*",
	callback = function()
		vim.opt_local.formatoptions:remove({ "o" })
	end,
})

-- Match nixfmt indentation without changing other filetypes.
vim.api.nvim_create_autocmd("FileType", {
	pattern = "nix",
	callback = function()
		vim.opt_local.expandtab = true
		vim.opt_local.tabstop = 3
		vim.opt_local.shiftwidth = 3
		vim.opt_local.softtabstop = 3
	end,
})

-- Highlight when yanking
vim.api.nvim_create_autocmd('TextYankPost', {
	desc = "Highlight text after yanking",
	group = vim.api.nvim_create_augroup("highlight-yank", { clear = true }),
	callback = function()
		vim.hl.on_yank()
	end,
})

-- Restore cursor position
vim.api.nvim_create_autocmd("BufReadPost", {
	callback = function(args)
		local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
		local line_count = vim.api.nvim_buf_line_count(args.buf)
		if mark[1] > 0 and mark[1] <= line_count then
			vim.api.nvim_win_set_cursor(0, mark)
		end
	end,
})

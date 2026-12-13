return {
	"nvim-treesitter/nvim-treesitter",
	lazy = false,
	build = ":TSUpdate",

	config = function()
		local treesitter = require("nvim-treesitter")
		local managed = vim.g.nix_info_plugin_name
			and require(vim.g.nix_info_plugin_name).plugins.lazy["nvim-treesitter"] ~= nil

		-- Parser used by Noice and Snacks Picker
		if not managed and #vim.api.nvim_get_runtime_file("parser/regex.*", false) == 0 then
			treesitter.install({ "regex" })
		end

		-- Languages we know nvim-treesitter supports.
		local available = {}
		for _, lang in ipairs(treesitter.get_available()) do
			available[lang] = true
		end

		vim.api.nvim_create_autocmd("FileType", {
			callback = function(args)
				local buf = args.buf
				local ft = vim.bo[buf].filetype
				local lang = vim.treesitter.language.get_lang(ft)

				-- No Tree-sitter parser exists for this filetype.
				if not lang or not available[lang] then
					return
				end

				local function start()
					if not vim.api.nvim_buf_is_valid(buf) then
						return
					end

					-- Let VimTeX handle LaTeX syntax highlighting.
					if lang == "latex" then
						return
					end

					local ok, err = pcall(vim.treesitter.start, buf, lang)

					if not ok then
						vim.notify(
							("Tree-sitter failed to start for %s:\n%s"):format(lang, err),
							vim.log.levels.ERROR
						)
					end
				end
				-- Parser isn't installed → install it, then start Tree-sitter.
				if #vim.api.nvim_get_runtime_file("parser/" .. lang .. ".*", false) == 0 then
				if managed then
						return -- Add new parsers to plugins.nix, not the mutable runtime directory.
					end
					treesitter.install({ lang }):await(function(err, success)
						if err or not success then
							vim.notify(
								("Tree-sitter parser installation failed for %s: %s")
								:format(lang, err or "Unknown error"),
								vim.log.levels.ERROR
							)
							return
						end

						start()
					end)
				else
					start()
				end
			end,
		})
	end,
}

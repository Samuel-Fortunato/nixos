local function is_search()
	local cmdtype = vim.fn.getcmdtype()
	return cmdtype == "/" or cmdtype == "?"
end

return {
	"saghen/blink.cmp",
	dependencies = {
		"saghen/blink.lib",
		"L3MON4D3/LuaSnip",
	},
	event = { "InsertEnter", "CmdlineEnter" },

	-- Keep lazy.nvim waiting cooperatively while Blink builds its native library.
	build = function()
		local async = require("lazy.async")
		local task = require("blink.cmp").build()
		local status = require("blink.lib.task").STATUS
		while task.status == status.RUNNING do
			async.sleep(50)
		end
		-- Already settled: wait() returns immediately or propagates the build error.
		task:wait()
	end,

	opts = {
		keymap = {
			preset = "enter",

			-- Completion navigation
			["<C-j>"] = { "select_next", "fallback" },
			["<C-k>"] = { "select_prev", "fallback" },

			-- LuaSnip choice nodes
			["<C-l>"] = {
				function()
					local ls = require("luasnip")
					if ls.choice_active() then
						ls.change_choice(1)
						return true
					end
					return false
				end,
				"fallback",
			},
		},

		-- Keep command-line navigation consistent with insert mode without
		-- automatically replacing commands; preview candidates when searching.
		cmdline = {
			keymap = {
				preset = "cmdline",
				["<C-j>"] = { "select_next", "fallback" },
				["<C-k>"] = { "select_prev", "fallback" },
				["<Left>"] = false,
				["<Right>"] = false,
				["<Tab>"] = {
					function(cmp)
						if is_search() then
							return cmp.select_next() or cmp.show_and_insert()
						end
						return cmp.select_and_accept() or cmp.show()
					end,
				},
				["<S-Tab>"] = {
					function(cmp)
						if is_search() then
							return cmp.select_prev() or cmp.show({ initial_selected_item_idx = -1 })
						end
						return cmp.show_and_insert_or_accept_single({ initial_selected_item_idx = -1 })
							or cmp.select_prev()
					end,
				},
				-- Accept an explicitly selected item and execute; otherwise execute as typed.
				["<CR>"] = { "accept_and_enter", "fallback" },
			},
			completion = {
				list = {
					selection = {
						preselect = false,
						auto_insert = is_search,
					},
				},
				menu = {
					auto_show = function()
						return vim.fn.getcmdtype() == ":"
					end,
				},
				ghost_text = { enabled = false },
			},
		},

		appearance = { nerd_font_variant = "normal", },
		snippets = { preset = "luasnip", },

		-- fuzzy = { implementation = "rust", },

		sources = {
			default = { "lsp", "path", "snippets", "buffer" },

			-- VimTeX exposes an omnifunc for TeX completion.
			per_filetype = { tex = { inherit_defaults = true, "omni" }, },
			providers = {
				snippets = {
					min_keyword_length = 2,
					opts = { show_autosnippets = false, },
				},
				buffer = {
					min_keyword_length = function()
						return is_search() and 1 or 3
					end,
				},
			},
		},

		completion = {
			trigger = { show_on_trigger_character = false, },

			-- Avoid competing with nvim-autopairs.
			accept = { auto_brackets = { enabled = false }, },

			list = {
				selection = {
					preselect = true, auto_insert = true,
				},
			},

			menu = {
				border = "rounded",
				draw = {
					columns = { {
						"label", "label_description", gap = 1 }, { "kind" }, },
				},
			},

			documentation = { auto_show = true, auto_show_delay_ms = 500, window = { border = "rounded" }, },
		},
	},
}

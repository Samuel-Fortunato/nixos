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

	-- v2's supported Rust fuzzy matcher build method.
	build = function()
		require("blink.cmp").build():pwait()
	end,

	opts = {
		keymap = {
			-- VS Code-style Tab completion, including LuaSnip placeholder jumps.
			preset = "super-tab",
			["<CR>"] = { "accept", "fallback" },
			["<C-y>"] = { "select_and_accept", "fallback" },
			["<Esc>"] = { "cancel", "fallback" },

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

		-- Commands accept and execute with Enter; search uses native-style cycling.
		cmdline = {
			keymap = {
				preset = "cmdline",
				["<C-j>"] = { "select_next", "fallback" },
				["<C-k>"] = { "select_prev", "fallback" },
				["<Left>"] = false,
				["<Right>"] = false,
				["<Up>"] = { "select_prev", "fallback" },
				["<Down>"] = { "select_next", "fallback" },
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
						return cmp.select_prev() or cmp.show({ initial_selected_item_idx = -1 })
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
		snippets = { preset = "luasnip", score_offset = 0 },

		-- fuzzy = { implementation = "rust", },

		sources = {
			default = { "lsp", "path", "snippets", "buffer" },

			-- VimTeX exposes an omnifunc for TeX completion.
			per_filetype = { tex = { inherit_defaults = true, "omni" }, },
			providers = {
				snippets = {
					-- Prefer matching snippet templates over bare keywords.
					score_offset = 5,
					-- Choice nodes must show their alternatives even with an empty prefix.
					min_keyword_length = function()
						return require("luasnip").choice_active() and 0 or 2
					end,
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
			-- Complete after member-access triggers, but do not interrupt snippet jumps.
			trigger = {
				show_on_trigger_character = true,
				show_in_snippet = false,
			},

			-- Avoid competing with nvim-autopairs.
			accept = { auto_brackets = { enabled = false }, },

			list = {
				selection = {
					preselect = true, auto_insert = false,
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

return {
	"danymat/neogen",
	dependencies = {
		"L3MON4D3/LuaSnip",
		"nvim-treesitter/nvim-treesitter",
	},
	keys = {
		{
			"<leader>lg",
			function()
				require("neogen").generate()
			end,
			desc = "Generate documentation",
		},
	},
	opts = {
		snippet_engine = "luasnip",
		languages = {
			c = {
				template = {
					annotation_convention = "doxygen",
				},
			},
			cpp = {
				template = {
					annotation_convention = "doxygen",
				},
			},
		},
	},
}

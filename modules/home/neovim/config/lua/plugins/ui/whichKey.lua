return {
	"folke/which-key.nvim",
	name = "which-key",
	event = "VeryLazy",
	dependencies = {
		{ "nvim-tree/nvim-web-devicons" },
	},
	opts = {
		preset = "modern",

		icons = {
			mappings = true,
			colors = true,
			rules = {
				{ pattern = "git", icon = "", color = "orange" },
				{ pattern = "file", icon = "󰈔", color = "blue" },
				{ pattern = "find", icon = "", color = "green" },
				{ pattern = "format", icon = "󰉼", color = "cyan" },
				{ pattern = "theme", icon = "󰏘", color = "purple" },
				{ pattern = "zen", icon = "󰖔", color = "cyan" },
				{ pattern = "diagnostics", icon = "󰒡", color = "yellow" },

				-- Generic fallback instead of plugin icons
				{ pattern = ".", icon = "", color = "grey" },
			},
		},

		spec = {
			{ "<leader>f", group = "Find", icon = " " },
			-- { "<leader>e", group = "File Explorer", icon = "󰙅 " },
			{ "<leader>n", group = "Notifications", icon = "󰵅 " },
			{ "<leader>b", group = "Buffers", icon = "󰈔 " },
			{ "<leader>o", group = "Tasks" },
			{ "<leader>d", group = "Debug" },
			{ "<leader>l", group = "LSP", icon = "󰒋 " },
			{ "<leader>s", group = "Sessions", icon = " " },
			{ "<leader>E", group = "ESP32", icon = "󰍛 ", cond = function() return vim.fn.executable("idf.py") == 1 end },
			{ "<leader>x", group = "Diagnostics", icon = "󰒡 " },
		},
	},
	keys = {
		{
			"<leader>?",
			function()
				require("which-key").show({ global = false })
			end,
			desc = "Current Buffer Keymaps",
		},
	},
}

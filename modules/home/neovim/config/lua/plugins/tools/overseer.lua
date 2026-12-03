local function esp(actions)
	return function() require("core.esp32").task(actions) end
end

local function terminal(actions, serial)
	return function() require("core.esp32").terminal(actions, serial) end
end

local keys = {
	{ "<leader>or", "<cmd>OverseerRun<cr>", desc = "Run task" },
	{ "<leader>ot", "<cmd>OverseerToggle<cr>", desc = "Toggle task manager" },
}

if vim.fn.executable("idf.py") == 1 then
	vim.list_extend(keys, {
		{ "<leader>Eb", esp("build"), desc = "ESP-IDF Build" },
		{ "<leader>Ef", esp("flash"), desc = "ESP-IDF Flash" },
		{ "<leader>EF", esp("app-flash"), desc = "ESP-IDF Flash Application" },
		{ "<leader>Em", terminal({ "monitor" }, true), desc = "ESP-IDF Monitor" },
		{ "<leader>Er", esp({ "flash", "monitor" }), desc = "ESP-IDF Flash & Monitor" },
		{ "<leader>ER", esp({ "app-flash", "monitor" }), desc = "ESP-IDF Flash Application & Monitor" },
		{ "<leader>Ec", terminal({ "menuconfig" }), desc = "ESP-IDF Menuconfig" },
		{ "<leader>EC", esp("clean"), desc = "ESP-IDF Clean" },
		{ "<leader>Eg", esp("reconfigure"), desc = "ESP-IDF Reconfigure" },
		{ "<leader>Ep", function() require("core.esp32").select_port() end, desc = "ESP-IDF Select serial port" },
		{ "<leader>Et", "<cmd>OverseerToggle<cr>", desc = "ESP-IDF Task manager" },
	})
end

return {
	"stevearc/overseer.nvim",
	cmd = { "OverseerRun", "OverseerToggle", "OverseerOpen", "OverseerClose", "OverseerTaskAction" },
	opts = {},
	config = function(_, opts)
		require("overseer").setup(opts)
		vim.api.nvim_create_autocmd("FileType", {
			group = vim.api.nvim_create_augroup("OverseerOutputKeys", { clear = true }),
			pattern = "OverseerOutput",
			callback = function(event)
				vim.keymap.set("n", "q", "<cmd>close<cr>", {
					buffer = event.buf,
					desc = "Close task output",
				})
				vim.keymap.set("t", "<Esc><Esc>", "<C-\\><C-n>", {
					buffer = event.buf,
					desc = "Exit terminal mode",
				})
			end,
		})
	end,
	keys = keys,
}

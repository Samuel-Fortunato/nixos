local function action(method)
	return function() require("dap")[method]() end
end

return {
	"mfussenegger/nvim-dap",
	dependencies = {
		"nvim-neotest/nvim-nio",
		"rcarriga/nvim-dap-ui",
		"theHamsta/nvim-dap-virtual-text",
	},
	keys = {
		{ "<leader>db", action("toggle_breakpoint"), desc = "Toggle breakpoint" },
		{ "<leader>dB", function()
			vim.ui.input({ prompt = "Breakpoint condition: " }, function(condition)
				if condition and condition ~= "" then require("dap").set_breakpoint(condition) end
			end)
		end, desc = "Conditional breakpoint" },
		{ "<leader>dc", function()
			local dap = require("dap")
			if dap.session() or vim.fn.executable("idf.py") ~= 1 then
				dap.continue()
			else
				require("core.esp_debug").start()
			end
		end, desc = "Start / continue debugging" },
		{ "<leader>dp", action("pause"), desc = "Pause execution" },
		{ "<leader>dn", action("step_over"), desc = "Step over" },
		{ "<leader>di", action("step_into"), desc = "Step into" },
		{ "<leader>do", action("step_out"), desc = "Step out" },
		{ "<leader>dr", action("restart"), desc = "Restart debugging" },
		{ "<leader>dt", action("terminate"), desc = "Terminate debugging" },
		{ "<leader>du", function() require("dapui").toggle() end, desc = "Toggle debug UI" },
		{ "<leader>de", function() require("dapui").eval() end, mode = { "n", "v" }, desc = "Evaluate expression" },
	},
	config = function()
		local dap = require("dap")
		local ui = require("dapui")
		ui.setup()
		require("nvim-dap-virtual-text").setup()
		dap.adapters["esp32-cdt"] = {
			type = "executable",
			command = "cdtDebugTargetAdapter",
			-- ESP32 launch probes flash and resets the target before acknowledging DAP.
			options = { detached = false, initialize_timeout_sec = 20 },
		}

		vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
		vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn" })
		vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticOk", linehl = "Visual" })
		vim.fn.sign_define("DapBreakpointRejected", { text = "×", texthl = "DiagnosticError" })

		dap.listeners.after.event_initialized.debug_ui = function() ui.open() end
		dap.listeners.before.event_terminated.debug_ui = function() ui.close() end
		dap.listeners.before.event_exited.debug_ui = function() ui.close() end
		dap.listeners.after.disconnect.debug_ui = function() ui.close() end
	end,
}

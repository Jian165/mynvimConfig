return {
	"mfussenegger/nvim-dap",
	dependencies = {
		"rcarriga/nvim-dap-ui",
		"nvim-neotest/nvim-nio",
	},
	config = function()
		local dap = require("dap")
		local dapui = require("dapui")
		local mason = vim.fn.stdpath("data") .. "/mason"

		dapui.setup()

		vim.fn.sign_define("DapBreakpoint", { text = "●", texthl = "DiagnosticError" })
		vim.fn.sign_define("DapBreakpointCondition", { text = "◆", texthl = "DiagnosticWarn" })
		vim.fn.sign_define("DapLogPoint", { text = "◆", texthl = "DiagnosticInfo" })
		vim.fn.sign_define("DapStopped", { text = "▶", texthl = "DiagnosticHint" })

		-- C# / .NET via netcoredbg
		local function find_dotnet_dll()
			local cwd = vim.fn.getcwd()
			local dlls = vim.fn.globpath(cwd, "bin/Debug/*/*.dll", false, true)
			if #dlls == 1 then
				return dlls[1]
			end
			return vim.fn.input("Path to .dll: ", dlls[1] or (cwd .. "/bin/Debug/"), "file")
		end

		dap.adapters.netcoredbg = {
			type = "executable",
			command = mason .. "/bin/netcoredbg",
			args = { "--interpreter=vscode" },
		}

		dap.configurations.cs = {
			{
				type = "netcoredbg",
				name = "Launch - .NET (netcoredbg)",
				request = "launch",
				program = find_dotnet_dll,
				cwd = "${workspaceFolder}",
				stopAtEntry = false,
			},
			{
				type = "netcoredbg",
				name = "Attach - .NET (netcoredbg)",
				request = "attach",
				processId = require("dap.utils").pick_process,
			},
		}

		-- JavaScript / TypeScript via vscode-js-debug
		dap.adapters["pwa-node"] = {
			type = "server",
			host = "127.0.0.1",
			port = "${port}",
			executable = {
				command = "node",
				args = { mason .. "/packages/js-debug-adapter/js-debug/src/dapDebugServer.js", "${port}" },
			},
		}

		for _, ft in ipairs({ "javascript", "javascriptreact", "typescript", "typescriptreact" }) do
			dap.configurations[ft] = {
				{
					type = "pwa-node",
					request = "launch",
					name = "Launch current file",
					program = "${file}",
					cwd = "${workspaceFolder}",
					runtimeExecutable = "node",
					sourceMaps = true,
					console = "internalConsole",
				},
				{
					type = "pwa-node",
					request = "attach",
					name = "Attach to process",
					processId = require("dap.utils").pick_process,
					cwd = "${workspaceFolder}",
				},
			}
		end

		-- Python via debugpy (installed in a dedicated venv because this
		-- system's python has no pip). The venv inherits system packages.
		local py_venv = vim.fn.stdpath("data") .. "/dap-python"
		local py_python = py_venv .. "/bin/python"
		if vim.fn.executable(py_python) == 1 then
			local function python_has_debugpy(python)
				if vim.fn.executable(python) == 0 then
					return false
				end
				vim.fn.system({ python, "-c", "import debugpy" })
				return vim.v.shell_error == 0
			end

			local function resolve_python()
				local candidates = {}
				if vim.env.VIRTUAL_ENV and vim.env.VIRTUAL_ENV ~= "" then
					table.insert(candidates, vim.env.VIRTUAL_ENV .. "/bin/python")
				end
				local project = vim.fs.root(0, ".venv")
				if project then
					table.insert(candidates, project .. "/.venv/bin/python")
				end
				table.insert(candidates, py_python)
				for _, python in ipairs(candidates) do
					if python_has_debugpy(python) then
						return python
					end
				end
				return py_python
			end

			dap.adapters.python = {
				type = "executable",
				command = py_python,
				args = { "-m", "debugpy.adapter" },
			}

			dap.configurations.python = {
				{
					type = "python",
					request = "launch",
					name = "Launch current file",
					program = "${file}",
					cwd = "${workspaceFolder}",
					python = resolve_python,
					console = "internalConsole",
					justMyCode = false,
				},
				{
					type = "python",
					request = "attach",
					name = "Attach (debugpy on port 5678)",
					connect = { host = "127.0.0.1", port = 5678 },
					justMyCode = false,
				},
			}
		end

		local map = vim.keymap.set
		map("n", "<F5>", dap.continue, { desc = "Debug: Continue / Start" })
		map("n", "<F9>", dap.toggle_breakpoint, { desc = "Debug: Toggle breakpoint" })
		map("n", "<F10>", dap.step_over, { desc = "Debug: Step over" })
		map("n", "<F11>", dap.step_into, { desc = "Debug: Step into" })
		map("n", "<F12>", dap.step_out, { desc = "Debug: Step out" })

		map("n", "<leader>bb", dap.toggle_breakpoint, { desc = "Debug: Toggle breakpoint" })
		map("n", "<leader>bc", function()
			dap.set_breakpoint(vim.fn.input("Breakpoint condition: "))
		end, { desc = "Debug: Conditional breakpoint" })
		map("n", "<leader>bl", function()
			dap.set_breakpoint(nil, nil, vim.fn.input("Log point message: "))
		end, { desc = "Debug: Log point" })
		map("n", "<leader>bu", dapui.toggle, { desc = "Debug: Toggle UI" })
		map("n", "<leader>br", dap.repl.open, { desc = "Debug: Open REPL" })
		map("n", "<leader>bx", dap.terminate, { desc = "Debug: Terminate" })

		dap.listeners.before.attach.dapui_config = function()
			dapui.open()
		end
		dap.listeners.before.launch.dapui_config = function()
			dapui.open()
		end
		dap.listeners.before.event_terminated.dapui_config = function()
			dapui.close()
		end
		dap.listeners.before.event_exited.dapui_config = function()
			dapui.close()
		end
	end,
}

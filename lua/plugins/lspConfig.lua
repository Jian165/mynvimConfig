return {
	{
		-- Mason setup
		"mason-org/mason.nvim",
		config = function()
			require("mason").setup()
		end,
	},
	{
		-- Mason LSP Config
		"williamboman/mason-lspconfig.nvim",
		dependencies = {
			{ "mason-org/mason.nvim", opts = {} },
			"neovim/nvim-lspconfig",
		},
		config = function()
			require("mason-lspconfig").setup({
				-- We enable servers explicitly in the nvim-lspconfig block below.
				automatic_enable = false,
				ensure_installed = {
					"pyright", -- Python
					"html", -- HTML
					"cssls", -- CSS
					"ts_ls", -- JavaScript and TypeScript
					"lua_ls", -- Lua
					"bashls", -- Bash
					"roslyn_ls", -- C#
					-- NOTE: jdtls is installed manually (see below); Mason's registry URL is broken.
				},
			})
		end,
	},
	{
		"neovim/nvim-lspconfig",
		config = function()
			local capabilities = vim.lsp.protocol.make_client_capabilities()
			local has_cmp, cmp_lsp = pcall(require, "cmp_nvim_lsp")
			if has_cmp then
				capabilities = cmp_lsp.default_capabilities(capabilities)
			end
			vim.lsp.config("*", { capabilities = capabilities })

			-- Lua: recognise Neovim globals and the runtime so completion works.
			vim.lsp.config("lua_ls", {
				settings = {
					Lua = {
						runtime = { version = "LuaJIT" },
						diagnostics = { globals = { "vim" } },
						workspace = {
							checkThirdParty = false,
							library = vim.api.nvim_get_runtime_file("", true),
						},
						telemetry = { enable = false },
					},
				},
			})

			-- C#: roslyn only auto-starts when it finds a .sln/.csproj.
			-- Fall back to the git root (or the file's directory) so scripts and
			-- solution-less projects still get a working language server.
			vim.lsp.config("roslyn_ls", {
				root_dir = function(bufnr, on_dir)
					local bufname = vim.api.nvim_buf_get_name(bufnr)
					local root = vim.fs.root(bufnr, function(name)
						return name:match("%.slnx?$") or name:match("%.csproj$")
					end)
					root = root or vim.fs.root(bufnr, ".git")
					on_dir(root or vim.fs.dirname(bufname))
				end,
			})

			vim.lsp.enable({
				"pyright",
				"html",
				"cssls",
				"ts_ls",
				"lua_ls",
				"bashls",
				"roslyn_ls",
			})

			-- LSP keymaps on attach
			vim.api.nvim_create_autocmd("LspAttach", {
				desc = "LSP actions",
				callback = function(event)
					local opts = { buffer = event.buf }

					vim.keymap.set("n", "K", vim.lsp.buf.hover, opts)
					vim.keymap.set("n", "gd", vim.lsp.buf.definition, opts)
					vim.keymap.set("n", "gD", vim.lsp.buf.declaration, opts)
					vim.keymap.set("n", "gi", vim.lsp.buf.implementation, opts)
					vim.keymap.set("n", "go", vim.lsp.buf.type_definition, opts)
					vim.keymap.set("n", "gr", vim.lsp.buf.references, opts)
					vim.keymap.set("n", "gs", vim.lsp.buf.signature_help, opts)
					vim.keymap.set("n", "<F2>", vim.lsp.buf.rename, opts)
					vim.keymap.set({ "n", "x" }, "<F3>", function()
						vim.lsp.buf.format({ async = true })
					end, opts)
					vim.keymap.set("n", "<F4>", vim.lsp.buf.code_action, opts)
				end,
			})
		end,
	},
}

return {
	"mfussenegger/nvim-jdtls",
	ft = "java",
	dependencies = {
		"mfussenegger/nvim-dap",
	},
	config = function()
		local mason = vim.fn.stdpath("data") .. "/mason"

		-- jdtls is installed outside Mason (Mason's registry URL is broken here).
		local jdtls_bin = vim.fn.expand("~/.local/share/jdtls/bin/jdtls")
		if vim.fn.executable(jdtls_bin) == 0 then
			jdtls_bin = "jdtls"
		end

		local root_markers = {
			".git",
			"mvnw",
			"gradlew",
			"pom.xml",
			"build.gradle",
			"build.gradle.kts",
			"settings.gradle",
			"settings.gradle.kts",
			".project",
			".classpath",
		}

		local bundles = {}
		vim.list_extend(
			bundles,
			vim.fn.glob(
				mason .. "/packages/java-debug-adapter/extension/server/com.microsoft.java.debug.plugin-*.jar",
				false,
				true
			)
		)
		vim.list_extend(
			bundles,
			vim.fn.glob(mason .. "/packages/java-test/extension/server/*.jar", false, true)
		)

		local capabilities = vim.lsp.protocol.make_client_capabilities()
		local has_cmp, cmp_lsp = pcall(require, "cmp_nvim_lsp")
		if has_cmp then
			capabilities = cmp_lsp.default_capabilities(capabilities)
		end

		local dap_configured = false

		local function build_config(bufnr)
			local bufname = vim.api.nvim_buf_get_name(bufnr)
			local root_dir = require("jdtls.setup").find_root(root_markers, bufname)
			if not root_dir then
				root_dir = vim.fn.fnamemodify(bufname, ":p:h")
			end

			return {
				cmd = {
					jdtls_bin,
					"-data",
					vim.fn.stdpath("cache") .. "/jdtls/" .. vim.fn.fnamemodify(root_dir, ":t"),
				},
				root_dir = root_dir,
				capabilities = capabilities,
				init_options = { bundles = bundles },
				settings = {
					java = {
						signatureHelp = { enabled = true },
						contentProvider = { preferred = "fernflower" },
						completion = {
							favoriteStaticMembers = {
								"org.junit.jupiter.api.Assertions.*",
								"org.junit.Assert.*",
								"org.mockito.Mockito.*",
							},
						},
						sources = {
							organizeImports = {
								starThreshold = 9999,
								staticStarThreshold = 9999,
							},
						},
					},
				},
				on_attach = function()
					if not dap_configured and #bundles > 0 then
						-- Registers dap.adapters.java and discovers runnable main
						-- classes automatically when you press F5.
						require("jdtls.dap").setup_dap({ hotcodereplace = "auto" })
						dap_configured = true
					end
				end,
			}
		end

		local function attach(bufnr)
			bufnr = bufnr or vim.api.nvim_get_current_buf()
			if vim.bo[bufnr].filetype ~= "java" then
				return
			end
			local config = build_config(bufnr)
			vim.api.nvim_buf_call(bufnr, function()
				require("jdtls").start_or_attach(config)
			end)
		end

		vim.api.nvim_create_autocmd("FileType", {
			pattern = "java",
			callback = function(args)
				attach(args.buf)
			end,
		})

		-- Attach the buffer that caused this plugin to load.
		attach()
	end,
}

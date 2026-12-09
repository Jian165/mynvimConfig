return {
	{
		"WhoIsSethDaniel/mason-tool-installer.nvim",
		dependencies = {
			"mason-org/mason.nvim",
		},
		opts = {
			ensure_installed = {
				"stylua",
				"prettier",
				"ruff",
				"csharpier",
				"google-java-format",
				"netcoredbg",
				"js-debug-adapter",
			},
		},
	},
	{
		"stevearc/conform.nvim",
		opts = {
			formatters_by_ft = {
				lua = { "stylua" },

				python = { "ruff_organize_imports", "ruff_format" },

				javascript = { "prettier" },
				javascriptreact = { "prettier" },
				typescript = { "prettier" },
				typescriptreact = { "prettier" },
				html = { "prettier" },
				css = { "prettier" },
				scss = { "prettier" },
				json = { "prettier" },
				jsonc = { "prettier" },
				yaml = { "prettier" },
				markdown = { "prettier" },

				java = { "google_java_format" },
				cs = { "csharpier" },
			},
		},
		config = function(_, opts)
			require("conform").setup(opts)

			local function format()
				require("conform").format({ async = true, lsp_format = "fallback" })
			end

			vim.keymap.set("n", "<leader>gf", format, { desc = "Format buffer" })
		end,
	},
}

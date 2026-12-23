local function enable_transparency()
	vim.api.nvim_set_hl(0, "Normal", { bg = "none" })
	vim.api.nvim_set_hl(0, "NormalFloat", { bg = "none" })
	vim.api.nvim_set_hl(0, "NormalNC", { bg = "none" })
end

return {
	{
		"rose-pine/neovim",
		name = "rose-pine",
		config = function()
			require("rose-pine").setup({
				variant = "main",
				dim_inactive_windows = false,
				styles = {
					bold = true,
					italic = false,
					transparency = true,
				},
				highlight_groups = {
					Comment = { italic = true },
					["@property"] = { fg = "foam" },
					["@variable.member"] = { fg = "foam" },
					["@function.method.call"] = { fg = "rose" },
					["@keyword"] = { fg = "pine" },
					["@keyword.return"] = { fg = "love" },
					["@type"] = { fg = "gold" },
					["@type.builtin"] = { fg = "gold", bold = true },
					["@string"] = { fg = "gold" },
					["@number"] = { fg = "iris" },
					["@boolean"] = { fg = "iris" },
					["@constant.builtin"] = { fg = "iris" },
				},
			})
			vim.cmd.colorscheme("rose-pine")
			enable_transparency()

			-- subtle but visible indent guide lines
			vim.api.nvim_set_hl(0, "NonText", { fg = "#3f3a55" })
			vim.api.nvim_set_hl(0, "Whitespace", { fg = "#3f3a55" })
			vim.api.nvim_set_hl(0, "IblIndent", { fg = "#3f3a55" })
		end,
	},
	{
		"nvim-lualine/lualine.nvim",
		dependencies = {
			"nvim-tree/nvim-web-devicons",
		},
		opts = {
			options = {
				theme = "rose-pine",
				section_separators = "",
				component_separators = "|",
			},
		},
	},
}

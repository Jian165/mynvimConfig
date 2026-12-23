return {
  "nvim-treesitter/nvim-treesitter",
  branch = "main",
  lazy = false,
  build = ":TSUpdate",
  config = function()
    local parsers = {
      "lua",
      "vim",
      "vimdoc",
      "bash",
      "python",
      "c",
      "cpp",
      "java",
      "c_sharp",
      "html",
      "css",
      "javascript",
      "typescript",
      "tsx",
      "json",
      "yaml",
      "toml",
      "sql",
      "dockerfile",
      "markdown",
      "markdown_inline",
      "gitignore",
      "regex",
    }

    require("nvim-treesitter").install(parsers)

    vim.api.nvim_create_autocmd("FileType", {
      callback = function(ev)
        local started = pcall(vim.treesitter.start, ev.buf)
        if not started then
          return
        end

        local ft = vim.bo[ev.buf].filetype
        local has_indent = vim.treesitter.query.get(ft, "indents") ~= nil
        if has_indent then
          vim.bo[ev.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        else
          vim.bo[ev.buf].indentexpr = ""
        end
      end,
    })
  end,
}

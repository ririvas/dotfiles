return {
  -- Treesitter for better syntax highlighting and code understanding
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "c",
        "lua",
        "vim",
        "vimdoc",
        "query",
        "javascript",
        "typescript",
        "html",
        "css",
        "json",
        "python",
        "c_sharp",
        "markdown",
        "markdown_inline",
        "yaml",
      },
      highlight = {
        enable = true,
      },
    },
  },

}

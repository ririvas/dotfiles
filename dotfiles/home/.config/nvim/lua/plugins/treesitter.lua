return {
  -- Treesitter for better syntax highlighting and code understanding
  {
    "nvim-treesitter/nvim-treesitter",
    build = ":TSUpdate",
    lazy = false,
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
      sync_install = false,
      auto_install = true,
      highlight = {
        enable = true,
      },
    },
  },

}

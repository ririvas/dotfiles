return {
	{
		"mason-org/mason-lspconfig.nvim",
		opts = {
			-- typescript-tools uses the TypeScript installation from this package.
			ensure_installed = { "ts_ls" },
		},
	},
	{
		"neovim/nvim-lspconfig",
		dependencies = { "saghen/blink.cmp" },
		opts = function(_, opts)
			opts.servers.pyright = opts.servers.pyright or {}
			opts.servers.html = opts.servers.html or {}
			-- These servers are managed by typescript-tools and roslyn.nvim instead.
			opts.servers.ts_ls = { enabled = false }
			opts.servers.roslyn = { enabled = false }

			local common = opts.servers["*"]
			common.capabilities = require("blink.cmp").get_lsp_capabilities(common.capabilities, true)
			vim.list_extend(common.keys, {
				{ "<leader>cr", vim.lsp.buf.references, desc = "References", has = "references" },
				{ "<leader>cR", vim.lsp.buf.rename, desc = "Rename", has = "rename" },
			})
		end,
	},
	-- TypeScript support
	{
		"pmizio/typescript-tools.nvim",
		ft = { "typescript", "typescriptreact", "javascript", "javascriptreact" },
		dependencies = {
			"nvim-lua/plenary.nvim",
		},
		opts = {
			settings = {
				tsserver_format_options = {
					baseIndentSize = 4,
					indentSize = 4,
					tabSize = 4,
					convertTabsToSpaces = true,
				},
			},
		},
	},

	{
		"stevearc/conform.nvim",
		optional = true,
		dependencies = {
			"MunifTanjim/prettier.nvim",
		},
		opts = {
			formatters_by_ft = {
				lua = { "stylua" },
				cs = { "csharpier" },
				razor = { "csharpier" },
			},
			-- formatters = {
			--   stylua = {
			--     prepend_args = { "--indent-type", "Spaces", "--indent-width", "2" },
			--   },
			-- },
		},
	},
}

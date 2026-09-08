return {
	{
		"seblj/roslyn.nvim",
		ft = { "cs", "razor" },
		opts = {
			filewatching = "roslyn",
			keymap_prefix = "<leader>r",
		},
		config = function(_, opts)
			require("roslyn").setup(opts)
			vim.lsp.config("roslyn", {
				settings = {
					["csharp|inlay_hints"] = {
						csharp_enable_inlay_hints_for_implicit_object_creation = true,
						csharp_enable_inlay_hints_for_implicit_variable_types = true,

						csharp_enable_inlay_hints_for_lambda_parameter_types = true,
						csharp_enable_inlay_hints_for_types = true,
						dotnet_enable_inlay_hints_for_indexer_parameters = true,
						dotnet_enable_inlay_hints_for_literal_parameters = true,
						dotnet_enable_inlay_hints_for_object_creation_parameters = true,
						dotnet_enable_inlay_hints_for_other_parameters = true,
						dotnet_enable_inlay_hints_for_parameters = true,
						dotnet_suppress_inlay_hints_for_parameters_that_differ_only_by_suffix = true,
						dotnet_suppress_inlay_hints_for_parameters_that_match_argument_name = true,
						dotnet_suppress_inlay_hints_for_parameters_that_match_method_intent = true,
					},
					["csharp|code_lens"] = {
						dotnet_enable_references_code_lens = true,
					},
				},
			})
			vim.lsp.enable("roslyn")

			-- Razor co-hosting: the bridge creates hidden "__virtual.html" buffers
			-- that need the HTML LSP to attach for completion/hover in HTML sections.
			vim.api.nvim_create_autocmd("BufAdd", {
				pattern = "*__virtual.html",
				callback = function(args)
					vim.bo[args.buf].filetype = "html"
				end,
			})

			vim.lsp.config("html", {
				cmd = { "vscode-html-language-server", "--stdio" },
				filetypes = { "html" },
			})
			vim.lsp.enable("html")
		end,
		-- init = function()
		-- 	-- We add the Razor file types before the plugin loads.
		-- 	vim.filetype.add({
		-- 		extension = {
		-- 			razor = "razor",
		-- 			cshtml = "razor",
		-- 		},
		-- 	})
		-- end,
	},
	{
		"jlcrochet/vim-razor",
	},
}

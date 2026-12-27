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

			-- Roslyn creates unlisted virtual buffers via vim.uri_to_bufnr().
			vim.api.nvim_create_autocmd("BufNew", {
				pattern = "*__virtual.html",
				callback = function(args)
					-- Let Roslyn register its LspAttach handler and populate the buffer first.
					vim.schedule(function()
						if vim.api.nvim_buf_is_valid(args.buf) then
							if not vim.api.nvim_buf_is_loaded(args.buf) then
								vim.fn.bufload(args.buf)
							end
							vim.bo[args.buf].filetype = "html"
						end
					end)
				end,
			})
		end,
	},
	{
		"jlcrochet/vim-razor",
	},
}

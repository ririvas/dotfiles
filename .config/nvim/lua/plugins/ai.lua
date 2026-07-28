return {
	-- GitHub Copilot
	{
		"github/copilot.vim",
		event = "InsertEnter",
		init = function()
			-- Default to disabled, toggle with command
			vim.g.copilot_enabled = 0
		end,
	},
	-- Copilot Chat
	{
		"CopilotC-Nvim/CopilotChat.nvim",
		cmd = {
			"CopilotChat",
			"CopilotChatToggle",
			"CopilotChatOpen",
		},
		dependencies = {
			"github/copilot.vim",
			"nvim-lua/plenary.nvim",
			"folke/which-key.nvim",
			"nvim-telescope/telescope.nvim",
		},
		opts = {
			model = "claude-opus-4.8",
			trusted_tools = true,
			auto_insert_mode = true,
			keymap_prefix = { "<leader>a", desc = "CopilotChat" },
		},
		keys = {
			{
				"<leader>ao",
				function()
					require("CopilotChat").open()
				end,
				desc = "Open copilot chat",
			},
			{
				"<leader>ac",
				function()
					require("CopilotChat").close()
				end,
				desc = "Close copilot chat",
			},
			{
				"<leader>ar",
				function()
					require("CopilotChat").reset()
				end,
				desc = "Reset copilot chat",
			},
		},
	},

	-- Code Companion
	{
		"olimorris/codecompanion.nvim",
		cmd = { "CodeCompanion" },
		keys = {
			{
				"<leader>aa",
				function()
					vim.cmd("CodeCompanionChat adapter=opencode")
				end,
				desc = "Open CodeCompanion (opencode)",
			},
			{
				"<leader>ae",
				function()
					vim.cmd("CodeCompanionChat close")
				end,
				desc = "Close CodeCompanion",
			},
		},
		config = function()
			require("codecompanion").setup({
				strategies = {
					chat = {
						auto_insert_mode = true,
					},
				},
				interactions = {
					chat = {
						adapter = {
							name = "opencode",
							model = "opencode/gpt-5.5",
						},
					},
				},
			})
		end,
	},

	{
		"nickjvandyke/opencode.nvim",
		version = "*", -- Latest stable release
		dependencies = { "folke/which-key.nvim" },
		init = function()
			---@type opencode.Opts
			vim.g.opencode_opts = {
				-- Your configuration, if any; goto definition on the type for details
			}
			require("which-key").add({
				{ "<leader>o", group = "OpenCode", mode = { "n", "x" } },
			})
		end,
		keys = {
			{
				"<leader>oa",
				function()
					require("opencode").ask("@this: ")
				end,
				mode = { "n", "x" },
				desc = "Ask OpenCode…",
			},
			{
				"<leader>os",
				function()
					require("opencode").select()
				end,
				mode = { "n", "x" },
				desc = "Select OpenCode…",
			},
			{
				"<leader>oo",
				function()
					return require("opencode").operator("@this ")
				end,
				mode = { "n", "x" },
				desc = "Append range to OpenCode",
				expr = true,
			},
			{
				"<leader>ol",
				function()
					return require("opencode").operator("@this ") .. "_"
				end,
				mode = "n",
				desc = "Append line to OpenCode",
				expr = true,
			},
			{
				"<leader>ou",
				function()
					require("opencode").command("session.half.page.up")
				end,
				mode = "n",
				desc = "Scroll OpenCode up",
			},
			{
				"<leader>od",
				function()
					require("opencode").command("session.half.page.down")
				end,
				mode = "n",
				desc = "Scroll OpenCode down",
			},
		},
	},
}

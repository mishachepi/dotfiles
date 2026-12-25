return {
	"MeanderingProgrammer/render-markdown.nvim",
	ft = "markdown",
	dependencies = { "nvim-treesitter/nvim-treesitter", "nvim-tree/nvim-web-devicons" },
	opts = {
		heading = {
			sign = false,
			icons = { "󰲡 ", "󰲣 ", "󰲥 ", "󰲧 ", "󰲩 ", "󰲫 " },
			width = "block",
			left_pad = 1,
			right_pad = 2,
			border = true,
		},
		code = {
			sign = false,
			width = "block",
			left_pad = 2,
			right_pad = 4,
			border = "thin",
		},
		bullet = { icons = { "●", "○", "◆", "◇" } },
		checkbox = {
			unchecked = { icon = "󰄱 " },
			checked = { icon = "󰱒 ", scope_highlight = "@markup.strikethrough" },
			custom = { todo = { raw = "[-]", rendered = "󰥔 ", highlight = "RenderMarkdownTodo" } },
		},
		quote = { icon = "▋" },
	},
	keys = {
		{ "<leader>um", "<cmd>RenderMarkdown toggle<cr>", ft = "markdown", desc = "Toggle markdown render" },
	},
}

local blink = require("blink.cmp")

blink.setup({
	-- Enter accepts
	keymap = { preset = "enter" },
	appearance = {
		kind_icons = Khanhcao.icons.kinds,
	},
	completion = {
		accept = {
			auto_brackets = { enabled = true },
		},
		documentation = {
			auto_show = true,
			auto_show_delay_ms = 200,
		},
		-- Colorize menu items with Treesitter
		menu = {
			draw = { treesitter = { "lsp" } },
		},
		-- Off: Copilot shows inline suggestions, and two ghost texts would clash
		ghost_text = { enabled = false },
	},
	cmdline = {
		completion = {
			-- Open the menu by itself for : commands only, with nothing preselected
			menu = {
				auto_show = function()
					return vim.fn.getcmdtype() == ":"
				end,
			},
			list = { selection = { preselect = false } },
		},
	},
})

-- Every language server also gets blink.cmp's completion capabilities
vim.lsp.config("*", {
	capabilities = blink.get_lsp_capabilities(),
})

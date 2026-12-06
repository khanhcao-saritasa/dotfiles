-- snacks.nvim: notifier, indent guides, statuscolumn, and word highlighting.
-- Lazygit's own config lives outside the Neovim config; load it with the synced theme
if not vim.env.LG_CONFIG_FILE then
	local lazygit_config = vim.fn.expand("~/.config/lazygit/config.yml")
	if vim.uv.fs_stat(lazygit_config) then
		vim.env.LG_CONFIG_FILE = lazygit_config
	end
end

require("snacks").setup({
	notifier = { enabled = true },
	indent = { enabled = true },
	statuscolumn = { enabled = true },
	-- Highlight the word under the cursor everywhere (needs a language server)
	words = { enabled = true },
	picker = {
		enabled = true,
		sources = {
			-- Dotfiles like .github/ and .env.example are part of real projects
			files = { hidden = true },
			grep = { hidden = true },
			-- Jump to a window that already shows the buffer
			buffers = { jump = { reuse_win = true } },
		},
	},
	-- Lazygit in a float, theme synced, active border in the WarningMsg color
	lazygit = {
		theme = {
			activeBorderColor = { fg = "WarningMsg", bold = true },
		},
	},
	-- Scrolling should feel instant
	scroll = { enabled = false },
})

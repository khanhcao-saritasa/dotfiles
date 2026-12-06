-- Highlight TODO, FIXME, and the like
require("todo-comments").setup()

-- Paint colors as backgrounds: hex, rgb, hsl, ANSI, and CSS variables. Tailwind is off.
require("nvim-highlight-colors").setup({
	render = "background",
	enable_hex = true,
	enable_rgb = true,
	enable_hsl = true,
	enable_ansi = true,
	enable_var_usage = true,
	enable_tailwind = false,
})

-- Neovim's LSP document colors are off, so colors aren't painted twice
vim.lsp.document_color.enable(false)

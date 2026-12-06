-- Plugin hooks, registered before vim.pack.add so they also run on install
vim.api.nvim_create_autocmd("PackChanged", {
	group = vim.api.nvim_create_augroup("khanhcao.pack_hooks", { clear = true }),
	callback = function(ev)
		local name, kind = ev.data.spec.name, ev.data.kind
		-- Keep parsers in sync with the nvim-treesitter version
		if name == "nvim-treesitter" and kind == "update" then
			if not ev.data.active then
				vim.cmd.packadd("nvim-treesitter")
			end
			vim.cmd("TSUpdate")
		end
	end,
})

vim.pack.add({
	"https://github.com/Shatur/neovim-ayu",
	"https://github.com/nvim-mini/mini.icons",
	"https://github.com/folke/snacks.nvim",
	"https://github.com/rachartier/tiny-cmdline.nvim",
	"https://github.com/b0o/incline.nvim",
	"https://github.com/stevearc/oil.nvim",
	{ src = "https://github.com/nvim-treesitter/nvim-treesitter", version = "main" },
	"https://github.com/folke/todo-comments.nvim",
	"https://github.com/brenoprata10/nvim-highlight-colors",
	{ src = "https://github.com/saghen/blink.cmp", version = vim.version.range("^1") },
	"https://github.com/mason-org/mason.nvim",
	"https://github.com/WhoIsSethDaniel/mason-tool-installer.nvim",
	"https://github.com/neovim/nvim-lspconfig",
	"https://github.com/nvim-mini/mini.pairs",
	"https://github.com/stevearc/conform.nvim",
	"https://github.com/lewis6991/gitsigns.nvim",
	{ src = "https://github.com/craftzdog/mini.diff", version = "feat/grouping" },
	"https://github.com/esmuellert/codediff.nvim",
	"https://github.com/linrongbin16/gitlinker.nvim",
	"https://github.com/zbirenbaum/copilot.lua",
})

-- Colorscheme first, so later groups pick up its highlights
require("khanhcao.plugins.colorscheme")
require("khanhcao.plugins.icons")
require("khanhcao.plugins.snacks")
require("khanhcao.plugins.ui")
require("khanhcao.plugins.explorer")
require("khanhcao.plugins.treesitter")
require("khanhcao.plugins.highlights")
require("khanhcao.plugins.completion")
require("khanhcao.plugins.lsp")
require("khanhcao.plugins.editor")
require("khanhcao.plugins.formatting")
require("khanhcao.plugins.git")
require("khanhcao.plugins.ai")

-- Required last, so every plugin is set up first
require("khanhcao.plugins.keymaps")

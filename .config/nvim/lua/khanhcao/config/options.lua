-- Leader keys, set before any keymap is defined
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- Keyboard only
vim.opt.mouse = ""

-- Yank and paste through the system clipboard
vim.opt.clipboard = "unnamedplus"

-- Indent with 2 spaces
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.softtabstop = 2
vim.opt.expandtab = true
vim.opt.smartindent = true

-- Treat "-" as part of a word (kebab-case, CSS classes)
vim.opt.iskeyword:append("-")

-- Line numbers: hybrid, so the cursor line shows its real number
vim.opt.number = true
vim.opt.relativenumber = true

-- Buffer view
vim.opt.cursorline = true
vim.opt.wrap = false
vim.opt.scrolloff = 10
vim.opt.sidescrolloff = 8

-- Always show the sign column so text doesn't shift when git/diagnostic marks appear
vim.opt.signcolumn = "yes"

-- Maximize vertical space: hidden command line, one global statusline
vim.opt.cmdheight = 0
vim.opt.laststatus = 3

-- Rounded borders on every floating window
vim.opt.winborder = "rounded"

-- Popup menu: at most 10 rows, slightly see-through
vim.opt.pumheight = 10
vim.opt.pumblend = 10

-- Briefly flash the matching bracket
vim.opt.showmatch = true
vim.opt.matchtime = 2

-- Show the file name in the terminal title
vim.opt.title = true

-- Diagonal fill in empty diff areas
vim.opt.fillchars:append({ diff = "╱" })

-- Search: case-insensitive until a capital letter is typed
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- :find searches subfolders
vim.opt.path:append("**")

-- Command-line completion
vim.opt.wildmode = "longest:full,full"
vim.opt.wildignore:append({ "*/node_modules/*", "*.o", "*.obj", "*.pyc", "*.class", "*.jar" })

-- No swap files or write backups
vim.opt.swapfile = false
vim.opt.writebackup = false

-- Persistent undo that survives closing the file
local undodir = vim.fn.expand("~/.cache/nvim/undodir")
vim.fn.mkdir(undodir, "p")
vim.opt.undodir = undodir
vim.opt.undofile = true

-- Snappier timing: faster CursorHold, key sequences resolve without lag
vim.opt.updatetime = 300
vim.opt.timeoutlen = 500
vim.opt.ttimeoutlen = 0

-- New splits open below and to the right
vim.opt.splitbelow = true
vim.opt.splitright = true

-- Folds from Treesitter, everything starts unfolded
vim.opt.foldmethod = "expr"
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()"
vim.opt.foldlevel = 99

-- Messages: Neovim 0.12's experimental ui2
require("vim._core.ui2").enable({
	msg = {
		-- Short messages go to a corner popup
		target = "msg",
		targets = {
			-- Output of a command I type stays in the command line, whatever its kind
			typed_cmd = "cmd",
			-- Long output goes to the scrollable pager
			emsg = "pager",
			echoerr = "pager",
			lua_error = "pager",
			rpc_error = "pager",
			list_cmd = "pager",
			verbose = "pager",
			shell_cmd = "pager",
			shell_out = "pager",
			shell_err = "pager",
			shell_ret = "pager",
			progress = "pager",
			-- These stay in the command line
			search_cmd = "cmd",
			search_count = "cmd",
			completion = "cmd",
			wildlist = "cmd",
			confirm = "cmd",
		},
		msg = {
			height = 0.3,
			timeout = 5000,
		},
		pager = {
			height = 0.5,
		},
	},
})

-- Custom tabline (utils/tabline.lua), shown only with 2 or more tabs
Khanhcao.tabline.setup()

-- Diagnostics: underlined, not updated while typing, sorted by severity
local diagnostic_icons = Khanhcao.icons.diagnostics
local severity = vim.diagnostic.severity
vim.diagnostic.config({
	underline = true,
	update_in_insert = false,
	severity_sort = true,
	-- Inline text: ● message, with the source only when there are several
	virtual_text = {
		prefix = "●",
		source = "if_many",
	},
	-- Gutter icons from the shared icon set
	signs = {
		text = {
			[severity.ERROR] = diagnostic_icons.Error,
			[severity.WARN] = diagnostic_icons.Warn,
			[severity.INFO] = diagnostic_icons.Info,
			[severity.HINT] = diagnostic_icons.Hint,
		},
	},
})

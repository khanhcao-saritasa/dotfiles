-- Auto-close brackets and quotes, in insert and command mode
require("mini.pairs").setup({
	modes = { insert = true, command = true, terminal = false },
})

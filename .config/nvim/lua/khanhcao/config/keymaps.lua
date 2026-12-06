local map = vim.keymap.set

-- Delete without copying
map("n", "x", '"_x', { desc = "Delete char without copying" })
map("n", "dw", 'vb"_d', { desc = "Delete word backwards without copying" })

-- Delete, change, and paste without touching the yank register
map({ "n", "x" }, "<leader>d", '"_d', { desc = "Delete without copying" })
map({ "n", "x" }, "<leader>c", '"_c', { desc = "Change without copying" })
map({ "n", "x" }, "<leader>p", '"0p', { desc = "Paste last yank" })

-- Increment and decrement numbers
map("n", "+", "<C-a>", { desc = "Increment number" })
map("n", "-", "<C-x>", { desc = "Decrement number" })

-- Select all
map("n", "<C-a>", "gg<S-v>G", { desc = "Select all" })

-- Tabs
map("n", "te", "<Cmd>tabedit<CR>", { desc = "New tab" })
map("n", "<Tab>", "<Cmd>tabnext<CR>", { desc = "Next tab" })
map("n", "<S-Tab>", "<Cmd>tabprevious<CR>", { desc = "Previous tab" })

-- Splits and window movement: short, home-row window control
map("n", "ss", "<Cmd>split<CR>", { desc = "Split below" })
map("n", "sv", "<Cmd>vsplit<CR>", { desc = "Split right" })
map("n", "sh", "<C-w>h", { desc = "Window left" })
map("n", "sj", "<C-w>j", { desc = "Window down" })
map("n", "sk", "<C-w>k", { desc = "Window up" })
map("n", "sl", "<C-w>l", { desc = "Window right" })

-- Jump forward in the jump list (<C-i> is Tab in the terminal, and Tab switches tabs).
-- Nvim maps <C-m> and <CR> as one key, so keep Enter's own job in special buffers
-- (quickfix, help, cmdwin, ...) and only jump in regular file buffers.
map("n", "<C-m>", function()
	if vim.bo.buftype ~= "" or vim.fn.getcmdwintype() ~= "" then
		return "<CR>"
	end
	return "<C-i>"
end, { expr = true, desc = "Jump forward" })

-- Open a line below or above without continuing a comment
map("n", "<leader>o", "o<Esc>^Da", { desc = "Open line below (no comment)" })
map("n", "<leader>O", "O<Esc>^Da", { desc = "Open line above (no comment)" })

-- Close every hidden buffer, except unsaved ones
map("n", "<leader>bd", Khanhcao.editor.close_hidden_buffers, { desc = "Close hidden buffers" })

-- Open the file as of the commit that last touched the line, in a new tab
map("n", "<leader>go", Khanhcao.git.open_at_last_commit, { desc = "Open file at last commit for line" })

-- Agentic coding: pass context from Neovim to an agent
map("n", "<leader>yf", function()
	Khanhcao.editor.copy_path_with_line(false)
end, { desc = "Copy relative path#Lline" })
map("n", "<leader>yp", function()
	Khanhcao.editor.copy_path_with_line(true)
end, { desc = "Copy absolute path#Lline" })
map("x", "<leader>cc", Khanhcao.editor.copy_selection_as_code_block, { desc = "Copy selection as code block" })
map("n", "<leader>j", Khanhcao.editor.open_package_json, { desc = "Open package.json" })

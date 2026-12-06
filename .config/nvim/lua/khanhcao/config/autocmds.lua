local group = vim.api.nvim_create_augroup("khanhcao", { clear = true })

-- Flash yanked text briefly
vim.api.nvim_create_autocmd("TextYankPost", {
	group = group,
	callback = function()
		vim.hl.on_yank()
	end,
})

-- Only the active window shows the cursorline
vim.api.nvim_create_autocmd({ "WinEnter", "BufWinEnter" }, {
	group = group,
	callback = function()
		-- Skip floats (ui2 message, pager and cmdline windows)
		if vim.api.nvim_win_get_config(0).relative == "" then
			vim.wo.cursorline = true
		end
	end,
})
vim.api.nvim_create_autocmd("WinLeave", {
	group = group,
	callback = function()
		vim.wo.cursorline = false
	end,
})

-- Redraw every namespace when any diagnostics change, so the "source only when
-- there are several" rule (virtual_text.source = "if_many") also updates text
-- drawn before a second source reported
vim.api.nvim_create_autocmd("DiagnosticChanged", {
	group = group,
	callback = function(ev)
		if vim.api.nvim_buf_is_loaded(ev.buf) then
			vim.diagnostic.show(nil, ev.buf)
		end
	end,
})

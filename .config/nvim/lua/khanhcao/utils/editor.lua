local M = {}

--- Close every listed buffer not shown in any window (in any tab), except unsaved ones.
function M.close_hidden_buffers()
	local closed = 0
	for _, info in ipairs(vim.fn.getbufinfo({ buflisted = 1 })) do
		if #info.windows == 0 and info.changed == 0 then
			if pcall(vim.api.nvim_buf_delete, info.bufnr, {}) then
				closed = closed + 1
			end
		end
	end
	vim.notify(("Closed %d hidden buffer%s"):format(closed, closed == 1 and "" or "s"))
end

local function copy(text)
	vim.fn.setreg("+", text)
	vim.fn.setreg('"', text)
end

--- Copy the current file's path with #L<line>, for pointing an agent at the exact line.
--- @param absolute boolean Absolute path instead of relative to cwd
function M.copy_path_with_line(absolute)
	local path = vim.api.nvim_buf_get_name(0)
	if path == "" then
		vim.notify("Buffer has no file", vim.log.levels.WARN)
		return
	end
	local text = ("%s#L%d"):format(vim.fn.fnamemodify(path, absolute and ":p" or ":."), vim.fn.line("."))
	copy(text)
	vim.notify(text)
end

-- Short language names for code blocks
local short_lang = {
	typescriptreact = "tsx",
	javascriptreact = "jsx",
	typescript = "ts",
	javascript = "js",
}

--- Copy the visual selection (whole lines) as a Markdown code block with
--- filename="…" and line=… attributes, the format Inkdrop uses.
function M.copy_selection_as_code_block()
	local first, last = vim.fn.line("v"), vim.fn.line(".")
	if first > last then
		first, last = last, first
	end
	local lines = vim.api.nvim_buf_get_lines(0, first - 1, last, false)
	local lang = short_lang[vim.bo.filetype] or vim.bo.filetype
	local path = vim.api.nvim_buf_get_name(0)
	local header = ("```%s"):format(lang)
	if path ~= "" then
		header = header .. (' filename="%s"'):format(vim.fn.fnamemodify(path, ":."))
	end
	header = header .. (" line=%d"):format(first)
	copy(table.concat(vim.list_extend({ header }, vim.list_extend(lines, { "```" })), "\n") .. "\n")
	vim.api.nvim_feedkeys(vim.keycode("<Esc>"), "n", false)
	vim.notify(("Copied %d line%s as a code block"):format(#lines, #lines == 1 and "" or "s"))
end

--- Open the project's package.json (searched upward from the current file) in a
--- centered 80% float. q or Esc closes it.
function M.open_package_json()
	local start = vim.api.nvim_buf_get_name(0)
	start = start ~= "" and vim.fs.dirname(start) or vim.fn.getcwd()
	local file = vim.fs.find("package.json", { path = start, upward = true })[1]
	if not file then
		vim.notify("No package.json found", vim.log.levels.WARN)
		return
	end

	local width = math.floor(vim.o.columns * 0.8)
	local height = math.floor((vim.o.lines - vim.o.cmdheight) * 0.8)
	local buf = vim.fn.bufadd(file)
	vim.fn.bufload(buf)
	vim.bo[buf].buflisted = true
	local win = vim.api.nvim_open_win(buf, true, {
		relative = "editor",
		width = width,
		height = height,
		row = math.floor((vim.o.lines - height) / 2) - 1,
		col = math.floor((vim.o.columns - width) / 2),
		title = " " .. vim.fn.fnamemodify(file, ":~:.") .. " ",
		title_pos = "center",
	})

	-- q / Esc close the float; the maps are removed again when it closes, so the
	-- buffer behaves normally in regular windows
	local close = function()
		if vim.api.nvim_win_is_valid(win) then
			vim.api.nvim_win_close(win, false)
		end
	end
	vim.keymap.set("n", "q", close, { buffer = buf, nowait = true, desc = "Close package.json" })
	vim.keymap.set("n", "<Esc>", close, { buffer = buf, nowait = true, desc = "Close package.json" })
	vim.api.nvim_create_autocmd("WinClosed", {
		pattern = tostring(win),
		once = true,
		callback = function()
			pcall(vim.keymap.del, "n", "q", { buffer = buf })
			pcall(vim.keymap.del, "n", "<Esc>", { buffer = buf })
		end,
	})
end

return M

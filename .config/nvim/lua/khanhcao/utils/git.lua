local M = {}

local function git(args, cwd)
	local result = vim.system(vim.list_extend({ "git" }, args), { cwd = cwd, text = true }):wait()
	if result.code ~= 0 then
		return nil, vim.trim(result.stderr or "")
	end
	return result.stdout
end

--- Open the file as of the commit that last touched the cursor line, in a new tab.
--- Shows the context of an old change without leaving the editor.
function M.open_at_last_commit()
	local path = vim.api.nvim_buf_get_name(0)
	if path == "" or vim.bo.buftype ~= "" then
		vim.notify("Not a file", vim.log.levels.WARN)
		return
	end
	local dir = vim.fs.dirname(path)
	local line = vim.api.nvim_win_get_cursor(0)[1]

	-- Porcelain blame: "<sha> <orig_line> <final_line> ...", then "filename <path at that commit>"
	local blame, err = git({ "blame", "--porcelain", "-L", line .. "," .. line, "--", path }, dir)
	if not blame then
		vim.notify("git blame: " .. err, vim.log.levels.ERROR)
		return
	end
	local sha, orig_line = blame:match("^(%x+) (%d+)")
	local old_path = blame:match("\nfilename ([^\n]+)")
	if not sha or sha:match("^0+$") then
		vim.notify("Line is not committed yet", vim.log.levels.WARN)
		return
	end

	local content, show_err = git({ "show", sha .. ":" .. old_path }, dir)
	if not content then
		vim.notify("git show: " .. show_err, vim.log.levels.ERROR)
		return
	end

	vim.cmd.tabnew()
	local buf = vim.api.nvim_get_current_buf()
	vim.api.nvim_buf_set_lines(buf, 0, -1, false, vim.split(content, "\n", { trimempty = false }))
	if vim.api.nvim_buf_get_lines(buf, -2, -1, false)[1] == "" then
		vim.api.nvim_buf_set_lines(buf, -2, -1, false, {}) -- drop the trailing newline's empty line
	end
	vim.api.nvim_buf_set_name(buf, ("git://%s/%s"):format(sha:sub(1, 7), old_path))
	vim.bo[buf].buftype = "nofile"
	vim.bo[buf].bufhidden = "wipe"
	vim.bo[buf].modifiable = false
	vim.bo[buf].filetype = vim.filetype.match({ filename = old_path, buf = buf }) or ""
	vim.api.nvim_win_set_cursor(0, { math.min(tonumber(orig_line), vim.api.nvim_buf_line_count(buf)), 0 })
	vim.cmd("normal! zz")
end

return M

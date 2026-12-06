-- Keymaps that depend on plugins. Required last, after every group is set up.

local map = vim.keymap.set

-- Snacks words: jump between occurrences of the word under the cursor
map("n", "]]", function()
	Snacks.words.jump(vim.v.count1)
end, { desc = "Next reference" })
map("n", "[[", function()
	Snacks.words.jump(-vim.v.count1)
end, { desc = "Previous reference" })

-- Snacks picker
map("n", ";f", function()
	Snacks.picker.files()
end, { desc = "Find files" })
map("n", ";r", function()
	Snacks.picker.grep()
end, { desc = "Live grep" })
map("n", ";;", function()
	Snacks.picker.resume()
end, { desc = "Resume last picker" })
map("n", "\\\\", function()
	Snacks.picker.buffers()
end, { desc = "Buffers" })
map("n", ";e", function()
	Snacks.picker.diagnostics()
end, { desc = "Diagnostics" })
map("n", ";n", function()
	Snacks.picker.notifications()
end, { desc = "Notification history" })
map("n", ";h", function()
	Snacks.picker.git_diff()
end, { desc = "Git hunks" })

-- Oil file explorer
map("n", "sf", function()
	require("oil").open_float(nil, { preview = {} })
end, { desc = "File explorer" })
vim.api.nvim_create_autocmd("FileType", {
	group = vim.api.nvim_create_augroup("khanhcao.oil_keymaps", { clear = true }),
	pattern = "oil",
	callback = function(ev)
		local actions = require("oil.actions")
		map("n", "h", actions.parent.callback, { buffer = ev.buf, desc = "Parent directory" })
		map("n", "q", actions.close.callback, { buffer = ev.buf, desc = "Close oil" })
	end,
})

-- LSP: go to the source definition in TypeScript (skipping the .d.ts),
-- the implementation in other languages
local function goto_source_or_implementation(buf)
	local client = vim.lsp.get_clients({ bufnr = buf, name = "vtsls" })[1]
	if not client then
		Snacks.picker.lsp_implementations()
		return
	end
	local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
	client:request("workspace/executeCommand", {
		command = "typescript.goToSourceDefinition",
		arguments = { params.textDocument.uri, params.position },
	}, function(err, result)
		if err then
			vim.notify("Source definition: " .. err.message, vim.log.levels.ERROR)
			return
		end
		local locations = vim.islist(result) and result or (result and { result } or {})
		if #locations == 0 then
			vim.notify("No source definition found", vim.log.levels.WARN)
		elseif #locations == 1 then
			vim.lsp.util.show_document(locations[1], client.offset_encoding, { focus = true })
		else
			vim.fn.setqflist({}, " ", {
				title = "Source definitions",
				items = vim.lsp.util.locations_to_items(locations, client.offset_encoding),
			})
			Snacks.picker.qflist()
		end
	end, buf)
end

-- LSP keymaps, only in buffers with a language server
vim.api.nvim_create_autocmd("LspAttach", {
	group = vim.api.nvim_create_augroup("khanhcao.lsp_keymaps", { clear = true }),
	callback = function(ev)
		local function lsp_map(mode, lhs, rhs, desc, opts)
			map(mode, lhs, rhs, vim.tbl_extend("force", { buffer = ev.buf, desc = desc }, opts or {}))
		end
		-- Through the picker
		lsp_map("n", "gd", function()
			Snacks.picker.lsp_definitions()
		end, "Go to definition")
		lsp_map("n", "gD", function()
			Snacks.picker.lsp_declarations()
		end, "Go to declaration")
		lsp_map("n", "gy", function()
			Snacks.picker.lsp_type_definitions()
		end, "Go to type definition")
		-- nowait: Neovim's built-in gra/grn/grr/... maps would otherwise delay gr
		lsp_map("n", "gr", function()
			Snacks.picker.lsp_references()
		end, "References", { nowait = true })
		lsp_map("n", "gI", function()
			goto_source_or_implementation(ev.buf)
		end, "Go to source definition / implementation")
		lsp_map("n", ";c", function()
			Snacks.picker.lsp_incoming_calls()
		end, "Incoming calls")
		lsp_map("n", "K", vim.lsp.buf.hover, "Hover docs")
		lsp_map("n", "gK", vim.lsp.buf.signature_help, "Signature help")
		lsp_map("i", "<C-k>", vim.lsp.buf.signature_help, "Signature help")
		lsp_map({ "n", "x" }, "<leader>ca", vim.lsp.buf.code_action, "Code actions")
		lsp_map("n", "<leader>cr", vim.lsp.buf.rename, "Rename symbol")
		lsp_map("n", "<leader>cR", function()
			Snacks.rename.rename_file()
		end, "Rename file (update imports)")
	end,
})

-- Jump to the next diagnostic with a float
map("n", "<C-j>", function()
	vim.diagnostic.jump({ count = 1, float = true })
end, { desc = "Next diagnostic" })

-- Format now
map({ "n", "x" }, "<leader>f", function()
	require("conform").format({ lsp_format = "fallback" })
end, { desc = "Format" })

-- LSP info
map("n", "<leader>cl", "<Cmd>checkhealth vim.lsp<CR>", { desc = "LSP info" })

-- Gitsigns: blame and staging
local gitsigns = require("gitsigns")
map("n", "<leader>gb", gitsigns.blame_line, { desc = "Blame line" })
map("n", "<leader>gB", gitsigns.blame, { desc = "Blame buffer" })
map("n", "<leader>gs", function()
	-- Stage the buffer, or unstage it if nothing is left to stage
	if #(gitsigns.get_hunks() or {}) > 0 then
		gitsigns.stage_buffer()
	else
		gitsigns.reset_buffer_index()
	end
end, { desc = "Stage / unstage buffer" })
-- stage_hunk unstages the hunk when it is already staged
map("n", "<leader>gh", gitsigns.stage_hunk, { desc = "Stage / unstage hunk" })
map("x", "<leader>gh", function()
	gitsigns.stage_hunk({ vim.fn.line("."), vim.fn.line("v") })
end, { desc = "Stage / unstage selected lines" })

-- mini.diff: toggle the diff overlay
map("n", "<leader>gd", function()
	MiniDiff.toggle_overlay(0)
end, { desc = "Toggle diff overlay" })

-- codediff: diff view and history
map("n", "<leader>dv", function()
	if require("codediff").get_session() then
		vim.cmd.tabclose()
	else
		vim.cmd("CodeDiff")
	end
end, { desc = "Toggle diff view" })
map("n", "<leader>dh", "<Cmd>CodeDiff history %<CR>", { desc = "File history" })
map("n", "<leader>dH", "<Cmd>CodeDiff history<CR>", { desc = "Repo history" })

-- Lazygit: remember the current window, so pressing e in lazygit opens the file there
map("n", ";g", function()
	vim.g.lazygit_origin_win = vim.api.nvim_get_current_win()
	Snacks.lazygit()
end, { desc = "Lazygit" })

-- Copilot (insert mode). Keys fall through to their normal meaning when no
-- suggestion is showing. On macOS the terminal needs Option as Alt.
local copilot = require("copilot.suggestion")
local function copilot_map(lhs, action, desc, fallback)
	map("i", lhs, function()
		if copilot.is_visible() then
			copilot[action]()
		elseif fallback then
			vim.api.nvim_feedkeys(vim.keycode(lhs), "n", false)
		else
			copilot[action]()
		end
	end, { desc = desc })
end
copilot_map("<C-l>", "accept", "Copilot: accept", true)
copilot_map("<M-l>", "accept_word", "Copilot: accept word", true)
copilot_map("<M-L>", "accept_line", "Copilot: accept line", true)
copilot_map("<M-]>", "next", "Copilot: next suggestion", false)
copilot_map("<M-[>", "prev", "Copilot: previous suggestion", false)
copilot_map("<C-]>", "dismiss", "Copilot: dismiss", true)

-- oil.nvim: the directory is a buffer, so renaming, moving, and deleting
-- files is plain text editing followed by :w. Replaces netrw.
require("oil").setup({
	default_file_explorer = true,
	columns = { "icon", "permissions", "size", "mtime" },
	view_options = {
		show_hidden = true,
	},
	-- Renaming a file asks the LSP to update imports and saves those edits
	lsp_file_methods = {
		enabled = true,
		autosave_changes = true,
	},
	-- Centered float, at most 200 columns wide, with rounded corners
	float = {
		max_width = 200,
		border = "rounded",
	},
	preview_win = {
		update_on_cursor_moved = true,
	},
})

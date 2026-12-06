-- Git signs in the gutter, blame, and hunk staging
require("gitsigns").setup()

-- Diff overlay from the craftzdog/mini.diff fork: groups changes into whole
-- hunks, the way git diff shows them
require("mini.diff").setup({
	view = {
		overlay_style = "hunk",
		-- gitsigns owns the gutter: mini.diff's signs lose to its signs
		style = "sign",
		priority = 1,
	},
	mappings = {
		goto_prev = "[c",
		goto_next = "]c",
	},
})

-- Side-by-side diffs and history (for reviewing large agent changes)
require("codediff").setup({
	explorer = {
		view_mode = "tree",
		width = 50,
		-- Open files as the cursor moves
		auto_open_on_cursor = true,
		-- Show +/- line stats
		line_stats = { enabled = true },
	},
	diff = {
		-- Compact mode: only changes plus 8 context lines, folds synced across panes
		compact = true,
		compact_context_lines = 8,
		compact_sync_folds = true,
	},
})

-- :GitLink copies a GitHub URL for the current line, or the selected range
require("gitlinker").setup()

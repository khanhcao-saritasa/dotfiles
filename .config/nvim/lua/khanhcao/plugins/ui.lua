-- : command line as a floating box, centered left to right, 20% from the top
require("tiny-cmdline").setup({
	position = {
		x = "50%",
		y = "20%",
	},
	-- Keep blink.cmp's command-line menu attached to the floating box
	on_reposition = require("tiny-cmdline").adapters.blink,
})

-- Filename tag in the top-right corner of each window: with one global
-- statusline, each split still needs to say which file it holds
require("incline").setup({
	window = {
		placement = { vertical = "top", horizontal = "right" },
	},
	hide = {
		-- Hide the tag when the cursor reaches its line
		cursorline = "focused_win",
	},
	render = function(props)
		local name = vim.fn.fnamemodify(vim.api.nvim_buf_get_name(props.buf), ":t")
		if name == "" then
			name = "[No Name]"
		end
		local icon, icon_hl = MiniIcons.get("file", name)
		return {
			{ icon, group = icon_hl },
			" ",
			name,
			vim.bo[props.buf].modified and " [+]" or "",
		}
	end,
})

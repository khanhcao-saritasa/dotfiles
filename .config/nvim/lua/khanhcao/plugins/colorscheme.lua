-- Ayu mirage with a transparent background, so the terminal's blur shows through
local transparent = { bg = "none" }

require("ayu").setup({
	mirage = true,
	overrides = {
		Normal = transparent,
		NormalNC = transparent,
		NormalFloat = transparent,
		SignColumn = transparent,
		FoldColumn = transparent,
		Folded = transparent,
		LineNr = transparent,
		EndOfBuffer = transparent,
		WinSeparator = transparent,
		MsgArea = transparent,
	},
})

vim.cmd.colorscheme("ayu-mirage")

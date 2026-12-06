-- Shared icon set, for icons mini.icons doesn't cover (Nerd Font codicons)
return {
	diagnostics = {
		Error = "\u{f057} ", -- nf-fa-times_circle
		Warn = "\u{f071} ", -- nf-fa-warning
		Info = "\u{f05a} ", -- nf-fa-info_circle
		Hint = "\u{f0eb} ", -- nf-fa-lightbulb_o
	},
	-- LSP completion item kinds
	kinds = {
		Text = "\u{ea93}",
		Method = "\u{ea8c}",
		Function = "\u{ea8c}",
		Constructor = "\u{ea8c}",
		Field = "\u{eb5f}",
		Variable = "\u{ea88}",
		Property = "\u{eb65}",
		Class = "\u{eb5b}",
		Interface = "\u{eb61}",
		Struct = "\u{ea91}",
		Module = "\u{ea8b}",
		Unit = "\u{ea96}",
		Value = "\u{ea95}",
		Enum = "\u{ea95}",
		EnumMember = "\u{eb5e}",
		Keyword = "\u{eb62}",
		Constant = "\u{eb5d}",
		Snippet = "\u{eb66}",
		Color = "\u{eb5c}",
		File = "\u{eb60}",
		Reference = "\u{eb36}",
		Folder = "\u{ea83}",
		Event = "\u{ea86}",
		Operator = "\u{eb64}",
		TypeParameter = "\u{ea92}",
	},
}

-- Ignore empty rules
local lint = { lint = { emptyRules = "ignore" } }

---@type vim.lsp.Config
return {
	settings = {
		css = lint,
		scss = lint,
		less = lint,
	},
}

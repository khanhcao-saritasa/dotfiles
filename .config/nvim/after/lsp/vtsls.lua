-- TypeScript/JavaScript language settings, shared by both languages
local lang = {
	-- Update imports when a file moves
	updateImportsOnFileMove = { enabled = "always" },
	-- Complete functions with their call parentheses and arguments
	suggest = { completeFunctionCalls = true },
	-- Short inlay hints: no variable types
	inlayHints = {
		enumMemberValues = { enabled = true },
		functionLikeReturnTypes = { enabled = true },
		parameterNames = { enabled = "literals" },
		parameterTypes = { enabled = true },
		propertyDeclarationTypes = { enabled = true },
		variableTypes = { enabled = false },
	},
}

---@type vim.lsp.Config
return {
	settings = {
		complete_function_calls = true,
		vtsls = {
			-- Use the workspace's own TypeScript version
			autoUseWorkspaceTsdk = true,
			experimental = {
				maxInlayHintLength = 30,
				-- Server-side fuzzy matching for completion
				completion = { enableServerSideFuzzyMatch = true },
			},
		},
		typescript = lang,
		javascript = lang,
	},
}

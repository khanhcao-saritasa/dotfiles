-- Neovim's runtime, libuv types, and every installed plugin (for globals like Snacks)
local library = { vim.env.VIMRUNTIME, "${3rd}/luv/library" }
for _, plugin in ipairs(vim.pack.get()) do
	table.insert(library, plugin.path)
end

---@type vim.lsp.Config
return {
	settings = {
		Lua = {
			-- Knows the Neovim runtime
			runtime = {
				version = "LuaJIT",
				path = { "lua/?.lua", "lua/?/init.lua" },
			},
			workspace = {
				checkThirdParty = false,
				library = library,
			},
			-- Show parameter-type hints only
			hint = {
				enable = true,
				paramType = true,
				paramName = "Disable",
				setType = false,
				semicolon = "Disable",
				arrayIndex = "Disable",
			},
			-- Silence a few noisy checks
			diagnostics = {
				disable = { "incomplete-signature-doc", "trailing-space", "missing-fields" },
			},
		},
	},
}

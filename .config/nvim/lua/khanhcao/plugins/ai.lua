-- Copilot inline suggestions. Requires :Copilot auth once.
-- Uses the copilot-language-server Mason installs (5.1) instead of downloading its own.
local mason_server = vim.fn.exepath("copilot-language-server")

require("copilot").setup({
	suggestion = {
		enabled = true,
		auto_trigger = true,
		-- Keys live in plugins/keymaps.lua
		keymap = {
			accept = false,
			accept_word = false,
			accept_line = false,
			next = false,
			prev = false,
			dismiss = false,
		},
	},
	panel = { enabled = false },
	-- Notes and docs benefit from suggestions as much as code does
	filetypes = {
		markdown = true,
		help = true,
	},
	-- The default only attaches to listed, regular buffers, which leaves out help
	-- (unlisted, buftype=help). Let help through, keep the rest of the rule.
	should_attach = function(buf)
		if vim.bo[buf].buftype == "help" then
			return true
		end
		return vim.bo[buf].buflisted and vim.bo[buf].buftype == ""
	end,
	server = {
		type = "binary",
		custom_server_filepath = mason_server ~= "" and mason_server or nil,
	},
})

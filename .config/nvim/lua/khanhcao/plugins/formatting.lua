-- .mdx files: give them a filetype, highlighted by the markdown parser
vim.filetype.add({ extension = { mdx = "mdx" } })
vim.treesitter.language.register("markdown", "mdx")

-- oxfmt runs only when the project has an oxfmt config (or a Vite+ vite.config),
-- so projects using prettier keep their own formatter
local oxfmt_configs = { ".oxfmtrc.json", ".oxfmtrc.jsonc", "oxfmt.config.ts", "oxfmt.config.mts" }
local vite_configs = { "vite.config.ts", "vite.config.js" }

local function has_oxfmt_config(dir)
	if vim.fs.root(dir, oxfmt_configs) then
		return true
	end
	local vite = vim.fs.find(vite_configs, { path = dir, upward = true })[1]
	if not vite then
		return false
	end
	local file = io.open(vite, "r")
	if not file then
		return false
	end
	local text = file:read("*a")
	file:close()
	return text:find("vite-plus", 1, true) ~= nil
end

-- oxfmt, then prettierd, then prettier: first available
local web = { "oxfmt", "prettierd", "prettier", stop_after_first = true }

require("conform").setup({
	formatters_by_ft = {
		javascript = web,
		typescript = web,
		javascriptreact = web,
		typescriptreact = web,
		json = web,
		css = web,
		scss = web,
		less = web,
		html = web,
		markdown = web,
		mdx = web,
		yaml = web,
		lua = { "stylua" },
		sh = { "shfmt" },
	},
	formatters = {
		oxfmt = {
			condition = function(_, ctx)
				return has_oxfmt_config(ctx.dirname)
			end,
		},
	},
	-- Format on save, falling back to the LSP; :ToggleFormatter turns it off per buffer
	format_on_save = function(buf)
		if vim.b[buf].disable_autoformat then
			return
		end
		return { timeout_ms = 1000, lsp_format = "fallback" }
	end,
})

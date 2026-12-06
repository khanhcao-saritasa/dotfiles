-- Custom tabline, no plugin. Each tab is a trapezoid (wider at the bottom):
-- slanted separators in the tab's color on a transparent background.
local M = {}

-- solarized-osaka palette
local colors = {
	base4 = "#ffffff",
	yellow = "#b28500",
	base0 = "#9eabac",
	base02 = "#063540",
}

local sep_left = "\u{e0ba}" -- lower-right triangle: left edge slants outward going down
local sep_right = "\u{e0b8}" -- lower-left triangle: right edge slants outward going down
local padding = "   "
local max_name = 20

local function set_highlights()
	local hl = vim.api.nvim_set_hl
	hl(0, "KhanhcaoTabActive", { fg = colors.base4, bg = colors.yellow, bold = true })
	hl(0, "KhanhcaoTabActiveSep", { fg = colors.yellow, bg = "none" })
	hl(0, "KhanhcaoTabInactive", { fg = colors.base0, bg = colors.base02 })
	hl(0, "KhanhcaoTabInactiveSep", { fg = colors.base02, bg = "none" })
	hl(0, "KhanhcaoTabFill", { bg = "none" })
end

--- Label for a tab: its active window's file name, with icon and unsaved marker.
local function label(tabpage)
	local win = vim.api.nvim_tabpage_get_win(tabpage)
	local buf = vim.api.nvim_win_get_buf(win)
	local path = vim.api.nvim_buf_get_name(buf)

	local name, icon
	if vim.bo[buf].buftype == "terminal" then
		name = "[Terminal]"
	elseif vim.bo[buf].filetype == "oil" and package.loaded["oil"] then
		-- Oil shows its directory (~/foo), cut from the left when too long
		local dir = require("oil").get_current_dir(buf) or path
		name = vim.fn.fnamemodify(dir, ":~"):gsub("(.)/$", "%1")
		local len = vim.fn.strchars(name)
		if len > max_name then
			name = "…" .. vim.fn.strcharpart(name, len - (max_name - 3))
		end
	elseif path == "" then
		name = "[No Name]"
	else
		name = vim.fn.fnamemodify(path, ":t")
		icon = MiniIcons and MiniIcons.get("file", name) or nil
		if vim.fn.strchars(name) > max_name then
			name = vim.fn.strcharpart(name, 0, max_name - 3) .. "…"
		end
	end

	local parts = {}
	if vim.bo[buf].modified then
		table.insert(parts, "[+]")
	end
	if icon then
		table.insert(parts, icon)
	end
	table.insert(parts, name)
	-- Escape % so file names can't inject statusline items
	return (table.concat(parts, " "):gsub("%%", "%%%%"))
end

function M.render()
	local current = vim.api.nvim_get_current_tabpage()
	local out = {}
	for i, tabpage in ipairs(vim.api.nvim_list_tabpages()) do
		local group = tabpage == current and "KhanhcaoTabActive" or "KhanhcaoTabInactive"
		table.insert(
			out,
			("%%%dT%%#%sSep#%s%%#%s#%s%s%s%%#%sSep#%s%%T"):format(
				i,
				group,
				sep_left,
				group,
				padding,
				label(tabpage),
				padding,
				group,
				sep_right
			)
		)
	end
	table.insert(out, "%#KhanhcaoTabFill#")
	return table.concat(out)
end

function M.setup()
	set_highlights()
	vim.api.nvim_create_autocmd("ColorScheme", {
		group = vim.api.nvim_create_augroup("khanhcao.tabline", { clear = true }),
		callback = set_highlights,
	})
	vim.o.showtabline = 1 -- only when there are 2 or more tabs
	vim.o.tabline = "%!v:lua.Khanhcao.tabline.render()"
end

return M

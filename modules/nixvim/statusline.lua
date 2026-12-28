local function mode_label(hl, name)
	return "%#" .. hl .. "#%#(%$Bold$ " .. name .. " "
end

local modes = {
	n = mode_label("String", "Normal"),
	i = mode_label("MoreMsg", "Insert"),
	R = mode_label("ErrorMsg", "Replace"),
	c = mode_label("WarningMsg", "Command"),
	v = mode_label("Statement", "Visual"),
	V = mode_label("Statement", "Visual Line"),
	["\22"] = mode_label("Statement", "Visual Block"),
	s = mode_label("Statement", "Select"),
	S = mode_label("Statement", "Select Line"),
	["\19"] = mode_label("Statement", "Select Block"),
	r = mode_label("Title", "Prompt"),
	["!"] = mode_label("Title", "Shell"),
	t = mode_label("Title", "Terminal"),
	unknown = mode_label("Title", "Unknown")
}

local group = vim.api.nvim_create_augroup("UserStatusline", { clear = true })

vim.api.nvim_create_autocmd("DiagnosticChanged", {
	group = group,
	callback = function (ev)
		vim.b[ev.buf].statusline_diagnostics = vim.diagnostic.status(ev.buf):gsub(":(%d+)", " %1")
		vim.cmd.redrawstatus()
	end
})
vim.api.nvim_create_autocmd("User", {
	group = group,
	pattern = "GitSignsUpdate",
	callback = function () vim.cmd.redrawstatus() end
})

local function diagnostics()
	local text = vim.b.statusline_diagnostics
	if not text or text == "" or not vim.diagnostic.is_enabled({ bufnr = 0 }) then return "" end
	return " " .. text .. " "
end

local function count_matches()
	local ok, count = pcall(vim.fn.searchcount)
	if not ok or not count.current or count.total == 0 then return "" end
	if count.incomplete == 1 then return "?/?" end
	local function limit(n)
		return n > count.maxcount and ">" .. count.maxcount or n
	end
	return limit(count.current) .. "/" .. limit(count.total)
end

local last_search = {}
local function search_count(buf)
	if vim.v.hlsearch == 0 then return "" end
	local pattern = vim.fn.getreg("/", false, false)
	if pattern == "" then return "" end
	if pattern:find("\\%", 1, true) then return count_matches() end

	local row, col = unpack(vim.api.nvim_win_get_cursor(0))
	local tick = vim.api.nvim_buf_get_changedtick(buf)
	local s = last_search
	if s.buf == buf and s.tick == tick and s.row == row and s.col == col and s.pattern == pattern then
		return s.count
	end

	s.buf, s.tick, s.row, s.col, s.pattern = buf, tick, row, col, pattern
	s.count = count_matches()
	return s.count
end

local function selection_count(mode)
	local block = mode == "\22" or mode == "\19"
	local linewise = mode == "V" or mode == "S"
	if not block and not linewise and mode ~= "v" and mode ~= "s" then return "" end

	local rows = math.abs(vim.fn.line("v") - vim.fn.line(".")) + 1
	if block then
		local left = vim.fn.virtcol("v", true)
		local right = vim.fn.virtcol(".", true)
		---@cast left [integer, integer]
		---@cast right [integer, integer]
		if left[1] > right[1] then
			left, right = right, left
		end
		local width
		if vim.fn.getcurpos()[5] == vim.v.maxcol then
			width = vim.fn.virtcol("$") - left[1]
		elseif vim.o.selection == "exclusive" and left[2] < right[1] then
			width = right[1] - left[1]
		else
			width = right[2] - left[1] + 1
		end
		return ("%dx%d"):format(rows, math.max(1, width))
	end
	if linewise or rows > 1 then return tostring(rows) end

	local text = vim.fn.getregion(vim.fn.getpos("v"), vim.fn.getpos("."))[1]
	return tostring(vim.fn.strchars(text or "", true))
end

local function center(mode, buf)
	local search, selection = search_count(buf), selection_count(mode)
	if search == "" and selection == "" then return "" end
	local matches = search ~= "" and "  " .. search .. " " or ""
	local selected = selection ~= "" and " 󰔌 " .. selection .. " " or ""
	return "%#Special#" .. matches .. selected .. "%*%="
end

local ruler = '%l|%L│%2v|%-2{virtcol("$") - 1} '

local function git_status()
	local head = vim.b.gitsigns_head
	local text = ""
	if head then
		if head == "" then head = "-" end
		text = "%#Constant#  " .. head:gsub("%%", "%%%%") .. " "
	end
	local diff = vim.b.gitsigns_status_dict
	if not diff then return text end
	if (diff.added or 0) > 0 then text = text .. "%#GitSignsAdd# " .. diff.added .. " " end
	if (diff.changed or 0) > 0 then text = text .. "%#GitSignsChange# " .. diff.changed .. " " end
	if (diff.removed or 0) > 0 then text = text .. "%#GitSignsDelete# " .. diff.removed .. " " end
	return text
end

local function relative_path(cwd, path)
	local up = ""
	while cwd ~= "/" do
		if path == cwd then return up == "" and "." or up:sub(1, -2) end
		if vim.startswith(path, cwd .. "/") then return up .. path:sub(#cwd + 2) end
		cwd = vim.fs.dirname(cwd)
		up = up .. "../"
	end
	return up .. path:sub(2)
end

local cached_paths = {}
local function paths(buf)
	local cwd = vim.uv.cwd() or ""
	local path = vim.api.nvim_buf_get_name(buf)
	local buftype = vim.bo.buftype
	local cached = cached_paths
	if cached.cwd == cwd and cached.path == path and cached.buftype == buftype then
		return cached.directory, cached.filename
	end

	cached.cwd, cached.path, cached.buftype = cwd, path, buftype
	cached.directory = cwd:gsub("%%", "%%%%")
	if buftype == "terminal" then
		cached.filename = "%t"
	elseif buftype == "" and cwd ~= "" and path:sub(1, 1) == "/" then
		cached.filename = relative_path(cwd, path):gsub("%%", "%%%%") .. "%m%r"
	else
		cached.filename = "%f%m%r"
	end
	return cached.directory, cached.filename
end

local function file_icon()
	local ft = vim.bo.filetype
	if ft == "" then return "" end
	local icon, hl = require("real-icons").get("file", vim.api.nvim_buf_get_name(0), { filetype = ft })
	return "%#" .. hl .. "#" .. icon .. " "
end

function _G.UserStatusline()
	local mode = vim.fn.mode()
	local label = modes[mode] or modes.unknown
	local buf = vim.api.nvim_get_current_buf()
	local directory, filename = paths(buf)

	-- %#) returns to the mode color, so the ruler uses it too.
	return label
		.. git_status() .. "%<%#Directory# "
		.. directory .. " %*%="
		.. center(mode, buf) .. diagnostics()
		.. " " .. file_icon()
		.. "%#Directory#" .. filename
		.. " %#) " .. ruler
end

vim.go.statusline = "%!v:lua.UserStatusline()"

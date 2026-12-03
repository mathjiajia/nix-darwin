local block = vim.env.REX_BLOCK
if not block then return end

local agent

-- Rex turns {file} and {this} into @-mentions of the file and of the line or selection.
local prompts = {
	changes = "Review my changes",
	diagnostics = "Fix the diagnostics in {file}\n{diagnostics}",
	explain = "Explain {this}",
	fix = "Fix {this}",
	optimize = "How can {this} be optimized?"
}

local function notify(msg, level)
	vim.notify(msg, level or vim.log.levels.WARN, { title = "Agent" })
end

local function rex(args, stdin, on_success)
	vim.system(
		{ "rex", unpack(args) }, { stdin = stdin, text = true },
		vim.schedule_wrap(function (result)
			if result.code ~= 0 then return notify(vim.trim(result.stderr)) end
			if on_success then on_success(vim.json.decode(result.stdout)) end
		end)
	)
end

local function buffer_file()
	local name = vim.api.nvim_buf_get_name(0)
	if name ~= "" and vim.bo.buftype == "" then return name end
end

local function saved_file()
	local name = buffer_file()
	if not name then return nil, "This buffer has no file" end
	local saved, err = pcall(vim.api.nvim_command, "silent update")
	if not saved then return nil, "Could not save the buffer: " .. tostring(err) end
	return vim.uv.fs_realpath(name)
end

local function in_visual_mode()
	return vim.api.nvim_get_mode().mode:find("^[vV\22]") ~= nil
end

-- Leaving visual mode sets the '< and '> marks to the selection.
local function line_marks()
	if not in_visual_mode() then return ".", "." end
	vim.cmd.normal({ vim.keycode("<Esc>"), bang = true })
	return "'<", "'>"
end

local function focus_after_picker_closes(block_id)
	vim.defer_fn(function () rex({ "focus", block_id }) end, 200)
end

local function send(args)
	args.to = agent
	rex({ "do", "agent_send", "-b", block, "--args", "-", "--json" }, vim.json.encode(args), function (reply)
		if reply.sent then
			agent = reply.block_id
			if reply.focus_deferred then focus_after_picker_closes(reply.block_id) end
		elseif reply.reason ~= "cancelled" then
			notify("Rex could not send it (" .. tostring(reply.reason) .. ")")
		end
	end)
end

local function send_file(first_mark, last_mark, text)
	local file, err = saved_file()
	if not file then return notify(err) end
	local args = { file = file, text = text }
	if first_mark then
		-- Read the marks after saving. The formatter may move lines, and the marks move with them.
		args.line_start, args.line_end = vim.fn.line(first_mark), vim.fn.line(last_mark)
	end
	send(args)
end

local function select_agent()
	rex({ "do", "agent_pick", "-b", block, "--json" }, nil, function (reply)
		if reply.block_id then
			agent = reply.block_id
			notify("Sending to " .. reply.title, vim.log.levels.INFO)
		elseif reply.reason ~= "cancelled" then
			notify("Rex could not pick an agent (" .. tostring(reply.reason) .. ")")
		end
	end)
end

local function describe(diagnostic)
	local severity = vim.diagnostic.severity[diagnostic.severity]:lower()
	local message = diagnostic.message:gsub("%s*\n%s*", " ")
	local source = diagnostic.source and (" [" .. diagnostic.source .. "]") or ""
	return ("%s (line %d, col %d): %s%s"):format(severity, diagnostic.lnum + 1, diagnostic.col + 1, message, source)
end

local function diagnostics_text(first, last)
	local diagnostics = vim.tbl_filter(function (diagnostic)
		return diagnostic.lnum + 1 >= first and diagnostic.lnum + 1 <= last
	end, vim.diagnostic.get(0))
	if #diagnostics == 0 then return nil end
	table.sort(diagnostics, function (a, b) return a.lnum < b.lnum or (a.lnum == b.lnum and a.col < b.col) end)
	return table.concat(vim.tbl_map(describe, diagnostics), "\n")
end

-- The mention relative to Neovim's directory. Rex writes the sent mention relative to the agent's directory.
local function shown_mention(first, last)
	local reference = vim.fn.expand("%:.")
	if first then
		reference = reference .. (first == last and ("#L%d"):format(first) or ("#L%d-%d"):format(first, last))
	end
	return "@" .. reference
end

-- As in sidekick.nvim, send_prompt fills in each prompt before the menu opens and leaves out the prompts it can't fill.
local function send_prompt()
	if not buffer_file() then return notify("This buffer has no file") end
	local selected = in_visual_mode()
	local first_mark, last_mark = line_marks()
	local first, last = vim.fn.line(first_mark), vim.fn.line(last_mark)
	-- Read diagnostics before saving, because they don't move with the formatter's changes.
	local filled = { diagnostics = diagnostics_text(selected and first or 1, selected and last or vim.fn.line("$")) }
	local shown = { file = shown_mention(), this = shown_mention(first, last) }

	local names = vim.tbl_keys(prompts)
	table.sort(names)
	local items = {}
	for _, name in ipairs(names) do
		local text = prompts[name]:gsub("{(%a+)}", filled)
		local preview = text:gsub("{(%a+)}", shown)
		if not preview:find("{%a+}") then
			table.insert(items, { name = name, text = text, preview = { text = preview } })
		end
	end

	vim.ui.select(
		items,
		{
			prompt = "Prompt",
			format_item = function (item) return ("%-12s %s"):format(item.name, (prompts[item.name]:gsub("\n", "\\n"))) end,
			snacks = { preview = "preview", layout = { hidden = {} } }
		},
		function (item)
			if item then send_file(first_mark, last_mark, item.text) end
		end
	)
end

vim.keymap.set({ "n", "x" }, "<leader>aa", function () send_file(line_marks()) end, {
	desc = "Send line or selection to [a]gent"
})
vim.keymap.set("n", "<leader>af", function () send_file() end, { desc = "Send [f]ile to [a]gent" })
vim.keymap.set({ "n", "x" }, "<leader>ap", send_prompt, { desc = "Send [p]rompt to [a]gent" })
vim.keymap.set("n", "<leader>as", select_agent, { desc = "[S]elect [a]gent" })

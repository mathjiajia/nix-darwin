-- Send the file and lines under the cursor or selection, or the line's diagnostics, to a coding
-- agent in another Rex pane, through agent_send in the Rex config.
local block = vim.env.REX_BLOCK
if not block then return end

local agent

local function notify(msg)
	vim.notify(msg, vim.log.levels.WARN, { title = "Agent" })
end

local function rex(args, stdin, on_success)
	vim.system(
		{ "rex", unpack(args) }, { stdin = stdin, text = true },
		vim.schedule_wrap(function (result)
			if result.code ~= 0 then return notify(vim.trim(result.stderr)) end
			if on_success then on_success(result.stdout) end
		end)
	)
end

-- The agent reads the file from disk. Saving runs the formatter, which can move lines,
-- so read line numbers after saving: the cursor and the selection move with their text.
local function saved_file()
	local name = vim.api.nvim_buf_get_name(0)
	if name == "" or vim.bo.buftype ~= "" then return nil, "This buffer has no file" end
	local saved, err = pcall(vim.api.nvim_command, "silent update")
	if not saved then return nil, "Could not save the buffer: " .. tostring(err) end
	return vim.uv.fs_realpath(name)
end

local function send(args)
	args.to = agent
	rex({ "do", "agent_send", "-b", block, "--args", "-", "--json" }, vim.json.encode(args), function (stdout)
		local reply = vim.json.decode(stdout)
		if not reply.sent then
			if reply.reason ~= "cancelled" then notify("Rex could not send it (" .. tostring(reply.reason) .. ")") end
			return
		end
		agent = reply.block_id
		if reply.focus_deferred then
			vim.defer_fn(function () rex({ "focus", reply.block_id }) end, 200)
		end
	end)
end

local function send_lines(pick)
	local first, last = ".", "."
	if vim.fn.mode():find("^[vV\22]") then
		vim.cmd.normal({ vim.keycode("<Esc>"), bang = true })
		first, last = "'<", "'>"
	end
	local file, err = saved_file()
	if not file then return notify(err) end
	if pick then agent = nil end
	send({ file = file, line_start = vim.fn.line(first), line_end = vim.fn.line(last) })
end

local function describe(diagnostic)
	local severity = vim.diagnostic.severity[diagnostic.severity]:lower()
	local message = diagnostic.message:gsub("%s*\n%s*", " ")
	local source = diagnostic.source and (" [" .. diagnostic.source .. "]") or ""
	return ("%s (col %d): %s%s"):format(severity, diagnostic.col + 1, message, source)
end

local function send_diagnostics()
	-- Diagnostics stay on their old lines when the formatter moves text, so read them before saving.
	local diagnostics = vim.diagnostic.get(0, { lnum = vim.fn.line(".") - 1 })
	if #diagnostics == 0 then return notify("No diagnostics on this line") end
	local text = table.concat(vim.tbl_map(describe, diagnostics), "\n") .. "\n"
	local file, err = saved_file()
	if not file then return notify(err) end
	local row = vim.fn.line(".")
	send({ file = file, line_start = row, line_end = row, text = text })
end

vim.keymap.set({ "n", "x" }, "<leader>aa", function () send_lines(false) end, {
	desc = "Send line or selection to [a]gent"
})
vim.keymap.set({ "n", "x" }, "<leader>as", function () send_lines(true) end, {
	desc = "[S]elect [a]gent and send line or selection"
})
vim.keymap.set("n", "<leader>ad", send_diagnostics, { desc = "Send line [d]iagnostics to [a]gent" })

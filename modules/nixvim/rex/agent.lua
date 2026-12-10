local block = vim.env.REX_BLOCK
if not block then return end

local async = vim.async
local agent

-- The menu lists the prompts in this order.
-- The Rex script turns {file} and {this} into @-mentions of the file and of the line or selection.
local prompts = {
	{ name = "changes", template = "Review my changes" },
	{ name = "diagnostics", template = "Fix the diagnostics in {this}\n{diagnostics}" },
	{ name = "explain", template = "Explain {this}" },
	{ name = "fix", template = "Fix {this}" },
	{ name = "optimize", template = "How can {this} be optimized?" }
}

local function notify(msg, level)
	vim.notify(msg, level or vim.log.levels.WARN, { title = "Agent" })
end

local TIMEOUT_MS = 5000
local queue = async.semaphore(1)

-- Runs fn in a task. Tasks run one at a time, in the order the person started them.
-- A second key press waits for the first one's agent instead of opening a second menu.
local function run(fn)
	async.run(function () queue:with(fn) end):raise_on_error()
end

-- rex, pick_agent and send must run inside a task.

-- Returns the decoded reply. When rex fails, it notifies and returns nil.
local function rex(args, stdin)
	local opts = { stdin = stdin, text = true, timeout = TIMEOUT_MS }
	-- vim.system raises an error when it can't start rex.
	local started, result = async.pawait(3, vim.system, { "rex", unpack(args) }, opts)
	-- vim.system resumes the task in a fast context, where Neovim rejects most API calls.
	async.await(vim.schedule)
	if not started then return notify("Could not run rex: " .. tostring(result)) end
	-- vim.system reports a timeout as code 124.
	if result.code == 124 then return notify(("rex did not answer within %d seconds"):format(TIMEOUT_MS / 1000)) end
	if result.code ~= 0 then return notify(vim.trim(result.stderr)) end
	local decoded, reply = pcall(vim.json.decode, result.stdout)
	if not decoded then return notify("rex gave a reply that is not JSON: " .. vim.trim(result.stdout)) end
	return reply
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

-- default.nix installs the Rex script on Neovim's runtime path, at rex/agent-panes.lua.
local script = vim.api.nvim_get_runtime_file("rex/agent-panes.lua", false)[1]

-- Returns the session's only agent, or the one the person picks. Returns nil when they pick none.
local function pick_agent()
	local agents = rex({ "do", script, "-b", block, "--json" })
	if not agents then return end
	if #agents == 1 then return agents[1] end
	local choice = async.await(3, vim.ui.select, agents, {
		prompt = "Agent",
		format_item = function (item) return item.title .. "  " .. (item.cwd or item.label) end
	})
	return choice
end

-- Sends to the remembered agent. Without a remembered agent, or when it has closed, it picks one with pick_agent.
local function send(args)
	local just_picked = not agent
	if not agent then
		local picked = pick_agent()
		if not picked then return end
		agent = picked.block_id
	end
	args.to = agent
	local reply = rex({ "do", script, "-b", block, "--args", "-", "--json" }, vim.json.encode(args))
	if not reply or reply.sent then return end
	agent = nil
	if just_picked then return notify("The agent closed before the text reached it") end
	send(args)
end

local function send_file(first_mark, last_mark, text)
	local file, err = saved_file()
	if not file then return notify(err) end
	local args = { file = file, text = text }
	if first_mark then
		-- Read the marks after saving. The formatter may move lines, and the marks move with them.
		args.line_start, args.line_end = vim.fn.line(first_mark), vim.fn.line(last_mark)
	end
	run(function () send(args) end)
end

local function select_agent()
	run(function ()
		local picked = pick_agent()
		if not picked then return end
		agent = picked.block_id
		notify("Sending to " .. picked.title, vim.log.levels.INFO)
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

-- Writes the mention for the preview, relative to Neovim's directory.
-- The Rex script writes the sent mention relative to the agent's directory.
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
	local first_mark, last_mark = line_marks()
	local first, last = vim.fn.line(first_mark), vim.fn.line(last_mark)
	-- Read diagnostics before saving, because they don't move with the formatter's changes.
	local filled = { diagnostics = diagnostics_text(first, last) }
	local shown = { file = shown_mention(), this = shown_mention(first, last) }

	local items = {}
	for _, prompt in ipairs(prompts) do
		local text = prompt.template:gsub("{(%a+)}", filled)
		local preview = text:gsub("{(%a+)}", shown)
		if not preview:find("{%a+}") then
			table.insert(items, { name = prompt.name, template = prompt.template, text = text, preview = { text = preview } })
		end
	end

	vim.ui.select(
		items,
		{
			prompt = "Prompt",
			format_item = function (item) return ("%-12s %s"):format(item.name, (item.template:gsub("\n", "\\n"))) end,
			snacks = { preview = "preview", layout = { hidden = {} } }
		},
		function (item)
			if item then send_file(first_mark, last_mark, item.text) end
		end
	)
end

vim.keymap.set({ "n", "x" }, "<leader>aa", function () send_file(line_marks()) end, { desc = "Send to [a]gent" })
vim.keymap.set({ "n", "x" }, "<leader>ap", send_prompt, { desc = "Send [p]rompt to [a]gent" })
vim.keymap.set("n", "<leader>af", function () send_file() end, { desc = "Send [f]ile to [a]gent" })
vim.keymap.set("n", "<leader>as", select_agent, { desc = "[S]elect [a]gent" })

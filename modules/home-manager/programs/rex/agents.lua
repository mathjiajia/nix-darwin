local TERMINAL = "com.superlogical.terminal"
local AGENT_APPS = { ["claude-code"] = true, codex = true, pi = true, opencode = true }

---@param block rex.BlockInfo?
local function agent_in(block)
	if not block or block.creator_name ~= TERMINAL or not block.window_id then return end
	local terminal = block.block_id and rex.block(block.block_id, TERMINAL)
	if not terminal then return end
	local pane = terminal:process()
	local foreground = pane and pane.foreground
	if not foreground then return end
	local status = terminal:program_status()
	for _, record in ipairs(status and status.records or {}) do
		local is_agent = AGENT_APPS[record.effective_app or record.app]
		local runs_in_foreground = record.owner and record.owner.pid == foreground.pid
		if is_agent and runs_in_foreground then
			return {
				block_id = block.block_id,
				title = record.title or record.effective_app or record.app,
				cwd = foreground.cwd,
				label = block.label
			},
				terminal
		end
	end
end

local M = { NONE = "no agent pane in this session" }

function M.list()
	local agents = {}
	for _, block in ipairs(assert(rex.session.list_blocks {}).blocks or {}) do
		local agent = agent_in(block)
		if agent then table.insert(agents, agent) end
	end
	return agents
end

local function relative(path, dir)
	if dir and path:sub(1, #dir + 1) == dir .. "/" then return path:sub(#dir + 2) end
	return path
end

local function mention(file, cwd, first, last)
	local reference = relative(file, cwd)
	if first then
		local lines = (last and last ~= first) and ("#L%d-%d"):format(first, last) or ("#L%d"):format(first)
		reference = reference .. lines
	end
	if reference:find("%s") then reference = '"' .. reference .. '"' end
	return "@" .. reference
end

---@return boolean sent false when the target no longer runs an agent
function M.send(args)
	local target = rex.session.describe_block { block_id = args.to }
	local agent, terminal = agent_in(target and target.block)
	if not agent or not terminal then return false end

	local mentions = {
		file = mention(args.file, agent.cwd),
		this = mention(args.file, agent.cwd, args.line_start, args.line_end)
	}
	local text = (args.text or "{this}"):gsub("{(%a+)}", mentions)
	-- A trailing space keeps the cursor off a mention, so the agent's file completion stays closed.
	if not text:find("%s$") then text = text .. " " end
	assert(terminal:input { parts = { { paste = text } } })
	assert(rex.session.focus_block { block_id = terminal })
	return true
end

-- Neovim's <leader>a keys run these two actions.
rex.action {
	name = "list_agents",
	title = "List Agents",
	category = "Agents",
	run = function ()
		local agents = M.list()
		if #agents == 0 then error(M.NONE, 0) end
		return agents
	end
}

rex.action {
	name = "send_to_agent",
	title = "Send to Agent",
	category = "Agents",
	args = { to = "string", file = "string", line_start = "integer?", line_end = "integer?", text = "string?" },
	run = function (_, args) return { sent = M.send(args) } end
}

return M

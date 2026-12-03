local TERMINAL = "com.superlogical.terminal"
local AGENT_APPS = { ["claude-code"] = true, codex = true, omp = true, opencode = true, pi = true }

---@param block rex.BlockInfo
local function agent_in(block)
	local status = rex.block.call(TERMINAL, "program_status", { block_id = block.block_id })
	local pane = rex.block.call(TERMINAL, "process", { block_id = block.block_id })
	local foreground = pane and pane.foreground
	if not foreground then return end
	for _, record in ipairs(status and status.records or {}) do
		local is_agent = AGENT_APPS[record.effective_app or record.app]
		local runs_in_foreground = record.owner and record.owner.pid == foreground.pid
		if is_agent and runs_in_foreground then
			return {
				block_id = block.block_id,
				title = record.title or record.effective_app or record.app,
				cwd = foreground.cwd,
				label = block.label
			}
		end
	end
end

local function agents_beside(block_id)
	local agents = {}
	for _, block in ipairs(assert(rex.session.list_blocks {}).blocks or {}) do
		local agent = block.creator_name == TERMINAL and block.window_id and block.block_id ~= block_id and agent_in(block)
		if agent then table.insert(agents, agent) end
	end
	if #agents == 0 then error("there is no agent in this session", 0) end
	return agents
end

local function find(agents, block_id)
	for _, agent in ipairs(agents) do
		if agent.block_id == block_id then return agent end
	end
end

local function pick(agents)
	local items = {}
	for i, agent in ipairs(agents) do
		items[i] = { id = agent.block_id, title = agent.title, subtitle = agent.cwd or agent.label, icon = "terminal" }
	end
	local block_id, why = rex.ui.pick { title = "Send to agent", placeholder = "Filter agents", items = items }
	return find(agents, block_id), why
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

local function paste(session_id, block_id, text)
	assert(rex.call("block.event", {
			session_id = session_id,
			block_id = block_id,
			event = { type = "paste", payload = { text = text } }
		}))
end

rex.action {
	name = "agent_pick",
	title = "Pick Agent…",
	description = "Picks one of the session's coding agents, without asking when there is only one",
	category = "Agents",
	run = function (ctx)
		local agents = agents_beside(ctx.block_id)
		local agent, why = agents[1]
		if #agents > 1 then agent, why = pick(agents) end
		if not agent then return { reason = why } end
		return { block_id = agent.block_id, title = agent.title }
	end
}

rex.action {
	name = "agent_send",
	title = "Send to Agent…",
	description = "Pastes text into a coding agent's prompt and focuses the agent; "
		.. "{file} and {this} in the text become @-mentions of the file and of its lines",
	category = "Agents",
	args = { file = "string", line_start = "integer?", line_end = "integer?", text = "string?", to = "string?" },
	run = function (ctx, args)
		local agents = agents_beside(ctx.block_id)
		local agent = find(agents, args.to) or (#agents == 1 and agents[1] or nil)
		local picked = agent == nil
		if not agent then
			local why
			agent, why = pick(agents)
			if not agent then return { sent = false, reason = why } end
		end

		local mentions = {
			file = mention(args.file, agent.cwd),
			this = mention(args.file, agent.cwd, args.line_start, args.line_end)
		}
		local text = (args.text or "{this}"):gsub("{(%a+)}", mentions)
		-- A trailing space keeps the cursor off a mention, so the agent's file completion stays closed.
		if not text:find("%s$") then text = text .. " " end
		paste(ctx.session_id, agent.block_id, text)
		-- Rex focuses this pane as the picker closes, so Neovim focuses the agent afterwards.
		if not picked then assert(rex.session.focus_block { block_id = agent.block_id }) end
		return { sent = true, block_id = agent.block_id, focus_deferred = picked }
	end
}

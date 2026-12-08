-- Neovim's config installs this script. Its <leader>a keys run it with rex do.
-- Without arguments, it lists the session's coding agents.
-- With args.to, it pastes args.text into that agent's prompt and focuses the agent.
-- {file} and {this} in the text become @-mentions of args.file and of its lines.

local TERMINAL = "com.superlogical.terminal"
local AGENT_APPS = { ["claude-code"] = true, codex = true, omp = true, opencode = true, pi = true }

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
			}, terminal
		end
	end
end

local function session_agents()
	local agents = {}
	for _, block in ipairs(assert(rex.session.list_blocks {}).blocks or {}) do
		local agent = agent_in(block)
		if agent then table.insert(agents, agent) end
	end
	if #agents == 0 then error("there is no agent in this session", 0) end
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

local args = rex.args
if not args.to then return session_agents() end

local target = rex.session.describe_block { block_id = args.to }
local agent, terminal = agent_in(target and target.block)
if not agent or not terminal then return { sent = false } end

local mentions = {
	file = mention(args.file, agent.cwd),
	this = mention(args.file, agent.cwd, args.line_start, args.line_end)
}
local text = (args.text or "{this}"):gsub("{(%a+)}", mentions)
-- A trailing space keeps the cursor off a mention, so the agent's file completion stays closed.
if not text:find("%s$") then text = text .. " " end
assert(terminal:input { parts = { { paste = text } } })
assert(rex.session.focus_block { block_id = terminal })
return { sent = true }

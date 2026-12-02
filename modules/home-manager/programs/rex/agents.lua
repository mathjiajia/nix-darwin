-- Neovim calls agent_send to paste an @-mention of a file's lines, and any diagnostics, into a coding agent's prompt.

local TERMINAL = "com.superlogical.terminal"
local AGENT_APPS = { ["claude-code"] = true, codex = true, omp = true, opencode = true, pi = true }

local function agent_in(block_id)
	local status = rex.block.call(TERMINAL, "program_status", { block_id = block_id })
	local pane = rex.block.call(TERMINAL, "process", { block_id = block_id })
	local foreground = pane and pane.foreground
	for _, record in ipairs(status and status.records or {}) do
		if AGENT_APPS[record.effective_app or record.app] and foreground and record.owner and record.owner.pid == foreground.pid then
			return record, foreground
		end
	end
end

local function mention(file, cwd, first, last)
	if cwd and file:sub(1, #cwd + 1) == cwd .. "/" then file = file:sub(#cwd + 2) end
	local reference = file .. "#L" .. first .. (last and last ~= first and "-" .. last or "")
	return "@" .. (reference:find("%s") and '"' .. reference .. '"' or reference) .. " "
end

rex.action {
	name = "agent_send",
	title = "Send to Agent…",
	description = "Pastes an @-mention of a file's lines, then any text, into a coding agent's prompt and focuses the agent",
	category = "Agents",
	args = { file = "string", line_start = "integer", line_end = "integer?", text = "string?", to = "string?" },
	run = function (ctx, args)
		local agents, items = {}, {}
		for _, block in ipairs(assert(rex.session.list_blocks {}).blocks or {}) do
			if block.creator_name == TERMINAL and block.window_id and block.block_id ~= ctx.block_id then
				local record, process = agent_in(block.block_id)
				if record and process then
					agents[block.block_id] = process
					items[#items + 1] = {
						id = block.block_id,
						title = record.title or record.effective_app or record.app,
						subtitle = process.cwd or block.label,
						icon = "terminal"
					}
				end
			end
		end

		local id, picked = args.to, false
		if not agents[id] then
			if #items == 0 then error("there is no agent in this session", 0) end
			if #items == 1 then
				id = items[1].id
			else
				local why
				id, why = rex.ui.pick { title = "Send to agent", placeholder = "Filter agents", items = items }
				if not id then return { sent = false, reason = why } end
				picked = true
			end
		end

		local text = mention(args.file, agents[id].cwd, args.line_start, args.line_end) .. (args.text or "")
		assert(rex.call("block.event", {
			session_id = ctx.session_id,
			block_id = id,
			event = { type = "paste", payload = { text = text } }
		}))
		-- Closing the picker focuses the calling pane, so Neovim focuses the agent after that.
		if not picked then assert(rex.session.focus_block { block_id = id }) end
		return { sent = true, block_id = id, focus_deferred = picked }
	end
}

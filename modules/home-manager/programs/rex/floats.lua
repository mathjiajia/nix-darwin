local agents = require("agents")

local TERMINAL = "com.superlogical.terminal"
local BROWSER = "com.superlogical.fs.browser"

local function process(block_id)
	local block = rex.block(block_id, TERMINAL)
	return block and block:process() or {}
end

local function pane_cwd(block_id)
	local pane = process(block_id)
	return (pane.foreground or {}).cwd or (pane.child or {}).cwd
end

---@return rex.Window?, rex.Layer?
local function location(block_id)
	for _, window in ipairs(assert(rex.session.view {}).windows or {}) do
		for _, layer in ipairs(window.layers or {}) do
			for _, block in ipairs(layer.blocks or {}) do
				if block.block_id == block_id then return window, layer end
			end
		end
	end
end

---@param layer   rex.Layer
---@param matches fun(block: rex.LayerBlock): boolean
local function float_block(layer, matches)
	if layer.kind ~= "floating" then return end
	for _, block in ipairs(layer.blocks or {}) do
		if matches(block) then return block end
	end
end

---@param layer rex.Layer
local function hide(layer)
	assert(rex.session.set_layer_state { layer_id = assert(layer.layer_id), state = "minimized" })
end

---@param layer rex.Layer
local function show(layer)
	assert(rex.session.set_layer_state { layer_id = assert(layer.layer_id), state = "normal", focus = true })
end

local function new_float(window, flavor, label, options)
	assert(rex.session.new_layer {
			window_id = window.window_id,
			bounds = { 0.05, 0.05, 0.9, 0.9 },
			focus = true,
			layout = rex.layout.block { flavor = flavor, label = label, options = options }
		})
end

local function toggle_action(title, matches, open)
	rex.action {
		name = "toggle_" .. title:lower(),
		title = "Toggle " .. title,
		category = "Floats",
		run = function (ctx)
			local window, layer = location(ctx.block_id)
			if not window or not layer then error("this pane is not in a tab", 0) end
			if float_block(layer, matches) then return hide(layer) end
			open(window, pane_cwd(ctx.block_id))
		end
	}
end

local FLOAT = [[
	program=$1
	rex=${REX_BIN_DIR:+$REX_BIN_DIR/}rex
	hide_float() { "$rex" "do" "toggle_$program" -b "$REX_BLOCK"; }
	suspended() { jobs %% >/dev/null 2>&1; }

	set -m # own process group: Rex sees the program, and ctrl+z stops only it
	"$program"
	while suspended; do
		hide_float
		fg >/dev/null
	done
	hide_float # closing a visible float would focus some other pane
]]

local function git_root(dir)
	if not rex.fs.exists(dir) then -- the session is on another machine
		local git = rex.exec.session({ "git", "rev-parse", "--show-toplevel" }, { cwd = dir })
		return git and git.ok and git.output
	end
	while dir do
		if rex.fs.exists(dir .. "/.git") then return dir end
		dir = dir:match("^(.+)/")
	end
end

for _, title in ipairs({ "Lazygit", "Btop" }) do
	local program = title:lower()
	local function is_program(block)
		return block.creator_name == TERMINAL and (block.label or ""):match("^%S+") == program
	end

	toggle_action(title, is_program, function (window, cwd)
		local label = program
		if program == "lazygit" and cwd then
			cwd = git_root(cwd) or cwd
			label = "lazygit " .. cwd
		end
		for _, float in ipairs(window.layers) do
			local block = float_block(float, function (b) return is_program(b) and b.label == label end)
			if block then
				local running = process(block.block_id).foreground
				if running and running.name == program then return show(float) end
				-- A restored shell may share its layer with other panes.
				if #float.blocks == 1 then assert(rex.session.close_layer { layer_id = float.layer_id }) end
			end
		end
		new_float(window, TERMINAL .. ".shell", label, {
			command = { "sh", "-c", FLOAT, "sh", program },
			cwd = cwd
		})
	end)
end

---@param layer rex.Layer
local function files_pane(layer)
	for _, block in ipairs(layer.blocks or {}) do
		if block.flavor == BROWSER and block.label == "files" then return block.block_id end
	end
end

local STATE_DIR = os.getenv("HOME") .. "/.local/state/rex"
local FILE_SOURCES = STATE_DIR .. "/file-sources.json"
local CHECK_SECONDS = 0.5
local MAX_FAILURES = 20

-- Saved to disk because a config reload starts a new Lua state.
---@type table<string, { session_id: string, block_id: string }>
local file_sources = rex.fs.exists(FILE_SOURCES) and rex.json.decode(rex.fs.read(FILE_SOURCES) or "{}") or {}

local function save_file_sources()
	rex.fs.mkdir(STATE_DIR)
	local saved, err = rex.fs.write(FILE_SOURCES, assert(rex.json.encode(file_sources)))
	if not saved then rex.log("warn", "Could not save the file browser's shell: " .. tostring(err)) end
end

local function source_terminal(files)
	local source = file_sources[files]
	return source and rex.block(source.block_id, { session = source.session_id, type = TERMINAL })
end

local shells = { fish = true, zsh = true, bash = true, sh = true }

local function foreground_shell(pane)
	local fg = pane and pane.foreground
	if fg and shells[fg.name] and fg.cwd then return fg end
end

local function block_ids(session_id)
	local listed = rex.session.list_blocks { session_id = session_id }
	if not listed then return end
	local ids = {}
	for _, block in ipairs(listed.blocks or {}) do
		ids[block.block_id] = true
	end
	return ids
end

-- Rex 1.1 preview ignores rex.on in init.lua. Check only while both panes exist.
local function follow_shell(files)
	local source = file_sources[files]
	local failures = 0
	local cwd

	local function check()
		local open = block_ids(source.session_id)
		failures = open and 0 or failures + 1
		local closed = open and not (open[files] and open[source.block_id])
		if closed or failures == MAX_FAILURES then
			file_sources[files] = nil
			return save_file_sources()
		end

		local terminal = open and source_terminal(files)
		local pane = terminal and terminal:process()
		cwd = cwd or (pane and pane.foreground and pane.foreground.cwd)
		-- Leave manual navigation alone until the shell changes directory.
		local shell = foreground_shell(pane)
		if shell and shell.cwd ~= cwd then
			local browser = rex.block(files, { session = source.session_id })
			if browser and browser:go_to { path = shell.cwd } then cwd = shell.cwd end
		end
		rex.after(CHECK_SECONDS, check)
	end
	check()
end

rex.after(0, function ()
	local saved = {}
	for files in pairs(file_sources) do
		table.insert(saved, files)
	end
	for _, files in ipairs(saved) do
		follow_shell(files)
	end
end)

---@param window rex.Window
local function tiled_layer(window)
	for _, layer in ipairs(window.layers or {}) do
		if layer.kind ~= "floating" then return layer end
	end
end

rex.action {
	name = "toggle_files",
	title = "Toggle Files",
	category = "File Browser",
	run = function (ctx)
		local window, layer = location(ctx.block_id)
		if not window or not layer then error("this pane is not in a tab", 0) end
		local tiled = tiled_layer(window)
		if not tiled or not tiled.layout then error("this tab has no tiled pane", 0) end
		local files = files_pane(tiled)
		if files then
			assert(assert(rex.block(files)):close())
			return
		end

		local source = ctx.block_id
		if layer.kind == "floating" then
			hide(layer)
			source = assert(location(ctx.block_id)).focused_block_id -- hiding the float focused it
		end

		-- Split the entire tab so the browser stays full height on the right.
		local split = assert(rex.session.new_split {
				anchor_id = tiled.layout.block_id or assert(tiled.layout.split).split_id,
				direction = "horizontal",
				side = "after",
				ratio = 0.7,
				focus = true,
				layout = rex.layout.block { flavor = BROWSER, label = "files", options = { working_dir = pane_cwd(source) } }
			})
		if not source or not process(source).child then return end
		local browser = assert(rex.block(assert(split.block_ids)[1]))
		file_sources[browser.id] = { session_id = browser.session_id, block_id = source }
		save_file_sources()
		follow_shell(browser.id)
	end
}

local NVIM_REMOTE_EXPR = [[
	tui=$(pgrep -g "$1" -x nvim | head -n 1) # Yazi and lazygit run Neovim in their own process group
	[ -n "$tui" ] || exit 3
	server=$(pgrep -P "$tui" -x nvim | head -n 1)
	for socket in "${TMPDIR:-/tmp}"/nvim."$(id -un)"/*/nvim."${server:-$tui}".0; do
		if [ -S "$socket" ]; then exec nvim --server "$socket" --remote-expr "$2"; fi
	done
	echo "Neovim $tui has no server socket" >&2
	exit 1
]]

local function vim_string(s)
	return "'" .. s:gsub("'", "''") .. "'"
end

---@return boolean opened false without a Neovim in the pane's foreground
local function open_in(block_id, files, line)
	local foreground = process(block_id).foreground
	if not foreground then return false end
	local quoted = {}
	for i, file in ipairs(files) do
		quoted[i] = vim_string(file)
	end
	local drop = "drop" .. (line and (" +%d"):format(line) or "")
	local expr = ("execute(%s .. ' ' .. join(map([%s], 'fnameescape(v:val)')))"):format(
		vim_string(drop), table.concat(quoted, ", ")
	)
	local command = { "sh", "-c", NVIM_REMOTE_EXPR, "nvim-remote", tostring(foreground.pid), expr }
	local sent = assert(rex.exec.session(command, { timeout = 3 }))
	if sent.code == 3 then return false end
	if not sent.ok then error("Neovim did not open the files: " .. sent.output, 0) end
	return true
end

local function split_nvim(anchor, cwd, files, line)
	local command = { "nvim" }
	if line then table.insert(command, ("+%d"):format(line)) end
	table.insert(command, "--")
	for _, file in ipairs(files) do
		table.insert(command, file)
	end
	assert(rex.session.new_split {
			anchor_id = anchor,
			direction = "horizontal",
			side = "after",
			focus = true,
			layout = rex.layout.block {
				flavor = TERMINAL .. ".shell",
				options = { command = command, cwd = cwd or files[1]:match("^(/.*)/[^/]*$") }
			}
		})
end

rex.action {
	name = "float_edit",
	title = "Edit in Neovim under Float",
	category = "Floats",
	description = "Hides the float, then opens files in the Neovim of the pane that opened it, or in a new Neovim pane, and focuses Neovim. Outside a float, it fails and changes nothing.",
	args = { files = "array", line = "integer?" },
	run = function (ctx, args)
		if #args.files == 0 then error("there are no files to open", 0) end
		local _, layer = location(ctx.block_id)
		if not layer or layer.kind ~= "floating" then error("not in a float", 0) end
		hide(layer)

		local ok, err = pcall(function ()
			local pane_under = assert(location(ctx.block_id)).focused_block_id -- hiding the float focused it
			if pane_under and open_in(pane_under, args.files, args.line) then
				assert(rex.session.focus_block { block_id = pane_under })
			else
				local cwd = pane_cwd(ctx.block_id) or (pane_under and pane_cwd(pane_under))
				split_nvim(pane_under, cwd, args.files, args.line)
			end
		end)
		if not ok then
			show(layer)
			error(err, 0)
		end
		return true
	end
}

local function browser_selection(block_id)
	local browser = block_id and rex.block(block_id, "com.superlogical.fs")
	return browser and browser:selected()
end

local function selected_path(block_id)
	local selected = browser_selection(block_id)
	local item = selected and selected.items and selected.items[1]
	return item and item.path
end

-- While filtering or renaming, the last line is a text prompt and keys are input.
-- The browser's shortcuts method lists the same keys in both states.
local function accepts_shortcuts(block_id)
	local browser = rex.block(block_id)
	local screen = browser and browser:format { trim = true }
	local footer = screen and screen.content:match("([^\n]*)\n*$") or ""
	return footer:match("^enter open") or footer:match("^Sent to clipboard:")
end

local function bind_in_browser(key, run)
	rex.bind(key, function (ctx)
		local path = selected_path(ctx.block_id)
		if not path or not accepts_shortcuts(ctx.block_id) then return false end
		run(ctx, path)
		return true
	end)
end

rex.action {
	name = "go_to_folder",
	title = "Go to",
	category = "File Browser",
	args = { path = "string" },
	run = function (ctx, args)
		assert(rex.block.call("com.superlogical.fs", "go_to", { block_id = ctx.block_id, path = args.path }))
	end
}

-- The folder keys match Yazi's g prefix. The browser uses g itself, so the prefix here is z.
local GO_TO = {
	{ "d", "~/Downloads" }, { "c", "~/.config" }, { "n", "~/.config/nix-darwin" }, { "a", "~/Documents/AIGC" },
	{ "p", "~/Documents/Projects" }, { "r", "~/Documents/Review" }, { "t", "~/Documents/Talks" },
	{ "b", "~/Library/Mobile Documents/com~apple~CloudDocs/Books" }
}

rex.mode("goto", { exclusive = true })
for i = #GO_TO, 1, -1 do -- Rex's key hints list the newest binding first
	local key, path = unpack(GO_TO[i])
	rex.bind("goto/" .. key, "go_to_folder", { path = path })
end

rex.bind("z", function (ctx)
	if not browser_selection(ctx.block_id) or not accepts_shortcuts(ctx.block_id) then return false end
	assert(rex.client.perform { action = "client.mode.enter", args = { name = "goto", once = true } })
	return true
end)

local function shell_path(path, shell)
	-- Process cwd is physical. Resolve the parent but keep a selected symlink's name.
	local parent, name = path:match("^(.+)/([^/]+)$")
	if parent then path = (rex.fs.realpath(parent) or parent) .. "/" .. name end
	local dir = shell.cwd:gsub("/$", "")
	local up = ""
	while path:sub(1, #dir + 1) ~= dir .. "/" do
		if path == dir then return up .. "." end
		dir = dir:match("^(.*)/")
		up = up .. "../"
	end
	local relative = up .. path:sub(#dir + 2)
	if relative:sub(1, 1) == "-" then relative = "./" .. relative end
	if relative:match("^[%w_./+-]+$") then return relative end
	-- Fish treats backslashes before another backslash or quote specially inside single quotes.
	if shell.name == "fish" then relative = relative:gsub("\\", "\\\\") end
	return "'" .. relative:gsub("'", "'\\''") .. "'"
end

bind_in_browser("i", function (ctx, path)
	local source = source_terminal(ctx.block_id)
	if not source then return rex.log("warn", "This file browser was not opened from a shell") end
	local shell = foreground_shell(source:process())
	if not shell then return rex.log("warn", "The file browser needs a shell at its prompt") end
	if path:find("%c") then return rex.log("warn", "Cannot paste a path containing control characters") end
	assert(source:input { parts = { { paste = shell_path(path, shell) .. " " } } })
	assert(rex.session.focus_block { block_id = source.id })
end)

bind_in_browser("o", function (ctx, path)
	local _, layer = location(ctx.block_id)
	if layer and layer.kind == "floating" then
		return assert(rex.invoke("float_edit", { files = { path } }))
	end

	local anchor = ctx.block_id
	if layer and files_pane(layer) == ctx.block_id then
		-- Reuse or split the pane to the left, leaving the browser at its current width.
		assert(rex.session.focus_direction { direction = "left" })
		anchor = assert(location(ctx.block_id)).focused_block_id or ctx.block_id
		if open_in(anchor, { path }) then return end
	end
	split_nvim(anchor, nil, { path })
end)

rex.action {
	name = "send_selected_file",
	title = "Send Selected File to Agent",
	category = "Agents",
	args = { path = "string?" },
	run = function (ctx, args)
		local path = args.path or selected_path(ctx.block_id)
		if not path then error("select a file in the file browser first", 0) end

		local found = agents.list()
		if #found == 0 then error(agents.NONE, 0) end
		local to = found[1].block_id
		if #found > 1 then
			local items = {}
			for i, agent in ipairs(found) do
				items[i] = { id = agent.block_id, title = agent.title, subtitle = agent.cwd or agent.label, icon = "terminal" }
			end
			local picked, reason, detail = rex.ui.pick { title = "Send to agent", items = items }
			if not picked then
				if reason == "cancelled" then return end
				error("could not ask for an agent: " .. (detail or reason), 0)
			end
			to = picked
		end

		if not agents.send { to = to, file = path } then error("the agent closed before the file reached it", 0) end
		local _, layer = location(ctx.block_id)
		local _, agent_layer = location(to)
		local shared = layer and agent_layer and layer.layer_id == agent_layer.layer_id
		if layer and layer.kind == "floating" and not shared then hide(layer) end
		return true
	end
}

local REX_CLI = os.getenv("HOME")
	.. "/Library/Application Support/com.superlogical.rex/RexServer/Versions/Current/Rex Server.app/Contents/MacOS/rex"

bind_in_browser("a", function (ctx, path)
	local count = #agents.list()
	if count == 0 then
		rex.log("warn", agents.NONE)
	elseif count == 1 then
		assert(rex.invoke("send_selected_file", { path = path }))
	else
		-- Rex shows prompts only for actions it starts itself, not for a function bound to a key.
		local command = { REX_CLI, "-C", ctx.client_id, "do", "send_selected_file", "-b", ctx.block_id, "path=" .. path }
		assert(rex.exec.start(command, { detach = true }))
	end
end)

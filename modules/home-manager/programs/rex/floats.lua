local TERMINAL = "com.superlogical.terminal"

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

---@param layer rex.Layer
local function float_block(layer)
	return layer.kind == "floating" and layer.blocks and layer.blocks[1] or nil
end

---@param layer rex.Layer
local function hide(layer)
	assert(rex.session.set_layer_state { layer_id = assert(layer.layer_id), state = "minimized" })
end

---@param layer rex.Layer
local function show(layer)
	assert(rex.session.set_layer_state { layer_id = assert(layer.layer_id), state = "normal", focus = true })
end

---@param layer rex.Layer
local function close(layer)
	assert(rex.session.close_layer { layer_id = assert(layer.layer_id) })
end

local function repository_root(dir)
	local git = rex.exec.session({ "git", "rev-parse", "--show-toplevel" }, { cwd = dir })
	return git and git.ok and git.output or nil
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

for _, title in ipairs({ "Lazygit", "Yazi", "Btop" }) do
	local program = title:lower()
	rex.action {
		name = "toggle_" .. program,
		title = "Toggle " .. title,
		category = "Floats",
		run = function (ctx)
			local window, layer = location(ctx.block_id)
			if not window then error("this pane is not in a tab", 0) end
			local current = layer and float_block(layer)
			if layer and current and (current.label or ""):match("^%S+") == program then return hide(layer) end

			local cwd = pane_cwd(ctx.block_id)
			local label = program
			if program == "lazygit" and cwd then
				cwd = repository_root(cwd) or cwd
				label = "lazygit " .. cwd
			end
			for _, float in ipairs(window.layers or {}) do
				local block = float_block(float)
				if block and block.label == label then
					local running = process(block.block_id).foreground
					if running and running.name == program then return show(float) end
					close(float) -- restored by Rex after a restart, with a shell instead of the program
				end
			end
			assert(rex.session.new_layer {
					window_id = window.window_id,
					bounds = { 0.05, 0.05, 0.9, 0.9 },
					focus = true,
					layout = rex.layout.block {
						flavor = TERMINAL .. ".shell",
						label = label,
						options = { command = { "sh", "-c", FLOAT, "sh", program }, cwd = cwd }
					}
				})
		end
	}
end

local BROWSER = "com.superlogical.fs.browser"

rex.action {
	name = "toggle_files",
	title = "Toggle Files",
	category = "Floats",
	run = function (ctx)
		local window, layer = location(ctx.block_id)
		if not window then error("this pane is not in a tab", 0) end
		local current = layer and float_block(layer)
		if layer and current and current.flavor == BROWSER then return hide(layer) end

		for _, float in ipairs(window.layers or {}) do
			local block = float_block(float)
			if block and block.flavor == BROWSER then return show(float) end
		end
		assert(rex.session.new_layer {
				window_id = window.window_id,
				bounds = { 0.05, 0.05, 0.9, 0.9 },
				focus = true,
				layout = rex.layout.block {
					flavor = BROWSER,
					label = "files",
					options = { working_dir = pane_cwd(ctx.block_id) }
				}
			})
	end
}

local NVIM_REMOTE_EXPR = [[
	tui=$1 nvim=$2 expr=$3
	server=$(pgrep -P "$tui" -x nvim | head -n 1)
	for socket in "${TMPDIR:-/tmp}"/nvim."$(id -un)"/*/nvim."${server:-$tui}".0; do
		if [ -S "$socket" ]; then exec "$nvim" --server "$socket" --remote-expr "$expr"; fi
	done
	echo "Neovim $tui has no server socket" >&2
	exit 1
]]

local function vim_string(s)
	return "'" .. s:gsub("'", "''") .. "'"
end

---@param nvim rex.ProcessInfo
local function open_in(nvim, files, line)
	local quoted = {}
	for i, file in ipairs(files) do
		quoted[i] = vim_string(file)
	end
	local drop = "drop" .. (line and (" +%d"):format(line) or "")
	local expr = ("execute(%s .. ' ' .. join(map([%s], 'fnameescape(v:val)')))"):format(
		vim_string(drop), table.concat(quoted, ", ")
	)
	local sent, err = rex.exec.session({
		"sh",
		"-c",
		NVIM_REMOTE_EXPR,
		"nvim-remote",
		tostring(nvim.pid),
		nvim.path or "nvim",
		expr
	}, { timeout = 3 })
	if sent and sent.ok then return true end
	return false, "Neovim did not open the files: " .. (sent and sent.output or err or "it did not start")
end

local function nvim_command(files, line)
	local command = { "nvim" }
	if line then table.insert(command, ("+%d"):format(line)) end
	table.insert(command, "--")
	for _, file in ipairs(files) do
		table.insert(command, file)
	end
	return command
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
		if not (layer and float_block(layer)) then error("not in a float", 0) end
		hide(layer)
		local function fail(message)
			show(layer)
			error(message, 0)
		end

		local window = location(ctx.block_id)
		local pane_under = window and window.focused_block_id -- hiding the float focused it
		local nvim = pane_under and process(pane_under).foreground
		if pane_under and nvim and nvim.name == "nvim" then
			local opened, err = open_in(nvim, args.files, args.line)
			if not opened then return fail(err) end
			assert(rex.session.focus_block { block_id = pane_under })
			return { opened = true, block_id = pane_under }
		end

		local split, err = rex.session.new_split {
			anchor_id = pane_under,
			direction = "horizontal",
			side = "after",
			focus = true,
			layout = rex.layout.block {
				flavor = TERMINAL .. ".shell",
				options = { command = nvim_command(args.files, args.line), cwd = pane_cwd(ctx.block_id) }
			}
		}
		if not split then return fail("Neovim did not start: " .. tostring(err)) end
		return { opened = true, block_id = split.block_ids and split.block_ids[1] }
	end
}

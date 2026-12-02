local TERMINAL = "com.superlogical.terminal"

local function pane_cwd(block_id)
	local pane = rex.block.call(TERMINAL, "process", { block_id = block_id }) or {}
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

local function float_block(layer)
	return layer and layer.kind == "floating" and layer.blocks and layer.blocks[1] or nil
end

-- Each shortcut shows or hides its program's float in the current tab, with one
-- lazygit float per repository. Closing a float focuses some other pane, so when
-- the program exits, the float hides itself first, which focuses the pane used
-- before it. set -m gives the program its own process group, so Rex reports the
-- program, not sh, as the float's foreground process.
for _, title in ipairs({ "Lazygit", "Yazi", "Btop" }) do
	local program = title:lower()
	local name = "toggle_" .. program
	local script = "set -m; " .. program .. '; "${REX_BIN_DIR:+$REX_BIN_DIR/}rex" do ' .. name .. ' -b "$REX_BLOCK"'
	rex.action {
		name = name,
		title = "Toggle " .. title,
		category = "Floats",
		run = function (ctx)
			local window, layer = location(ctx.block_id)
			if not window then error("this pane is not in a tab", 0) end
			local here = float_block(layer)
			if layer and here and (here.label or ""):match("^%S+") == program then
				assert(rex.session.set_layer_state { layer_id = assert(layer.layer_id), state = "minimized" })
				return
			end

			local cwd, label = pane_cwd(ctx.block_id), program
			if program == "lazygit" and cwd then
				local root = rex.exec({ "git", "-C", cwd, "rev-parse", "--show-toplevel" })
				if root and root.ok then cwd = root.stdout:gsub("\n$", "") end
				label = "lazygit " .. cwd
			end
			for _, float in ipairs(window.layers or {}) do
				local block = float_block(float)
				if block and block.label == label then
					local pane = rex.block.call(TERMINAL, "process", { block_id = block.block_id })
					if pane and pane.foreground and pane.foreground.name == program then
						assert(rex.session.set_layer_state { layer_id = assert(float.layer_id), state = "normal", focus = true })
						return
					end
					-- After a restart, Rex restores the float with a shell in place of the program.
					assert(rex.session.close_layer { layer_id = assert(float.layer_id) })
				end
			end
			assert(rex.session.new_layer {
				window_id = window.window_id,
				bounds = { 0.05, 0.05, 0.9, 0.9 },
				focus = true,
				layout = rex.layout.block {
					flavor = TERMINAL .. ".shell",
					label = label,
					options = { command = { "sh", "-c", script }, cwd = cwd }
				}
			})
		end
	}
end

-- Neovim runs as two processes. Rex reports the TUI as the foreground process,
-- and its child, the server, owns the socket at Neovim's default address.
local NVIM_REMOTE = [[
	server=$(pgrep -P "$1" -x nvim | head -n 1)
	for socket in "${TMPDIR:-/tmp}"/nvim."$(id -un)"/*/nvim."${server:-$1}".0; do
		if [ -S "$socket" ]; then exec "$2" --server "$socket" --remote-expr "$3"; fi
	done
	echo "Neovim $1 has no server socket" >&2
	exit 1
]]

local function vim_string(s)
	return "'" .. s:gsub("'", "''") .. "'"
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
		local layer_id = layer and layer.kind == "floating" and layer.layer_id
		if not layer_id then error("not in a float", 0) end
		-- Hiding the float gives the focus back to the pane that opened it.
		assert(rex.session.set_layer_state { layer_id = layer_id, state = "minimized" })
		local function fail(message)
			rex.session.set_layer_state { layer_id = layer_id, state = "normal", focus = true }
			error(message, 0)
		end
		local window = location(ctx.block_id)
		local under = window and window.focused_block_id
		local pane = under and rex.block.call(TERMINAL, "process", { block_id = under })
		local nvim = pane and pane.foreground

		if under and nvim and nvim.name == "nvim" then
			-- :drop goes to a window that already shows the file.
			local files = {}
			for i, file in ipairs(args.files) do
				files[i] = vim_string(file)
			end
			local command = "drop" .. (args.line and (" +%d"):format(args.line) or "")
			local expr = ("execute(%s .. ' ' .. join(map([%s], 'fnameescape(v:val)')))")
				:format(vim_string(command), table.concat(files, ", "))
			local sent = rex.exec({ "sh", "-c", NVIM_REMOTE, "float_edit", tostring(nvim.pid), nvim.path or "nvim", expr }, {
				timeout = 3
			})
			if not (sent and sent.ok) then
				return fail("Neovim did not open the files: " .. (sent and sent.stderr:gsub("%s+$", "") or "it did not start"))
			end
			assert(rex.session.focus_block { block_id = under })
			return { opened = true, block_id = under }
		end

		local command = { "nvim" }
		if args.line then command[#command + 1] = ("+%d"):format(args.line) end
		command[#command + 1] = "--"
		for _, file in ipairs(args.files) do
			command[#command + 1] = file
		end
		local result, err = rex.session.new_split {
			anchor_id = under,
			direction = "horizontal",
			side = "after",
			focus = true,
			layout = rex.layout.block {
				flavor = TERMINAL .. ".shell",
				options = { command = command, cwd = pane_cwd(ctx.block_id) }
			}
		}
		if not result then return fail("Neovim did not start: " .. tostring(err)) end
		return { opened = true, block_id = result.block_ids and result.block_ids[1] }
	end
}

local TERMINAL = "com.superlogical.terminal"

local function pane_cwd(block_id)
	local pane = rex.block.call(TERMINAL, "process", { block_id = block_id }) or {}
	return (pane.foreground or {}).cwd or (pane.child or {}).cwd
end

-- Rex focuses another pane when a float closes, so once the program exits,
-- the float focuses the pane it was opened from.
for _, title in ipairs({ "Lazygit", "Yazi", "Btop" }) do
	local program = title:lower()
	rex.action {
		name = "float_" .. program,
		title = "Open " .. title .. " in a Float",
		category = "Floats",
		run = function (ctx)
			assert(rex.session.new_layer {
				bounds = { 0.05, 0.05, 0.9, 0.9 },
				focus = true,
				layout = rex.layout.block {
					flavor = TERMINAL .. ".shell",
					label = program,
					options = {
						command = { "sh", "-c", program .. '; "${REX_BIN_DIR:+$REX_BIN_DIR/}rex" focus "$1"', program, ctx.block_id },
						cwd = pane_cwd(ctx.block_id)
					}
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

rex.action {
	name = "float_edit",
	title = "Edit in Neovim under Float",
	category = "Floats",
	description = "Opens files in the Neovim of the pane that opened the float, or in a new Neovim pane, focuses Neovim, and closes the float. Outside a float, it fails and changes nothing.",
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

		local opened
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
			opened = under
		else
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
			opened = result.block_ids and result.block_ids[1]
		end

		-- This also ends the program in the float, which called this action.
		assert(rex.session.close_layer { layer_id = layer_id })
		return { opened = true, block_id = opened }
	end
}

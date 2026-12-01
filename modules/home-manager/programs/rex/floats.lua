local TERMINAL = "com.superlogical.terminal"
local HOME = os.getenv("HOME")

local function find(items, key, value)
	for _, item in ipairs(items or {}) do
		if item[key] == value then return item end
	end
end

-- A CLI action can target a pane in a background tab.
local function location(block_id)
	local view = assert(rex.session.view {})
	for _, window in ipairs(view.windows or {}) do
		for _, layer in ipairs(window.layers or {}) do
			if find(layer.blocks, "block_id", block_id) then return window, layer end
		end
	end
	local active = find(view.windows, "window_id", view.active_window_id)
	assert(active, "there is no tab to float in")
	return active
end

local function pane_cwd(block_id)
	local pane = rex.block.call(TERMINAL, "process", { block_id = block_id }) or {}
	return (pane.foreground or {}).cwd or (pane.child or {}).cwd
end

local function lazygit_location(cwd)
	if not cwd then return nil, "lazygit" end
	local root = rex.exec({ "git", "-C", cwd, "rev-parse", "--show-toplevel" })
	if root and root.ok then
		cwd = root.stdout:sub(1, -2)
	else
		-- Inside .git, Git can still identify the repository through a symlink.
		local admin = rex.exec({ "git", "-C", cwd, "rev-parse", "--absolute-git-dir" })
		if admin and admin.ok then
			local git_dir = admin.stdout:sub(1, -2)
			local parent = (git_dir .. "/"):match("^(.*)/%.git/")
			if parent then cwd = parent ~= "" and parent or "/" end
		end
	end
	local path = cwd
	if cwd == HOME or cwd:sub(1, #HOME + 1) == HOME .. "/" then
		path = "~" .. cwd:sub(#HOME + 1)
	end
	return cwd, "lazygit " .. path
end

local function toggle_layer(window, layer)
	local focused = find(layer.blocks, "block_id", window.focused_block_id)
	local result = assert(rex.session.set_layer_state {
			layer_id = layer.layer_id,
			state = focused and "minimized" or "normal",
			focus = not focused
		})
	return result
end

-- After a restart, Rex restores a float's label but not its command.
---@return boolean
local function close_restored(window, name, program)
	local closed = false
	for _, layer in ipairs(window.layers or {}) do
		for _, block in ipairs(layer.kind == "floating" and layer.blocks or {}) do
			if (block.label or ""):match("^[^ ]+") == name then
				local pane = rex.block.call(TERMINAL, "process", { block_id = block.block_id })
				if pane and pane.child and pane.child.name ~= program then
					assert(rex.session.close_layer { layer_id = layer.layer_id })
					closed = true
					break
				end
			end
		end
	end
	return closed
end

local function register_float(title, command)
	local name = title:lower()
	command = command or { name }
	rex.action {
		name = "toggle_" .. name,
		title = "Toggle " .. title,
		category = "Floats",
		args = { cwd = "string?" },
		run = function (ctx, args)
			local window, origin = location(ctx.block_id)
			if close_restored(window, name, command[1]) then
				window, origin = location(ctx.block_id)
			end
			-- Pressed inside a float, the shortcut toggles that float, even if its cwd changed.
			if origin and origin.kind == "floating" then
				for _, block in ipairs(origin.blocks) do
					if (block.label or ""):match("^[^ ]+") == name then return toggle_layer(window, origin) end
				end
			end
			local source = origin and ctx.block_id or window.focused_block_id
			local cwd, label = args.cwd, name
			if name == "lazygit" then
				cwd, label = lazygit_location(cwd or pane_cwd(source))
			end
			for _, layer in ipairs(window.layers or {}) do
				if layer.kind == "floating" and find(layer.blocks, "label", label) then
					return toggle_layer(window, layer)
				end
			end
			local result = assert(rex.session.new_layer {
					window_id = window.window_id,
					bounds = { 0.05, 0.05, 0.9, 0.9 },
					focus = true,
					layout = rex.layout.block {
						flavor = TERMINAL .. ".shell",
						label = label,
						options = { command = command, cwd = cwd or pane_cwd(source) }
					}
				})
			return result
		end
	}
end

register_float("Lazygit")
register_float("Yazi", {
	"bash",
	"-c",
	[[
		tmp=$(mktemp -t yazi-cwd.XXXXXX) || exit
		trap 'rm -f "$tmp"' EXIT

		yazi --cwd-file="$tmp"
		IFS= read -r -d '' dir < "$tmp"
		if [ -n "$dir" ]; then
			"${REX_BIN_DIR:+$REX_BIN_DIR/}rex" do float_cd -b "$REX_BLOCK" "dir=$dir"
		fi
	]]
})
register_float("Btop")

rex.action {
	name = "float_cd",
	title = "Change Directory under Float",
	category = "Floats",
	description = "Hides an exiting float and passes the directory to the fish shell below it.",
	args = { dir = "string" },
	run = function (ctx, args)
		local window, layer = location(ctx.block_id)
		if not layer or layer.kind ~= "floating" then return { changed = false } end
		if layer.state ~= "minimized" then
			assert(rex.session.set_layer_state { layer_id = layer.layer_id, state = "minimized" })
			window = location(ctx.block_id)
		end
		local under = window.focused_block_id
		if not under or under == ctx.block_id then return { changed = false } end
		local pane = rex.block.call(TERMINAL, "process", { block_id = under })
		local shell = pane and pane.foreground
		if not shell or shell.name ~= "fish" or shell.cwd == args.dir then return { changed = false } end

		-- Write the whole path to the file before signaling the fish handler in default.nix.
		local sent = assert(rex.exec({
				"sh",
				"-ec",
				[[
					file=$1/float-cd.$2
					mkdir -p "$1"
					tmp=$(mktemp "$file.XXXXXX")
					trap 'rm -f "$tmp"' EXIT

					printf %s "$3" > "$tmp"
					mv -f "$tmp" "$file"
					kill -WINCH "$2" || {
						rm -f "$file"
						exit 1
					}
				]],
				"float_cd",
				HOME .. "/.cache/rex",
				tostring(shell.pid),
				args.dir
			}))
		assert(sent.ok, sent.stderr)
		return { changed = true, block_id = under }
	end
}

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
	description = "Hides the float and opens files in the Neovim of the pane that opened it, or in a new Neovim pane, then focuses Neovim. Outside a float, it fails and changes nothing.",
	args = { files = "array", line = "integer?" },
	run = function (ctx, args)
		if #args.files == 0 then error("there are no files to open", 0) end
		local _, layer = location(ctx.block_id)
		if not (layer and layer.kind == "floating") then error("not in a float", 0) end
		if layer.state ~= "minimized" then
			assert(rex.session.set_layer_state { layer_id = layer.layer_id, state = "minimized" })
		end
		local function fail(message)
			rex.session.set_layer_state { layer_id = layer.layer_id, state = "normal", focus = true }
			error(message, 0)
		end

		-- Hiding the float gives the focus back to the pane that opened it.
		local under = location(ctx.block_id).focused_block_id
		local pane = under and rex.block.call(TERMINAL, "process", { block_id = under })
		local nvim = pane and pane.foreground
		if not (nvim and nvim.name == "nvim") then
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
			if not result then fail("Neovim did not start: " .. tostring(err)) end
			return { opened = true, block_id = result.block_ids[1] }
		end

		-- :drop goes to a window that already shows the file.
		local files = {}
		for i, file in ipairs(args.files) do
			files[i] = vim_string(file)
		end
		local command = "drop" .. (args.line and (" +%d"):format(args.line) or "")
		local expr = ("execute(%s .. ' ' .. join(map([%s], 'fnameescape(v:val)')))")
			:format(vim_string(command), table.concat(files, ", "))
		local opened = rex.exec({ "sh", "-c", NVIM_REMOTE, "float_edit", tostring(nvim.pid), nvim.path or "nvim", expr }, {
			timeout = 3
		})
		if not (opened and opened.ok) then
			fail("Neovim did not open the files: " .. (opened and opened.stderr:gsub("%s+$", "") or "it did not start"))
		end
		assert(rex.session.focus_block { block_id = under })
		return { opened = true, block_id = under }
	end
}

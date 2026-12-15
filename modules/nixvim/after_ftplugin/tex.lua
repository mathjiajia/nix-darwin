local api = vim.api
local buf = api.nvim_get_current_buf()
local win = api.nvim_get_current_win()

vim.schedule(function ()
	if not api.nvim_win_is_valid(win) or api.nvim_win_get_buf(win) ~= buf then return end
	vim.wo[win][0].spell = true
end)

local function with_environment(callback)
	local client = vim.lsp.get_clients({ bufnr = buf, name = "texlab" })[1]
	if not client then
		return vim.notify("Texlab is not attached", vim.log.levels.WARN)
	end

	local tick = api.nvim_buf_get_changedtick(buf)
	local params = vim.lsp.util.make_position_params(0, client.offset_encoding)
	local request = { title = "Find TeX environments", command = "texlab.findEnvironments", arguments = { params } }

	client:exec_cmd(request, { bufnr = buf }, function (err, envs)
		if api.nvim_get_current_buf() ~= buf or api.nvim_buf_get_changedtick(buf) ~= tick then return end
		if err then return vim.notify(err.message, vim.log.levels.ERROR) end

		local env = envs and envs[#envs]
		if not env then return vim.notify("No environment found", vim.log.levels.WARN) end
		callback(env.name.text, client, params)
	end)
end

local function close_env()
	local cursor = api.nvim_win_get_cursor(0)
	with_environment(function (name)
		if vim.fn.mode() ~= "i" or not vim.deep_equal(cursor, api.nvim_win_get_cursor(0)) then return end
		api.nvim_paste(("\\end{%s}"):format(name), false, -1)
	end)
end

local function toggle_star()
	with_environment(function (name, client, params)
		params.newName = name:sub(-1) == "*" and name:sub(1, -2) or name .. "*"
		client:exec_cmd({
			title = "Change TeX environment",
			command = "texlab.changeEnvironment",
			arguments = { params }
		}, { bufnr = buf })
	end)
end

local function map(mode, lhs, rhs, desc)
	vim.keymap.set(mode, lhs, rhs, { buffer = buf, desc = desc })
end

map("i", "<C-l>", "<C-g>u<Esc>[s1z=`]a<C-g>u", "Correct previous misspelling")
map("i", ";]", close_env, "Close current TeX environment")
map("n", "<leader>ll", "<Cmd>LspTexlabBuild<CR>", "Build TeX document")
map("n", "<leader>lv", "<Cmd>LspTexlabForward<CR>", "Show current TeX line in PDF")
map("n", "<leader>lk", "<Cmd>LspTexlabCancelBuild<CR>", "Cancel TeX build")
map("n", "cse", "<Cmd>LspTexlabChangeEnvironment<CR>", "Change surrounding environment")
map("n", "tss", toggle_star, "Toggle star on surrounding environment")

local function ask_command()
	local command = require("nvim-surround.config").get_input("Enter a command: ")
	return command ~= "" and command or nil
end

require("nvim-surround").buffer_setup({
	surrounds = {
		["'"] = {
			add = { "`", "'" },
			find = "`.-'",
			delete = "^(`)().-(')()$"
		},
		['"'] = {
			add = { "``", "''" },
			find = "``.-''",
			delete = "^(``)().-('')()$"
		},
		c = {
			add = function ()
				local command = ask_command()
				return command and { { "\\" .. command .. "{" }, { "}" } }
			end,
			find = "\\%a+%b{}",
			delete = "^(\\%a+{)().-(})()$",
			change = {
				target = "^\\(%a+)(){.-}()()$",
				replacement = function ()
					local command = ask_command()
					return command and { { command }, { "" } }
				end
			}
		},
		["$"] = {
			add = { "\\(", "\\)" },
			find = "\\%(.-\\%)",
			delete = "^(\\%()().-(\\%))()$",
			change = {
				target = "^\\(%()().-(\\%))()$",
				replacement = function ()
					return { { "[", "\t" }, { "", "\\]" } }
				end
			}
		}
	}
})

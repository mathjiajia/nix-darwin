-- vim.wo[0][0].conceallevel = 2
local win, buf = vim.api.nvim_get_current_win(), vim.api.nvim_get_current_buf()
vim.schedule(function () -- Runs after the first screen update, because loading the spell file takes about 11 milliseconds.
	if vim.api.nvim_win_is_valid(win) and vim.api.nvim_win_get_buf(win) == buf then
		vim.wo[win][0].spell = true
	end
end)

vim.keymap.set("i", "<C-l>", "<C-g>u<Esc>[s1z=`]a<C-g>u", { buffer = 0, desc = "Correct previous misspelling" })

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
		["c"] = {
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

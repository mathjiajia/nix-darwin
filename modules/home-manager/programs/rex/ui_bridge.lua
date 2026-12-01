-- init.lua doesn't load this file. Its Neovim side is in modules/nixvim/rex-ui.
--
-- Neovim runs `rex do ui_pick` and `rex do ui_input` to show its prompts in Rex.
-- run calls rex.ui directly so Rex can suspend the action while the palette is open.
local has_ui, ui = pcall(function () return rex.ui end)
if not has_ui or ui == nil then
	return
end

local function answer(value, reason, detail)
	if value == nil then
		return { reason = reason, detail = detail }
	end
	return { value = value }
end

local input_args = {
	title = "string",
	placeholder = "string?",
	value = "string?",
	confirm = "string?",
	timeout = "number?"
}
local pick_args = { items = "array" }
for name, kind in pairs(input_args) do
	pick_args[name] = kind
end

rex.action {
	name = "ui_pick",
	title = "Prompt Bridge: Pick from a List",
	description = "Shows the choices passed to rex do ui_pick.",
	category = "Prompts",
	args = pick_args,
	run = function (_, args)
		---@cast args rex.ui.PickPrompt
		return answer(ui.pick(args))
	end
}

rex.action {
	name = "ui_input",
	title = "Prompt Bridge: Ask for Text",
	description = "Shows the prompt passed to rex do ui_input.",
	category = "Prompts",
	args = input_args,
	run = function (_, args)
		---@cast args rex.ui.InputPrompt
		return answer(ui.input(args))
	end
}

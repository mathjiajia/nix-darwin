local token = vim.env.OSC7577_TOKEN
vim.env.OSC7577_TOKEN = nil -- keep it from programs Neovim starts
if not token then return end

local function report_resume_command(argv)
	local tui_pid = vim.uv.os_getppid() -- the terminal runs the TUI, and this server is its child
	local encoded = table.concat(vim.tbl_map(vim.base64.encode, argv), ",")
	local body = ("pid=%d:time=%d:argv=%s"):format(tui_pid, os.time(), encoded)
	local mac = vim.fn.sha256(body .. ":" .. token)
	io.stderr:write("\27]7577;", body, ":mac=", mac, "\27\\")
end

vim.api.nvim_create_autocmd("SessionWritePost", {
	callback = function () report_resume_command({ "nvim", "-S", vim.v.this_session }) end
})

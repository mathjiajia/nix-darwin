return {
	name = "run python",
	condition = { filetype = { "python" } },
	builder = function ()
		local file = vim.fn.expand("%:p")
		local project = vim.fs.root(file, { "pyproject.toml", ".venv" })
		return {
			cwd = project or vim.fs.dirname(file),
			cmd = project and { "uv", "run" } or { "python" },
			args = { file },
			components = {
				{ "open_output", focus = true },
				"default"
			}
		}
	end
}

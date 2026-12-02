{
  autoGroups = {
    highlightOnYank = { };
    lastLoc = { };
  };

  autoCmd = [
    {
      event = "TextYankPost";
      group = "highlightOnYank";
      callback.__raw = "function() vim.hl.hl_op() end";
    }

    {
      event = "BufReadPost";
      group = "lastLoc";
      desc = "Go to the last cursor position when opening a buffer";
      callback.__raw = ''
        function()
        	local last_position = vim.api.nvim_buf_get_mark(0, '"')
        	local line = last_position[1]
        	if line > 0 and line <= vim.api.nvim_buf_line_count(0) then
        		pcall(vim.api.nvim_win_set_cursor, 0, last_position)
        	end
        end
      '';
    }

    # {
    #   event = "LspProgress";
    #   callback.__raw = ''
    #     function(ev)
    #     	local value = ev.data.params.value
    #     	vim.api.nvim_echo({ { value.message or "done" } }, false, {
    #     		id = "lsp." .. ev.data.params.token,
    #     		kind = "progress",
    #     		source = "vim.lsp",
    #     		title = value.title,
    #     		status = value.kind ~= "end" and "running" or "success",
    #     		percent = value.percentage,
    #     	})
    #     end
    #   '';
    # }
  ];
}

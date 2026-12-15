{ hmConfig, ... }: {
  lsp.servers.texlab = {
    enable = true;
    package = null;
    config.settings.texlab = {
      build = {
        executable = "latexmk";
        args = [
          "-interaction=nonstopmode"
          "-synctex=1"
          "%f"
        ];
        onSave = true;
        forwardSearchAfter = false;
      };
      forwardSearch = {
        executable = "/Applications/sioyek.app/Contents/MacOS/sioyek";
        args = [
          "--reuse-window"
          "--execute-command"
          "turn_on_synctex"
          "--inverse-search"
          "${hmConfig.home.profileDirectory}/bin/texlab inverse-search --input \"%%1\" --line1 %%2"
          "--forward-search-file"
          "%f"
          "--forward-search-line"
          "%l"
          "%p"
        ];
        # executable = "/Applications/Skim.app/Contents/SharedSupport/displayline";
        # args = [
        #   "-r"
        #   "%l"
        #   "%p"
        #   "%f"
        # ];
      };
      chktex = {
        onOpenAndSave = false;
        onEdit = false;
      };
      diagnosticsDelay = 300;
      diagnostics.ignoredPatterns = [
        "Overfull"
        "Underfull"
        "Package hyperref Warning"
        "Float too large for page"
        "contains only floats"
      ];
      latexFormatter = "tex-fmt";
      formatterLineLength = 120;
    };
  };

  lsp.onAttach = ''
    if client.name == "texlab" then
      local function with_environments(use)
        local win = vim.api.nvim_get_current_win()
        local params = vim.lsp.util.make_position_params(win, client.offset_encoding)
        client:exec_cmd({ command = "texlab.findEnvironments", arguments = { params } }, { bufnr = bufnr }, function (err, envs)
          if err then
            return vim.notify(err.code .. ": " .. err.message, vim.log.levels.ERROR)
          end
          if #envs == 0 then
            return vim.notify("No environment found", vim.log.levels.WARN)
          end
          use(envs, params)
        end)
      end

      local function close_env()
        with_environments(function (envs)
          vim.api.nvim_paste(("\\end{%s}"):format(envs[#envs].name.text), false, -1)
        end)
      end

      local function toggle_star()
        with_environments(function (envs, params)
          local name = envs[#envs].name.text
          params.newName = name:sub(-1) == "*" and name:sub(1, -2) or name .. "*"
          client:exec_cmd({ command = "texlab.changeEnvironment", arguments = { params } }, { bufnr = bufnr })
        end)
      end

      for _, map in ipairs({
        { lhs = "<leader>tb", rhs = "<Cmd>LspTexlabBuild<CR>", desc = "[B]uild [T]eX document" },
        { lhs = "<leader>tt", rhs = "<Cmd>LspTexlabForward<CR>", desc = "Show current [T]eX line in PDF" },
        { lhs = "<leader>tc", rhs = "<Cmd>LspTexlabCancelBuild<CR>", desc = "[C]ancel [T]eX build" },
        { lhs = "cse", rhs = "<Cmd>LspTexlabChangeEnvironment<CR>", desc = "[C]hange [s]urrounding [e]nvironment" },
        { lhs = ";]", rhs = close_env, desc = "Close current TeX environment", mode = "i" },
        { lhs = "tss", rhs = toggle_star, desc = "[T]oggle [s]tar on [s]urrounding environment" }
      }) do
        vim.keymap.set(map.mode or "n", map.lhs, map.rhs, { buffer = bufnr, desc = map.desc })
      end
    end
  '';
}

{
  plugins = {
    dap-python.enable = true;
    dap-view = {
      enable = true;
      settings = {
        auto_toggle = true;
        winbar.controls.enabled = true;
        virtual_text.enabled = true;
      };
    };
    dap = {
      enable = true;
      adapters.executables.lldb-dap.command = "/Applications/Xcode.app/Contents/Developer/usr/bin/lldb-dap";
      configurations =
        let
          program = "\${fileDirname}/\${fileBasenameNoExtension}";
          lldb = preLaunchTask: [
            {
              type = "lldb-dap";
              request = "launch";
              name = "Dap Debug";
              cwd = "\${workspaceFolder}";
              inherit program preLaunchTask;
            }
            {
              type = "lldb-dap";
              request = "attach";
              name = "Dap Attach";
              waitFor = true;
              inherit program preLaunchTask;
            }
          ];
        in
        {
          c = lldb "C/C++: clang debug build";
          cpp = lldb "C/C++: clang debug build";
          swift = lldb "swift: swiftc debug build";
        };
      signs = {
        dapBreakpoint = {
          linehl = "";
          numhl = "DapBreakpoint";
          text = "󰙧";
          texthl = "DapBreakpoint";
        };
        dapBreakpointCondition = {
          linehl = "DapBreakpointCondition";
          numhl = "DapBreakpointCondition";
          text = "";
          texthl = "DapBreakpointCondition";
        };
        dapBreakpointRejected = {
          numhl = "";
          text = "";
          texthl = "DapBreakpointRejected";
        };
        dapLogPoint = {
          numhl = "";
          text = "";
          texthl = "DapLogPoint";
        };
        dapStopped = {
          linehl = "DapStopped";
          numhl = "DapStopped";
          text = "";
          texthl = "DapStopped";
        };
      };
    };
  };

  keymaps = [
    {
      mode = "n";
      key = "<leader>dc";
      action.__raw = "function() require('dap').continue() end";
      options.desc = "Start or [c]ontinue [d]ebugging";
    }
    {
      mode = "n";
      key = "<leader>dn";
      action.__raw = "function() require('dap').step_over() end";
      options.desc = "Step over to the [n]ext line";
    }
    {
      mode = "n";
      key = "<leader>di";
      action.__raw = "function() require('dap').step_into() end";
      options.desc = "Step [i]nto";
    }
    {
      mode = "n";
      key = "<leader>do";
      action.__raw = "function() require('dap').step_out() end";
      options.desc = "Step [o]ut";
    }
    {
      mode = "n";
      key = "<leader>dt";
      action.__raw = "function() require('dap').terminate() end";
      options.desc = "[T]erminate [d]ebug session";
    }

    {
      mode = "n";
      key = "<leader>db";
      action.__raw = "function() require('dap').toggle_breakpoint() end";
      options.desc = "Toggle [b]reakpoint";
    }
    {
      mode = "n";
      key = "<leader>dB";
      action.__raw = ''
        function()
        	vim.ui.input({ prompt = "Breakpoint condition: " }, function(input)
        		if not input or input == "" then
        			return vim.notify("The breakpoint condition is empty", vim.log.levels.WARN)
        		end
        		return require('dap').set_breakpoint(input)
        	end)
        end
      '';
      options.desc = "Set conditional [B]reakpoint";
    }
    {
      mode = "n";
      key = "<leader>dl";
      action.__raw = "function() require('dap').run_last() end";
      options.desc = "Run [l]ast [d]ebug configuration";
    }
    {
      mode = "n";
      key = "<leader>du";
      action = "<cmd>DapViewToggle!<cr>";
      options.desc = "Toggle [d]ebugger [U]I";
    }
    {
      mode = [
        "n"
        "x"
      ];
      key = "<leader>de";
      action.__raw = "require('dap-view').add_expr";
      options.desc = "Watch [d]ebug [e]xpression";
    }
    {
      mode = [
        "n"
        "x"
      ];
      key = "<leader>dh";
      action.__raw = "require('dap-view').hover";
      options.desc = "Inspect value in a [h]over window";
    }
    {
      mode = "n";
      key = "<leader>dr";
      action.__raw = ''
        function()
          local view = require("dap-view")
          local win = require("dap-view.state").winnr
          if not win or not vim.api.nvim_win_is_valid(win) then view.open() end
          view.jump_to_view("repl")
        end
      '';
      options.desc = "Focus [d]ebug [R]EPL";
    }
  ];
}

{
  plugins = {
    dap-python.enable = true;
    dap-ui = {
      enable = true;
      callSetup = false;
      luaConfig.post = ''
        local listeners = require("dap").listeners
        local ui
        local function get_ui()
          if ui then return ui end
          local dapui = require("dapui")
          dapui.setup()
          ui = dapui
          return ui
        end

        local function close_ui()
          if ui then ui.close() end
        end
        listeners.before.event_initialized.dapui_config = function() get_ui() end
        listeners.after.event_initialized.dapui_config = function() get_ui().open() end
        listeners.before.event_terminated.dapui_config = close_ui
        listeners.before.event_exited.dapui_config = close_ui

        vim.keymap.set("n", "<leader>du", function() get_ui().toggle({ reset = true }) end,
          { desc = "Toggle [d]ebugger [U]I" })
        vim.keymap.set({ "n", "x" }, "<leader>de", function() get_ui().eval() end,
          { desc = "[E]valuate expression" })
      '';
    };
    dap-virtual-text.enable = true;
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
      key = "<leader>dr";
      action.__raw = "function() require('dap').repl.toggle() end";
      options.desc = "Toggle [d]ebug [R]EPL";
    }
    {
      mode = [
        "n"
        "x"
      ];
      key = "<leader>dh";
      action.__raw = "function() require('dap.ui.widgets').hover() end";
      options.desc = "Inspect value in a [h]over window";
    }
  ];
}

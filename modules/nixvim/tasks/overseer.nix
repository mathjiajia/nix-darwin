{
  plugins.overseer.enable = true;

  extraFiles."lua/overseer/template/user".source = ./templates;

  keymaps = [
    {
      mode = "n";
      key = "<leader>rt";
      action = "<Cmd>OverseerRun<CR>";
      options.desc = "[R]un a [t]ask";
    }
    {
      mode = "n";
      key = "<leader>rs";
      action = "<Cmd>OverseerShell<CR>";
      options.desc = "[R]un a [s]hell command";
    }
    {
      mode = "n";
      key = "<leader>rl";
      action = "<Cmd>OverseerToggle!<CR>";
      options.desc = "Toggle task [l]ist";
    }
  ];
}

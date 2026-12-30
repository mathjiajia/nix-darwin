{
  programs = {
    nushell.enable = true;

    atuin = {
      enable = true;
      daemon.enable = true;
      settings = {
        enter_accept = true;
        ai.enabled = true;
        threads.capture = true;
      };
    };

    fish = {
      enable = true;
      shellInit = "fish_add_path --path --move ~/.local/bin";
      interactiveShellInit =
        # fish
        ''
          set fish_greeting

          if set -q REX_BIN_DIR
          	fish_add_path --path --prepend --move $REX_BIN_DIR
          end
        '';
      shellAbbrs.mkdir = "mkdir -p";
    };

    starship = {
      enable = true;
      settings = {
        add_newline = false;
        c.symbol = " ";
        lua.symbol = " ";
        nodejs.symbol = " ";
        python.symbol = " ";
        swift.symbol = " ";
      };
    };

    zoxide = {
      enable = true;
      options = [
        "--cmd"
        "cd"
      ];
    };
  };
}
